require('dotenv').config();
const http = require('http');
const express = require('express');
const cors = require('cors');
const path = require('path');
const { WebSocketServer } = require('ws');
const { createClient } = require('@supabase/supabase-js');
const db = require('./services/database');
const TransactionProcessor = require('./services/transactionProcessor');
const AiAdvisor = require('./services/aiAdvisor');

const app = express();
const server = http.createServer(app);
const wss = new WebSocketServer({ server });

const PORT = process.env.PORT || 5000;

// Initialize Supabase Client if configured
let supabase = null;
if (process.env.SUPABASE_URL && process.env.SUPABASE_KEY) {
  try {
    supabase = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_KEY);
    console.log('✓ Connected to Supabase Cloud Database');
  } catch (err) {
    console.warn('[Supabase] Init error:', err.message);
  }
}

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, '../site/public')));

// Broadcast message to all connected WebSocket clients
function broadcast(eventType, data) {
  const payload = JSON.stringify({ event: eventType, data, timestamp: new Date().toISOString() });
  let sentCount = 0;
  wss.clients.forEach(client => {
    if (client.readyState === 1) { // 1 = OPEN
      client.send(payload);
      sentCount++;
    }
  });
  console.log(`[WS] Broadcasted '${eventType}' to ${sentCount} client(s)`);
}

// WebSocket Connection Management
wss.on('connection', ws => {
  console.log(`[WS] Client connected (Active: ${wss.clients.size})`);

  // Send initial real-time sync package containing all transactions & store data
  const summary = db.getSummary();
  ws.send(JSON.stringify({
    event: 'INITIAL_SYNC',
    data: {
      transactions: db.getTransactions(),
      goals: db.getGoals(),
      monthlyBudget: db.monthlyBudget,
      roundUpTotal: db.roundUpTotal,
      ...summary,
    },
    timestamp: new Date().toISOString(),
  }));

  ws.on('message', async (message) => {
    try {
      const parsed = JSON.parse(message.toString());
      console.log('[WS] Received client event:', parsed.event);

      if (parsed.event === 'PING') {
        ws.send(JSON.stringify({ event: 'PONG', timestamp: new Date().toISOString() }));
      } else if (parsed.event === 'REQUEST_SYNC') {
        const currentSummary = db.getSummary();
        ws.send(JSON.stringify({
          event: 'INITIAL_SYNC',
          data: {
            transactions: db.getTransactions(),
            goals: db.getGoals(),
            monthlyBudget: db.monthlyBudget,
            roundUpTotal: db.roundUpTotal,
            ...currentSummary,
          },
          timestamp: new Date().toISOString(),
        }));
      } else if (parsed.event === 'ADD_TRANSACTION' && parsed.data) {
        const { transaction, roundUpAdded } = db.addTransaction(parsed.data);
        broadcast('TRANSACTION_CREATED', { transaction, roundUpAdded, goals: db.getGoals() });
      } else if (parsed.event === 'DELETE_TRANSACTION' && parsed.data?.id) {
        const deleted = db.deleteTransaction(parsed.data.id);
        if (deleted) {
          broadcast('TRANSACTION_DELETED', { id: parsed.data.id });
        }
      } else if (parsed.event === 'DELETE_GOAL' && parsed.data?.id) {
        const deleted = db.deleteGoal(parsed.data.id);
        if (deleted) {
          broadcast('GOALS_UPDATED', { goals: db.getGoals() });
        }
      }
    } catch (e) {
      console.error('[WS] Error processing message:', e.message);
    }
  });

  ws.on('close', () => {
    console.log(`[WS] Client disconnected (Remaining: ${wss.clients.size})`);
  });
});

// REST API Endpoints

// 1. Health & Server Metrics
app.get('/api/health', (req, res) => {
  const summary = db.getSummary();
  res.json({
    status: 'online',
    version: '2.0.0',
    service: 'SpendMate Real-time Database & Processing Backend',
    activeWsClients: wss.clients.size,
    transactionsCount: db.getTransactions().length,
    supabaseSynced: supabase !== null,
    uptimeSeconds: Math.floor(process.uptime()),
    ...summary,
  });
});

// 2. Full Sync Endpoint
app.get('/api/sync', (req, res) => {
  const summary = db.getSummary();
  res.json({
    success: true,
    data: {
      transactions: db.getTransactions(),
      goals: db.getGoals(),
      monthlyBudget: db.monthlyBudget,
      roundUpTotal: db.roundUpTotal,
      ...summary,
    },
  });
});

// 3. Fetch All Transactions
app.get('/api/transactions', (req, res) => {
  const transactions = db.getTransactions();
  res.json({
    success: true,
    count: transactions.length,
    transactions,
  });
});

// 4. Ingest and Process Raw Text (SMS, Notification, UPI alert, Receipt)
app.post('/api/transactions/process', async (req, res) => {
  try {
    const { rawText, userId } = req.body;
    if (!rawText) {
      return res.status(400).json({ success: false, error: 'rawText parameter is required' });
    }

    // Process raw text through AI/Regex pipeline
    const parsed = TransactionProcessor.processRawText(rawText);

    // Save into persistent real-time database and apply round-up spare change
    const { transaction, roundUpAdded } = db.addTransaction(parsed, true);

    // If Supabase is connected, optionally persist
    if (supabase && userId) {
      try {
        await supabase.from('expenses').insert({
          id: transaction.id,
          user_id: userId,
          title: transaction.title,
          amount: transaction.amount,
          category: transaction.category,
          date: transaction.date,
          group_name: transaction.group,
          method: transaction.method,
          bank: transaction.bank,
          icon: transaction.icon,
        });
      } catch (dbError) {
        console.error('[DB] Supabase persistence error:', dbError.message);
      }
    }

    // Broadcast new transaction and updated goals to all real-time connected clients
    broadcast('TRANSACTION_CREATED', {
      transaction,
      roundUpAdded,
      goals: db.getGoals(),
    });

    res.status(201).json({
      success: true,
      message: 'Transaction processed and stored in real-time database',
      transaction,
      roundUpAdded,
    });
  } catch (error) {
    console.error('Error processing transaction:', error.message);
    res.status(400).json({ success: false, error: error.message });
  }
});

// 5. Manually Add a Transaction
app.post('/api/transactions', (req, res) => {
  try {
    const expense = req.body;
    if (!expense.title || expense.amount === undefined) {
      return res.status(400).json({ success: false, error: 'Title and amount are required' });
    }

    const newExpense = {
      id: expense.id || `SM-${Date.now().toString().slice(-6)}`,
      title: expense.title,
      amount: parseFloat(expense.amount),
      category: expense.category || 'General',
      date: expense.date || 'Today, ' + new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
      group: expense.group || 'TODAY',
      method: expense.method || 'UPI',
      bank: expense.bank || 'Primary Account',
      icon: expense.icon || 'receipt',
    };

    const { transaction, roundUpAdded } = db.addTransaction(newExpense, true);
    broadcast('TRANSACTION_CREATED', {
      transaction,
      roundUpAdded,
      goals: db.getGoals(),
    });

    res.status(201).json({ success: true, transaction, roundUpAdded });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// 6. Delete a Transaction
app.delete('/api/transactions/:id', (req, res) => {
  try {
    const { id } = req.params;
    const deleted = db.deleteTransaction(id);
    if (deleted) {
      broadcast('TRANSACTION_DELETED', { id });
      return res.json({ success: true, message: `Transaction ${id} deleted` });
    } else {
      return res.status(404).json({ success: false, error: 'Transaction not found' });
    }
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// 7. Savings Goals Endpoints
app.get('/api/goals', (req, res) => {
  res.json({ success: true, goals: db.getGoals() });
});

app.post('/api/goals/:id/deposit', (req, res) => {
  try {
    const { id } = req.params;
    const { amount } = req.body;
    const depositAmount = parseFloat(amount) || 0;
    const updatedGoal = db.depositToGoal(id, depositAmount);
    if (updatedGoal) {
      broadcast('GOALS_UPDATED', { goals: db.getGoals() });
      return res.json({ success: true, goal: updatedGoal });
    } else {
      return res.status(404).json({ success: false, error: 'Goal not found' });
    }
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

app.post('/api/goals', (req, res) => {
  try {
    const goal = req.body;
    const created = db.addGoal({
      id: goal.id || `goal-${Date.now()}`,
      title: goal.title || 'New Goal',
      category: goal.category || 'Savings',
      target: parseFloat(goal.target) || 5000,
      saved: parseFloat(goal.saved) || 0,
      deadline: goal.deadline || 'Ongoing',
      icon: goal.icon || 'savings',
    });
    broadcast('GOALS_UPDATED', { goals: db.getGoals() });
    res.status(201).json({ success: true, goal: created });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

app.delete('/api/goals/:id', (req, res) => {
  try {
    const { id } = req.params;
    const deleted = db.deleteGoal(id);
    if (deleted) {
      broadcast('GOALS_UPDATED', { goals: db.getGoals() });
      return res.json({ success: true, message: `Goal ${id} deleted` });
    } else {
      return res.status(404).json({ success: false, error: 'Goal not found' });
    }
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// 8. Monthly Budget Endpoints
app.get('/api/budget', (req, res) => {
  res.json({ success: true, monthlyBudget: db.monthlyBudget });
});

app.post('/api/budget', (req, res) => {
  try {
    const { monthlyBudget } = req.body;
    const updated = db.setBudget(monthlyBudget);
    broadcast('BUDGET_UPDATED', { monthlyBudget: updated });
    res.json({ success: true, monthlyBudget: updated });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// 9. AI Financial Advisor
app.post('/api/ai/query', (req, res) => {
  try {
    const { query } = req.body;
    if (!query) {
      return res.status(400).json({ success: false, error: 'Query is required' });
    }

    const response = AiAdvisor.answerFinancialQuery(query, db.getTransactions(), db.monthlyBudget);
    res.json({ success: true, query, ...response });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// 10. Real-time Insights
app.get('/api/ai/insights', (req, res) => {
  try {
    const insights = AiAdvisor.getRealtimeInsights(db.getTransactions(), db.monthlyBudget);
    res.json({ success: true, insights });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// Start Server
server.listen(PORT, '0.0.0.0', () => {
  console.log(`====================================================`);
  console.log(`🚀 SpendMate Real-time Backend running on port ${PORT}`);
  console.log(`📡 WebSocket URL: ws://localhost:${PORT}`);
  console.log(`🌐 HTTP API URL: http://localhost:${PORT}/api/health`);
  console.log(`====================================================`);
});

const fs = require('fs');
const path = require('path');

const DATA_DIR = path.join(__dirname, '..', 'data');
const DB_FILE = path.join(DATA_DIR, 'database.json');

const INITIAL_TRANSACTIONS = [
  {
    id: 'SM-1',
    title: 'Lunch & Dining',
    amount: 80,
    category: 'Food & Canteen',
    date: 'Today, 1:15 PM',
    group: 'TODAY',
    method: 'UPI',
    bank: 'State Bank of India',
    icon: 'restaurant',
    roundUpAmount: 10,
  },
  {
    id: 'SM-2',
    title: 'City Bus Pass',
    amount: 30,
    category: 'Transit & Metro',
    date: 'Today, 9:10 AM',
    group: 'TODAY',
    method: 'Cash',
    bank: 'Cash in Hand',
    icon: 'directions_bus',
    roundUpAmount: 10,
  },
  {
    id: 'SM-3',
    title: 'Books & Stationery',
    amount: 120,
    category: 'College & Prints',
    date: 'Yesterday, 4:20 PM',
    group: 'YESTERDAY',
    method: 'UPI',
    bank: 'HDFC Bank',
    icon: 'menu_book',
    roundUpAmount: 10,
  },
  {
    id: 'SM-4',
    title: 'Supermarket Groceries',
    amount: 340,
    category: 'Shopping',
    date: '17 Oct, 7:30 PM',
    group: 'THIS WEEK',
    method: 'Card',
    bank: 'ICICI Platinum',
    icon: 'shopping_bag',
    roundUpAmount: 10,
  },
];

const INITIAL_GOALS = [
  {
    id: 'goal-1',
    title: 'Noise-Cancelling Headphones',
    category: 'Work Gadgets',
    target: 3500,
    saved: 2450,
    deadline: '15 Nov (27 days left)',
    icon: 'headphones',
  },
  {
    id: 'goal-2',
    title: 'Semester Trip to Goa',
    category: 'Travel & Trips',
    target: 8000,
    saved: 3200,
    deadline: '20 Dec (57 days left)',
    icon: 'flight',
  },
  {
    id: 'goal-3',
    title: 'Emergency Medical Cushion',
    category: 'Emergency',
    target: 4500,
    saved: 1500,
    deadline: 'Ongoing',
    icon: 'shield',
  },
];

class RealtimeDatabase {
  constructor() {
    this.transactions = [];
    this.goals = [];
    this.monthlyBudget = 6000;
    this.roundUpTotal = 140; // initial spare change accumulated
    this._ensureDataDir();
    this.load();
  }

  _ensureDataDir() {
    if (!fs.existsSync(DATA_DIR)) {
      try {
        fs.mkdirSync(DATA_DIR, { recursive: true });
      } catch (err) {
        console.error('[DB] Failed to create data dir:', err.message);
      }
    }
  }

  load() {
    try {
      if (fs.existsSync(DB_FILE)) {
        const raw = fs.readFileSync(DB_FILE, 'utf-8');
        const data = JSON.parse(raw);
        this.transactions = Array.isArray(data.transactions) ? data.transactions : INITIAL_TRANSACTIONS;
        this.goals = Array.isArray(data.goals) ? data.goals : INITIAL_GOALS;
        this.monthlyBudget = typeof data.monthlyBudget === 'number' ? data.monthlyBudget : 6000;
        this.roundUpTotal = typeof data.roundUpTotal === 'number' ? data.roundUpTotal : 140;
        console.log(`✓ Realtime database loaded from disk (${this.transactions.length} transactions, ${this.goals.length} goals)`);
        return;
      }
    } catch (e) {
      console.warn('[DB] Failed to read database.json, seeding defaults:', e.message);
    }

    // Seed defaults
    this.transactions = [...INITIAL_TRANSACTIONS];
    this.goals = [...INITIAL_GOALS];
    this.monthlyBudget = 6000;
    this.roundUpTotal = 140;
    this.save();
    console.log('✓ Initialized and seeded fresh real-time database');
  }

  save() {
    try {
      this._ensureDataDir();
      const payload = {
        updatedAt: new Date().toISOString(),
        monthlyBudget: this.monthlyBudget,
        roundUpTotal: this.roundUpTotal,
        transactions: this.transactions,
        goals: this.goals,
      };
      fs.writeFileSync(DB_FILE, JSON.stringify(payload, null, 2), 'utf-8');
    } catch (e) {
      console.error('[DB] Failed to save database.json:', e.message);
    }
  }

  getTransactions() {
    return this.transactions;
  }

  addTransaction(txn, applyRoundUp = true) {
    const existingIndex = this.transactions.findIndex(t => t.id === txn.id);
    if (existingIndex >= 0) {
      this.transactions[existingIndex] = { ...this.transactions[existingIndex], ...txn };
    } else {
      this.transactions.unshift(txn);
    }

    // Process Round-up micro-savings
    let roundUpAdded = 0;
    if (applyRoundUp && (txn.method === 'UPI' || txn.method === 'Card')) {
      const nextTen = Math.ceil(txn.amount / 10) * 10;
      roundUpAdded = nextTen > txn.amount ? nextTen - txn.amount : 10;
      this.roundUpTotal += roundUpAdded;

      // Automatically allocate round-up spare change into emergency fund or active goal
      const emergencyGoal = this.goals.find(g => g.category.toLowerCase().includes('emergency') || g.id === 'goal-3') || this.goals[0];
      if (emergencyGoal) {
        emergencyGoal.saved = Math.min(emergencyGoal.target, emergencyGoal.saved + roundUpAdded);
      }
    }

    this.save();
    return { transaction: txn, roundUpAdded };
  }

  deleteTransaction(id) {
    const beforeLen = this.transactions.length;
    this.transactions = this.transactions.filter(t => t.id !== id);
    const deleted = this.transactions.length < beforeLen;
    if (deleted) {
      this.save();
    }
    return deleted;
  }

  getGoals() {
    return this.goals;
  }

  depositToGoal(goalId, amount) {
    const goal = this.goals.find(g => g.id === goalId);
    if (goal) {
      goal.saved = Math.min(goal.target, (goal.saved || 0) + amount);
      this.save();
      return goal;
    }
    return null;
  }

  addGoal(goal) {
    this.goals.push(goal);
    this.save();
    return goal;
  }

  deleteGoal(id) {
    const beforeLen = this.goals.length;
    this.goals = this.goals.filter(g => g.id !== id);
    const deleted = this.goals.length < beforeLen;
    if (deleted) {
      this.save();
    }
    return deleted;
  }

  setBudget(budget) {
    this.monthlyBudget = parseFloat(budget) || 6000;
    this.save();
    return this.monthlyBudget;
  }

  getSummary() {
    const totalSpent = this.transactions.reduce((sum, t) => sum + (Number(t.amount) || 0), 0);
    const remainingBudget = Math.max(0, this.monthlyBudget - totalSpent);
    const budgetUtilizedPercentage = this.monthlyBudget > 0 ? (totalSpent / this.monthlyBudget) : 0;
    const totalSavingsTarget = this.goals.reduce((sum, g) => sum + (Number(g.target) || 0), 0);
    const totalSavedAmount = this.goals.reduce((sum, g) => sum + (Number(g.saved) || 0), 0);

    return {
      monthlyBudget: this.monthlyBudget,
      totalSpent,
      remainingBudget,
      budgetUtilizedPercentage,
      totalSavingsTarget,
      totalSavedAmount,
      roundUpTotal: this.roundUpTotal,
      transactionCount: this.transactions.length,
      goalCount: this.goals.length,
    };
  }
}

module.exports = new RealtimeDatabase();

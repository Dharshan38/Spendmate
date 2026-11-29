/**
 * SpendMate Unified LocalStorage Data Store & State Engine
 * 100% Offline-First, Privacy-Preserving Personal Finance Engine
 */
(function() {
  const STORE_KEY = 'spendmate_store_v1';

  const DEFAULT_DATA = {
    user: {
      name: 'Rahul Sharma',
      email: 'rahul.sharma@gmail.com',
      monthlyBudget: 6000,
      dailyAlert: true,
      budgetLimitAlert: true,
      accountType: 'Personal Account',
      joinedDate: 'Oct 2024'
    },
    expenses: [
      {
        id: 'SM-20241019-9402',
        title: 'Lunch & Dining',
        amount: 80,
        category: 'Food & Canteen',
        date: 'Today, 1:15 PM',
        group: 'TODAY',
        timestamp: Date.now() - 3600000 * 4,
        method: 'UPI',
        bank: 'State Bank of India',
        upiId: '•••• 4210',
        note: 'Lunch with colleagues at downtown cafe',
        icon: 'restaurant',
        iconColor: '#0D9488'
      },
      {
        id: 'SM-20241019-8120',
        title: 'City Bus Pass',
        amount: 30,
        category: 'Transit & Metro',
        date: 'Today, 9:10 AM',
        group: 'TODAY',
        timestamp: Date.now() - 3600000 * 8,
        method: 'Cash',
        bank: 'Cash in Hand',
        upiId: 'N/A',
        note: 'Daily express commute pass',
        icon: 'directions_bus',
        iconColor: '#006c49'
      },
      {
        id: 'SM-20241018-7741',
        title: 'Books & Stationery',
        amount: 120,
        category: 'College & Prints',
        date: 'Yesterday, 4:20 PM',
        group: 'YESTERDAY',
        timestamp: Date.now() - 3600000 * 28,
        method: 'UPI',
        bank: 'HDFC Bank',
        upiId: '•••• 9182',
        note: 'Work notebooks and technical pens',
        icon: 'menu_book',
        iconColor: '#008378'
      },
      {
        id: 'SM-20241018-6532',
        title: 'Evening Tea & Snacks',
        amount: 45,
        category: 'Food & Canteen',
        date: 'Yesterday, 6:00 PM',
        group: 'YESTERDAY',
        timestamp: Date.now() - 3600000 * 26,
        method: 'Cash',
        bank: 'Cash in Hand',
        upiId: 'N/A',
        note: 'Masala tea with coworkers',
        icon: 'local_cafe',
        iconColor: '#8d4b00'
      },
      {
        id: 'SM-20241017-5419',
        title: 'Supermarket Groceries',
        amount: 340,
        category: 'Shopping',
        date: '17 Oct, 7:30 PM',
        group: 'THIS WEEK',
        timestamp: Date.now() - 3600000 * 52,
        method: 'Card',
        bank: 'ICICI Platinum Card',
        upiId: '•••• 1094',
        note: 'Weekly essentials and fruits',
        icon: 'shopping_bag',
        iconColor: '#b15f00'
      },
      {
        id: 'SM-20241015-4301',
        title: 'Weekend Cinema Tickets',
        amount: 350,
        category: 'Entertainment',
        date: '15 Oct, 8:45 PM',
        group: 'THIS WEEK',
        timestamp: Date.now() - 3600000 * 96,
        method: 'UPI',
        bank: 'State Bank of India',
        upiId: '•••• 4210',
        note: 'Evening movie IMAX screening',
        icon: 'movie',
        iconColor: '#6d7a77'
      },
      {
        id: 'SM-20241012-3210',
        title: 'Pharmacy & Vitamins',
        amount: 180,
        category: 'Medical & Fitness',
        date: '12 Oct, 11:30 AM',
        group: 'EARLIER THIS MONTH',
        timestamp: Date.now() - 3600000 * 170,
        method: 'UPI',
        bank: 'HDFC Bank',
        upiId: '•••• 9182',
        note: 'Multivitamin and first aid',
        icon: 'medical_services',
        iconColor: '#006c49'
      },
      {
        id: 'SM-20241005-2104',
        title: 'Mobile 5G Recharge',
        amount: 299,
        category: 'Bills & Recharge',
        date: '05 Oct, 10:15 AM',
        group: 'EARLIER THIS MONTH',
        timestamp: Date.now() - 3600000 * 336,
        method: 'UPI',
        bank: 'State Bank of India',
        upiId: '•••• 4210',
        note: 'Monthly 5G data and calling pack',
        icon: 'bolt',
        iconColor: '#0D9488'
      }
    ],
    goals: [
      {
        id: 'goal-1',
        title: 'Noise-Cancelling Headphones',
        category: 'Work Gadgets',
        target: 3500,
        saved: 2450,
        deadline: '15 Nov (27 days left)',
        icon: 'headphones',
        color: '#0D9488'
      },
      {
        id: 'goal-2',
        title: 'Emergency Reserve Buffer',
        category: 'Financial Safety',
        target: 4500,
        saved: 1500,
        deadline: '31 Dec (73 days left)',
        icon: 'shield',
        color: '#10B981'
      },
      {
        id: 'goal-3',
        title: 'Vacation / Travel Fund',
        category: 'Personal Trip',
        target: 8000,
        saved: 3200,
        deadline: '20 Dec (57 days left)',
        icon: 'flight_takeoff',
        color: '#D97706'
      }
    ],
    recurring: [
      {
        id: 'rec-1',
        title: 'Apartment Rent & Maintenance',
        amount: 3500,
        cycle: 'Monthly',
        dueDate: '01 Nov',
        status: 'Upcoming',
        icon: 'apartment',
        category: 'Housing'
      },
      {
        id: 'rec-2',
        title: 'Meal Subscription / Dining Plan',
        amount: 2500,
        cycle: 'Monthly',
        dueDate: 'Tomorrow, 20 Oct',
        status: 'Due Soon',
        icon: 'restaurant',
        category: 'Food'
      },
      {
        id: 'rec-3',
        title: 'Mobile 5G Unlimited Plan',
        amount: 799,
        cycle: 'Annual',
        dueDate: '28 Oct',
        status: 'Upcoming',
        icon: 'signal_cellular_alt',
        category: 'Utilities'
      },
      {
        id: 'rec-4',
        title: 'Cloud Storage & Streaming',
        amount: 199,
        cycle: 'Monthly',
        dueDate: '05 Nov',
        status: 'Upcoming',
        icon: 'live_tv',
        category: 'Entertainment'
      }
    ],
    notifications: [
      {
        id: 'notif-1',
        title: 'Budget Alert · Food & Dining',
        body: 'Food budget is 80% used. You have spent ₹2,000 of your ₹2,500 monthly limit with 11 days remaining.',
        time: '10m ago',
        category: 'Budget Alerts',
        read: false,
        icon: 'warning',
        iconColor: '#D97706',
        link: 'budget.html'
      },
      {
        id: 'notif-2',
        title: 'Bill Due Tomorrow · Meal Plan',
        body: 'Meal subscription of ₹2,500 is due tomorrow (20 Oct). Tap to pay via UPI or adjust schedule.',
        time: '2h ago',
        category: 'Bill Reminders',
        read: false,
        icon: 'receipt_long',
        iconColor: '#0D9488',
        link: 'recurring.html'
      },
      {
        id: 'notif-3',
        title: 'Pacing Goal Achieved! 🎯',
        body: 'Great job! Yesterday you spent ₹45, well below your daily limit of ₹78. You saved ₹33!',
        time: '6h ago',
        category: 'Budget Alerts',
        read: false,
        icon: 'insights',
        iconColor: '#10B981',
        link: 'analytics.html'
      },
      {
        id: 'notif-4',
        title: 'Savings Milestone Hit',
        body: 'Your Emergency Fund crossed ₹1,500! Keep up the disciplined saving momentum.',
        time: 'Yesterday',
        category: 'Savings',
        read: true,
        icon: 'savings',
        iconColor: '#10B981',
        link: 'goals.html'
      },
      {
        id: 'notif-5',
        title: 'Monthly Summary Ready',
        body: 'Your monthly spending report for October is ready. Review trends and category splits.',
        time: '3d ago',
        category: 'Reports',
        read: true,
        icon: 'bar_chart',
        iconColor: '#0D9488',
        link: 'analytics.html'
      }
    ]
  };

  function loadStore() {
    try {
      const raw = localStorage.getItem(STORE_KEY);
      if (!raw) {
        localStorage.setItem(STORE_KEY, JSON.stringify(DEFAULT_DATA));
        return JSON.parse(JSON.stringify(DEFAULT_DATA));
      }
      const parsed = JSON.parse(raw);
      // Ensure all arrays exist in case of migration
      if (!parsed.expenses || !Array.isArray(parsed.expenses)) parsed.expenses = DEFAULT_DATA.expenses;
      if (!parsed.goals || !Array.isArray(parsed.goals)) parsed.goals = DEFAULT_DATA.goals;
      if (!parsed.recurring || !Array.isArray(parsed.recurring)) parsed.recurring = DEFAULT_DATA.recurring;
      if (!parsed.notifications || !Array.isArray(parsed.notifications)) parsed.notifications = DEFAULT_DATA.notifications;
      if (!parsed.user) parsed.user = DEFAULT_DATA.user;
      return parsed;
    } catch (e) {
      console.error('Error loading SpendMate store, resetting to defaults', e);
      return JSON.parse(JSON.stringify(DEFAULT_DATA));
    }
  }

  function saveStore(data) {
    try {
      localStorage.setItem(STORE_KEY, JSON.stringify(data));
    } catch (e) {
      console.error('Error saving SpendMate store', e);
    }
  }

  // Toast Notification UI Component
  function showToast(message, type = 'success') {
    let container = document.getElementById('spendmate-toast-container');
    if (!container) {
      container = document.createElement('div');
      container.id = 'spendmate-toast-container';
      container.className = 'fixed top-5 left-1/2 -translate-x-1/2 z-50 flex flex-col items-center gap-2 pointer-events-none w-full max-w-xs px-4';
      document.body.appendChild(container);
    }

    const toast = document.createElement('div');
    const isSuccess = type === 'success';
    const bgColor = isSuccess ? 'bg-[#0D9488]' : (type === 'error' ? 'bg-[#DC2626]' : 'bg-[#1E293B]');
    const icon = isSuccess ? 'check_circle' : (type === 'error' ? 'error' : 'info');

    toast.className = `${bgColor} text-white px-4 py-2.5 rounded-xl shadow-lg flex items-center gap-2.5 text-xs font-semibold pointer-events-auto transform transition-all duration-300 translate-y-[-10px] opacity-0`;
    toast.innerHTML = `<span class="material-symbols-outlined text-[18px]">${icon}</span><span>${message}</span>`;
    container.appendChild(toast);

    requestAnimationFrame(() => {
      toast.classList.remove('translate-y-[-10px]', 'opacity-0');
      toast.classList.add('translate-y-0', 'opacity-100');
    });

    setTimeout(() => {
      toast.classList.remove('translate-y-0', 'opacity-100');
      toast.classList.add('translate-y-[-10px]', 'opacity-0');
      setTimeout(() => toast.remove(), 300);
    }, 2800);
  }

  // Core API Methods
  window.SpendMateStore = {
    getData: loadStore,
    saveData: saveStore,
    showToast: showToast,

    getStats: function() {
      const data = loadStore();
      const monthlyBudget = data.user.monthlyBudget || 6000;
      const totalSpent = data.expenses.reduce((sum, item) => sum + (Number(item.amount) || 0), 0);
      const remainingBalance = Math.max(0, monthlyBudget - totalSpent);
      const utilizationPct = Math.min(100, Math.round((totalSpent / monthlyBudget) * 100));
      
      // Calculate daily pace: remaining budget / remaining days in month (assume 30 days total, 11 days remaining in Oct)
      const daysLeft = 11;
      const dailyPace = Math.max(0, Math.round(remainingBalance / daysLeft));

      // Category breakdown
      const categoryMap = {};
      data.expenses.forEach(item => {
        const cat = item.category || 'Other';
        categoryMap[cat] = (categoryMap[cat] || 0) + (Number(item.amount) || 0);
      });

      return {
        monthlyBudget,
        totalSpent,
        remainingBalance,
        utilizationPct,
        dailyPace,
        daysLeft,
        transactionCount: data.expenses.length,
        categoryMap
      };
    },

    addExpense: function(expense) {
      const data = loadStore();
      const id = 'SM-' + new Date().toISOString().slice(0, 10).replace(/-/g, '') + '-' + Math.floor(1000 + Math.random() * 9000);
      
      const newEntry = {
        id: id,
        title: expense.title || expense.category || 'Expense',
        amount: parseFloat(expense.amount) || 0,
        category: expense.category || 'Other',
        date: 'Today, ' + new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
        group: 'TODAY',
        timestamp: Date.now(),
        method: expense.method || 'UPI',
        bank: expense.bank || (expense.method === 'UPI' ? 'State Bank of India' : (expense.method === 'Cash' ? 'Cash' : 'Card')),
        upiId: expense.method === 'UPI' ? '•••• 4210' : 'N/A',
        note: expense.note || '',
        icon: expense.icon || 'receipt_long',
        iconColor: expense.iconColor || '#0D9488'
      };

      data.expenses.unshift(newEntry);
      saveStore(data);
      return newEntry;
    },

    deleteExpense: function(id) {
      const data = loadStore();
      const initialCount = data.expenses.length;
      data.expenses = data.expenses.filter(e => e.id !== id);
      saveStore(data);
      return data.expenses.length < initialCount;
    },

    getExpenses: function() {
      const data = loadStore();
      return data.expenses || [];
    },

    exportCSV: function() {
      const expenses = (loadStore().expenses || []);
      if (!expenses.length) {
        if (window.SpendMateStore && window.SpendMateStore.showToast) {
          window.SpendMateStore.showToast('No expenses to export!');
        } else {
          alert('No expenses to export!');
        }
        return;
      }
      const headers = ['ID', 'Title', 'Category', 'Amount (INR)', 'Date', 'Time', 'Payment Method', 'Note'];
      const rows = expenses.map(e => [
        e.id,
        '"' + (e.title || '').replace(/"/g, '""') + '"',
        '"' + (e.category || '').replace(/"/g, '""') + '"',
        e.amount,
        e.date || '',
        e.time || '',
        e.method || '',
        '"' + (e.note || '').replace(/"/g, '""') + '"'
      ]);
      const csvContent = 'data:text/csv;charset=utf-8,' + [headers.join(','), ...rows.map(r => r.join(','))].join('\n');
      const encodedUri = encodeURI(csvContent);
      const link = document.createElement('a');
      link.setAttribute('href', encodedUri);
      link.setAttribute('download', 'spendmate_expenses_' + new Date().toISOString().split('T')[0] + '.csv');
      document.body.appendChild(link);
      link.click();
      document.body.removeChild(link);
      if (window.SpendMateStore && window.SpendMateStore.showToast) {
        window.SpendMateStore.showToast('CSV spreadsheet downloaded successfully!');
      }
    },

    exportPDF: function() {
      const data = loadStore();
      const expenses = data.expenses || [];
      const stats = window.SpendMateStore.getStats();

      // Ensure jsPDF library is loaded
      function generateWithJsPDF() {
        try {
          const { jsPDF } = window.jspdf;
          const doc = new jsPDF('p', 'mm', 'a4');
          const pageWidth = doc.internal.pageSize.getWidth();

          // 1. Header Banner (SpendMate Teal #0D9488)
          doc.setFillColor(13, 148, 136);
          doc.rect(0, 0, pageWidth, 32, 'F');

          // Header Text
          doc.setTextColor(255, 255, 255);
          doc.setFont('helvetica', 'bold');
          doc.setFontSize(20);
          doc.text('SpendMate', 14, 16);

          doc.setFont('helvetica', 'normal');
          doc.setFontSize(10);
          doc.text('Monthly Financial & Expense Statement · October 2024', 14, 24);

          const todayStr = new Date().toLocaleDateString('en-IN', { day: 'numeric', month: 'short', year: 'numeric' });
          doc.setFontSize(9);
          doc.text(`Generated: ${todayStr}`, pageWidth - 14, 24, { align: 'right' });

          // 2. Account Profile Bar
          doc.setTextColor(15, 23, 42);
          doc.setFont('helvetica', 'bold');
          doc.setFontSize(11);
          doc.text(`User: ${data.user.name || 'Alex Kumar'} (${data.user.college || 'Student Wallet'})`, 14, 40);

          doc.setFont('helvetica', 'normal');
          doc.setFontSize(9);
          doc.setTextColor(100, 116, 139);
          doc.text(`Bank: State Bank of India · Account: ${data.user.email || 'alex.kumar@campus.edu'}`, 14, 46);

          // 3. Metric Summary Cards
          const cardY = 52;
          const cardWidth = 42;
          const cardHeight = 20;

          // Card 1: Total Budget
          doc.setFillColor(241, 245, 249);
          doc.roundedRect(14, cardY, cardWidth, cardHeight, 2, 2, 'F');
          doc.setFontSize(8);
          doc.setTextColor(100, 116, 139);
          doc.text('MONTHLY BUDGET', 18, cardY + 7);
          doc.setFontSize(13);
          doc.setTextColor(15, 23, 42);
          doc.setFont('helvetica', 'bold');
          doc.text(`₹${stats.monthlyBudget.toLocaleString()}`, 18, cardY + 16);

          // Card 2: Spent
          doc.setFillColor(254, 242, 242);
          doc.roundedRect(60, cardY, cardWidth, cardHeight, 2, 2, 'F');
          doc.setFontSize(8);
          doc.setTextColor(225, 29, 72);
          doc.text('TOTAL SPENT', 64, cardY + 7);
          doc.setFontSize(13);
          doc.setTextColor(225, 29, 72);
          doc.text(`₹${stats.totalSpent.toLocaleString()}`, 64, cardY + 16);

          // Card 3: Remaining Balance
          doc.setFillColor(240, 253, 250);
          doc.roundedRect(106, cardY, cardWidth, cardHeight, 2, 2, 'F');
          doc.setFontSize(8);
          doc.setTextColor(13, 148, 136);
          doc.text('REMAINING BALANCE', 110, cardY + 7);
          doc.setFontSize(13);
          doc.setTextColor(13, 148, 136);
          doc.text(`₹${stats.remainingBalance.toLocaleString()}`, 110, cardY + 16);

          // Card 4: Daily Safe Pace
          doc.setFillColor(248, 250, 252);
          doc.roundedRect(152, cardY, cardWidth, cardHeight, 2, 2, 'F');
          doc.setFontSize(8);
          doc.setTextColor(100, 116, 139);
          doc.text('DAILY PACE SAFE', 156, cardY + 7);
          doc.setFontSize(13);
          doc.setTextColor(15, 23, 42);
          doc.text(`₹${stats.dailyPace}/day`, 156, cardY + 16);

          // 4. Itemized Transactions Table using autoTable
          const tableRows = expenses.map((e, idx) => [
            String(idx + 1),
            e.date || 'Oct 2024',
            e.title || 'Expense',
            e.category || 'General',
            e.method || 'UPI',
            `Rs. ${Number(e.amount).toLocaleString('en-IN')}`
          ]);

          doc.autoTable({
            startY: 80,
            head: [['#', 'Date & Time', 'Description / Title', 'Category', 'Method', 'Amount (INR)']],
            body: tableRows,
            theme: 'grid',
            headStyles: {
              fillColor: [13, 148, 136],
              textColor: [255, 255, 255],
              fontStyle: 'bold',
              fontSize: 9,
              halign: 'left'
            },
            columnStyles: {
              0: { cellWidth: 10, halign: 'center' },
              1: { cellWidth: 32 },
              2: { cellWidth: 62, fontStyle: 'bold' },
              3: { cellWidth: 36 },
              4: { cellWidth: 22, halign: 'center' },
              5: { cellWidth: 28, halign: 'right', fontStyle: 'bold' }
            },
            alternateRowStyles: {
              fillColor: [248, 250, 252]
            },
            styles: {
              fontSize: 8.5,
              cellPadding: 3,
              textColor: [30, 41, 59]
            },
            foot: [[
              '', '', 'Total Expenses Recorded', '', `${expenses.length} Txns`, `Rs. ${stats.totalSpent.toLocaleString('en-IN')}`
            ]],
            footStyles: {
              fillColor: [241, 245, 249],
              textColor: [15, 23, 42],
              fontStyle: 'bold',
              fontSize: 9,
              halign: 'right'
            }
          });

          // Footer
          const finalY = doc.lastAutoTable ? doc.lastAutoTable.finalY + 14 : 260;
          doc.setFontSize(8);
          doc.setTextColor(148, 163, 184);
          doc.text('SpendMate Financial Assistant · Verified Local Encrypted Records · Page 1 of 1', 14, Math.min(285, finalY));

          // Save file
          const fileName = `SpendMate_Statement_October_2024.pdf`;
          doc.save(fileName);

          if (window.SpendMateStore && window.SpendMateStore.showToast) {
            window.SpendMateStore.showToast(`📄 PDF Statement downloaded: ${fileName}`);
          }
          return true;
        } catch (err) {
          console.error('jsPDF generation failed, falling back to printable view:', err);
          return fallbackPrintView();
        }
      }

      function fallbackPrintView() {
        const printWindow = window.open('', '_blank');
        if (!printWindow) {
          window.print();
          return false;
        }

        const rowsHtml = expenses.map((e, idx) => `
          <tr>
            <td style="padding: 8px; border-bottom: 1px solid #E2E8F0; text-align: center;">${idx + 1}</td>
            <td style="padding: 8px; border-bottom: 1px solid #E2E8F0;">${e.date || 'Oct 2024'}</td>
            <td style="padding: 8px; border-bottom: 1px solid #E2E8F0; font-weight: 600;">${e.title || 'Expense'}</td>
            <td style="padding: 8px; border-bottom: 1px solid #E2E8F0;">${e.category || 'General'}</td>
            <td style="padding: 8px; border-bottom: 1px solid #E2E8F0; text-align: center;">${e.method || 'UPI'}</td>
            <td style="padding: 8px; border-bottom: 1px solid #E2E8F0; text-align: right; font-weight: 700;">₹${Number(e.amount).toLocaleString('en-IN')}</td>
          </tr>
        `).join('');

        printWindow.document.write(`
          <!DOCTYPE html>
          <html>
          <head>
            <title>SpendMate Statement - October 2024</title>
            <style>
              body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; margin: 40px; color: #0F172A; }
              .header { background: #0D9488; color: white; padding: 24px; border-radius: 8px; margin-bottom: 24px; }
              .metrics { display: flex; gap: 16px; margin-bottom: 24px; }
              .card { flex: 1; padding: 16px; border-radius: 8px; background: #F8FAFC; border: 1px solid #E2E8F0; }
              .card h4 { margin: 0 0 6px 0; font-size: 11px; text-transform: uppercase; color: #64748B; }
              .card p { margin: 0; font-size: 20px; font-weight: bold; color: #0F172A; }
              table { width: 100%; border-collapse: collapse; margin-top: 16px; }
              th { background: #0D9488; color: white; padding: 10px; text-align: left; font-size: 12px; }
              @media print {
                body { margin: 10mm; }
                button { display: none; }
              }
            </style>
          </head>
          <body>
            <div class="header">
              <h1 style="margin: 0; font-size: 24px;">SpendMate</h1>
              <p style="margin: 4px 0 0 0; opacity: 0.9; font-size: 13px;">Monthly Financial & Expense Statement · October 2024</p>
              <p style="margin: 4px 0 0 0; opacity: 0.8; font-size: 11px;">User: ${data.user.name || 'Alex Kumar'} (${data.user.email || 'alex@campus.edu'})</p>
            </div>
            <div class="metrics">
              <div class="card"><h4>Monthly Budget</h4><p>₹${stats.monthlyBudget.toLocaleString()}</p></div>
              <div class="card" style="background: #FEF2F2;"><h4 style="color: #E11D48;">Total Spent</h4><p style="color: #E11D48;">₹${stats.totalSpent.toLocaleString()}</p></div>
              <div class="card" style="background: #F0FDF4;"><h4 style="color: #10B981;">Remaining</h4><p style="color: #10B981;">₹${stats.remainingBalance.toLocaleString()}</p></div>
              <div class="card"><h4>Safe Daily Pace</h4><p>₹${stats.dailyPace}/day</p></div>
            </div>
            <h3 style="margin-top: 24px;">Transaction Ledger (${expenses.length} Records)</h3>
            <table>
              <thead>
                <tr>
                  <th style="text-align: center; width: 30px;">#</th>
                  <th>Date & Time</th>
                  <th>Title</th>
                  <th>Category</th>
                  <th style="text-align: center;">Method</th>
                  <th style="text-align: right;">Amount (INR)</th>
                </tr>
              </thead>
              <tbody>${rowsHtml}</tbody>
            </table>
            <div style="margin-top: 30px; text-align: center;">
              <button onclick="window.print()" style="background: #0D9488; color: white; border: none; padding: 10px 24px; border-radius: 6px; font-weight: bold; cursor: pointer;">Save as PDF / Print</button>
            </div>
          </body>
          </html>
        `);
        printWindow.document.close();
        setTimeout(() => { printWindow.print(); }, 400);
        return true;
      }

      // If jsPDF already available, generate now
      if (window.jspdf && window.jspdf.jsPDF) {
        return generateWithJsPDF();
      }

      // Otherwise dynamically inject jsPDF & autoTable from CDN
      const s1 = document.createElement('script');
      s1.src = 'https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js';
      s1.onload = () => {
        const s2 = document.createElement('script');
        s2.src = 'https://cdnjs.cloudflare.com/ajax/libs/jspdf-autotable/3.5.31/jspdf.plugin.autotable.min.js';
        s2.onload = () => {
          generateWithJsPDF();
        };
        s2.onerror = fallbackPrintView;
        document.head.appendChild(s2);
      };
      s1.onerror = fallbackPrintView;
      document.head.appendChild(s1);
    },

    getExpenseById: function(id) {
      const data = loadStore();
      return data.expenses.find(e => e.id === id) || data.expenses[0] || null;
    },

    addSavings: function(goalId, amount) {
      const data = loadStore();
      const goal = data.goals.find(g => g.id === goalId);
      if (!goal) return null;
      goal.saved = Math.min(goal.target, (goal.saved || 0) + amount);
      saveStore(data);
      return goal;
    },

    withdrawSavings: function(goalId, amount) {
      const data = loadStore();
      const goal = data.goals.find(g => g.id === goalId);
      if (!goal) return null;
      goal.saved = Math.max(0, (goal.saved || 0) - amount);
      saveStore(data);
      return goal;
    },

    createGoal: function(goal) {
      const data = loadStore();
      const newGoal = {
        id: 'goal-' + Date.now(),
        title: goal.title || 'New Savings Goal',
        category: goal.category || 'Personal Savings',
        target: parseFloat(goal.target) || 1000,
        saved: parseFloat(goal.saved) || 0,
        deadline: goal.deadline || '30 days left',
        icon: goal.icon || 'savings',
        color: '#0D9488'
      };
      data.goals.push(newGoal);
      saveStore(data);
      return newGoal;
    },

    deleteGoal: function(goalId) {
      const data = loadStore();
      const idx = data.goals.findIndex(g => g.id === goalId);
      if (idx === -1) return false;
      const removed = data.goals.splice(idx, 1)[0];
      saveStore(data);
      return removed;
    },

    payRecurringBill: function(billId) {
      const data = loadStore();
      const bill = data.recurring.find(b => b.id === billId);
      if (!bill) return null;
      bill.status = 'Paid';
      saveStore(data);
      return bill;
    },

    createRecurringBill: function(bill) {
      const data = loadStore();
      const newBill = {
        id: 'rec-' + Date.now(),
        title: bill.title || 'New Recurring Bill',
        amount: parseFloat(bill.amount) || 100,
        cycle: bill.cycle || 'Monthly',
        dueDate: bill.dueDate || 'Next Month',
        status: 'Upcoming',
        icon: bill.icon || 'event_repeat',
        category: bill.category || 'Utilities'
      };
      data.recurring.push(newBill);
      saveStore(data);
      return newBill;
    },

    updateUserProfile: function(updates) {
      const data = loadStore();
      data.user = Object.assign({}, data.user, updates);
      saveStore(data);
      return data.user;
    },

    getCategoryBudgets: function() {
      const data = loadStore();
      if (!data.categoryBudgets) {
        data.categoryBudgets = {
          'Food & Dining': 2500,
          'Transport & Metro': 1000,
          'College & Books': 800,
          'Entertainment & Outings': 500,
          'Shopping & Supplies': 400,
          'Medical & Fitness': 800
        };
        saveStore(data);
      }
      return data.categoryBudgets;
    },

    setCategoryBudgets: function(newBudgets) {
      const data = loadStore();
      data.categoryBudgets = Object.assign({}, data.categoryBudgets || {}, newBudgets);
      saveStore(data);
      return data.categoryBudgets;
    },

    markAllNotificationsRead: function() {
      const data = loadStore();
      data.notifications.forEach(n => { n.read = true; });
      saveStore(data);
    },

    getUnreadNotificationCount: function() {
      const data = loadStore();
      return data.notifications.filter(n => !n.read).length;
    }
  };
})();

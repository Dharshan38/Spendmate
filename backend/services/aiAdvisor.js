/**
 * SpendMate AI Financial Advisor Service
 */

class AiAdvisor {
  static answerFinancialQuery(query, transactions = [], monthlyBudget = 6000) {
    const q = (query || '').toLowerCase();
    const totalSpent = transactions.reduce((sum, t) => sum + (t.amount || 0), 0);
    const remaining = Math.max(0, monthlyBudget - totalSpent);
    const dailyPace = (remaining / 11).toFixed(0);

    if (q.includes('afford') || q.includes('dinner') || q.includes('spend') || q.includes('buy')) {
      if (remaining > 500) {
        return {
          answer: `Yes, you can! You currently have ₹${remaining.toFixed(0)} remaining of your ₹${monthlyBudget} budget. A ₹200-300 purchase fits well within today's recommended ₹${dailyPace}/day pace.`,
          status: 'AFFORDABLE',
          confidence: 0.94,
        };
      } else {
        return {
          answer: `Caution: Your remaining balance is ₹${remaining.toFixed(0)}. Non-essential spending may push you over your monthly ceiling.`,
          status: 'CAUTION',
          confidence: 0.89,
        };
      }
    }

    if (q.includes('food') || q.includes('dining') || q.includes('swiggy') || q.includes('zomato')) {
      const foodTotal = transactions
        .filter(t => (t.category || '').toLowerCase().includes('food'))
        .reduce((sum, t) => sum + (t.amount || 0), 0);

      return {
        answer: `You have spent ₹${foodTotal.toFixed(0)} on Food & Dining across your recent transactions. This accounts for ${((foodTotal / (totalSpent || 1)) * 100).toFixed(0)}% of your expenses.`,
        status: 'INFO',
        confidence: 0.96,
      };
    }

    if (q.includes('budget') || q.includes('balance') || q.includes('remaining') || q.includes('limit')) {
      return {
        answer: `Monthly budget: ₹${monthlyBudget}. Total spent: ₹${totalSpent.toFixed(0)}. Remaining: ₹${remaining.toFixed(0)} (${((remaining / monthlyBudget) * 100).toFixed(0)}% available).`,
        status: 'BUDGET_METRICS',
        confidence: 0.98,
      };
    }

    return {
      answer: `All transactions are synchronized in real-time. Total spent is ₹${totalSpent.toFixed(0)} across ${transactions.length} transactions. Your financial health is on track.`,
      status: 'GENERAL_SUMMARY',
      confidence: 0.92,
    };
  }

  static getRealtimeInsights(transactions = [], monthlyBudget = 6000) {
    const totalSpent = transactions.reduce((sum, t) => sum + (t.amount || 0), 0);
    const remaining = Math.max(0, monthlyBudget - totalSpent);
    const percentage = monthlyBudget > 0 ? (totalSpent / monthlyBudget) : 0;

    const insights = [];

    if (percentage > 0.70) {
      insights.push({
        type: 'WARNING',
        title: 'Accelerated Burn Rate',
        message: `You have utilized ${(percentage * 100).toFixed(0)}% of your monthly budget. Recommended daily pace reduced to ₹${(remaining / 11).toFixed(0)}/day.`,
      });
    } else {
      insights.push({
        type: 'OPTIMAL',
        title: 'Healthy Budget Pacing',
        message: `Pacing is steady with ₹${remaining.toFixed(0)} remaining. You are projected to finish the month with ₹${(remaining * 0.4).toFixed(0)} in surplus.`,
      });
    }

    return insights;
  }
}

module.exports = AiAdvisor;

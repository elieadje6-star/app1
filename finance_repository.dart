import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/providers/auth_provider.dart';
import '../models/expense_model.dart';

class FinanceRepository {
  final SupabaseClient _client;
  final String _userId;

  FinanceRepository(this._client, this._userId);

  // ── DÉPENSES ─────────────────────────────────────────────────

  /// Récupérer les dépenses d'un mois
  Future<List<ExpenseModel>> getMonthlyExpenses({
    required int month,
    required int year,
  }) async {
    final from = DateTime(year, month, 1).toIso8601String().split('T')[0];
    final to = DateTime(year, month + 1, 0).toIso8601String().split('T')[0];

    final data = await _client
        .from('expenses')
        .select('*, category:expense_categories(*)')
        .eq('user_id', _userId)
        .gte('date', from)
        .lte('date', to)
        .order('date', ascending: false);

    return (data as List)
        .map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Ajouter une dépense
  Future<ExpenseModel> addExpense({
    required String categoryId,
    required int amount,
    String? description,
    required DateTime date,
    String paymentMethod = 'cash',
  }) async {
    final data = await _client.from('expenses').insert({
      'user_id': _userId,
      'category_id': categoryId,
      'amount': amount,
      'description': description,
      'date': date.toIso8601String().split('T')[0],
      'payment_method': paymentMethod,
    }).select('*, category:expense_categories(*)').single();

    return ExpenseModel.fromJson(data);
  }

  /// Supprimer une dépense
  Future<void> deleteExpense(String expenseId) async {
    await _client
        .from('expenses')
        .delete()
        .eq('id', expenseId)
        .eq('user_id', _userId);
  }

  // ── CATÉGORIES ───────────────────────────────────────────────

  /// Récupérer toutes les catégories (système + perso)
  Future<List<ExpenseCategoryModel>> getCategories() async {
    final data = await _client
        .from('expense_categories')
        .select()
        .or('is_system.eq.true,user_id.eq.$_userId')
        .order('is_system', ascending: false)
        .order('name');

    return (data as List)
        .map((e) => ExpenseCategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── BUDGETS ──────────────────────────────────────────────────

  /// Récupérer les budgets d'un mois
  Future<List<BudgetModel>> getMonthlyBudgets({
    required int month,
    required int year,
  }) async {
    final data = await _client
        .from('budgets')
        .select('*, category:expense_categories(*)')
        .eq('user_id', _userId)
        .eq('month', month)
        .eq('year', year);

    return (data as List)
        .map((e) => BudgetModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Définir un budget pour une catégorie
  Future<void> setBudget({
    required String categoryId,
    required int amount,
    required int month,
    required int year,
  }) async {
    await _client.from('budgets').upsert({
      'user_id': _userId,
      'category_id': categoryId,
      'amount': amount,
      'month': month,
      'year': year,
      'updated_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id,category_id,month,year');
  }

  // ── STATISTIQUES ─────────────────────────────────────────────

  /// Résumé financier mensuel complet
  Future<MonthlyFinanceSummary> getMonthlySummary({
    required int month,
    required int year,
  }) async {
    final expenses = await getMonthlyExpenses(month: month, year: year);
    final budgets = await getMonthlyBudgets(month: month, year: year);

    // Total dépensé
    final totalSpent = expenses.fold(0, (sum, e) => sum + e.amount);

    // Total budget
    final totalBudget = budgets.isEmpty
        ? null
        : budgets.fold(0, (sum, b) => sum + b.amount);

    // Par catégorie
    final spentByCategory = <String, int>{};
    for (final expense in expenses) {
      spentByCategory[expense.categoryId] =
          (spentByCategory[expense.categoryId] ?? 0) + expense.amount;
    }

    // Dépenses journalières
    final dailyMap = <DateTime, int>{};
    for (final expense in expenses) {
      final day = DateTime(
          expense.date.year, expense.date.month, expense.date.day);
      dailyMap[day] = (dailyMap[day] ?? 0) + expense.amount;
    }

    final dailySpending = dailyMap.entries
        .map((e) => DailySpending(date: e.key, amount: e.value))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return MonthlyFinanceSummary(
      totalSpent: totalSpent,
      totalBudget: totalBudget,
      transactionCount: expenses.length,
      spentByCategory: spentByCategory,
      dailySpending: dailySpending,
    );
  }
}

/// Provider du repository finance
final financeRepositoryProvider = Provider<FinanceRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final user = ref.watch(currentUserProvider);
  if (user == null) throw Exception('Non authentifié');
  return FinanceRepository(client, user.id);
});

import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense_model.freezed.dart';
part 'expense_model.g.dart';

@freezed
class ExpenseModel with _$ExpenseModel {
  const factory ExpenseModel({
    required String id,
    required String userId,
    required String categoryId,
    required int amount,          // Montant en FCFA (entier)
    String? description,
    required DateTime date,
    @Default('cash') String paymentMethod,
    @Default(false) bool isRecurring,
    // Relations chargées à la volée
    ExpenseCategoryModel? category,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ExpenseModel;

  factory ExpenseModel.fromJson(Map<String, dynamic> json) =>
      _$ExpenseModelFromJson(json);
}

@freezed
class ExpenseCategoryModel with _$ExpenseCategoryModel {
  const factory ExpenseCategoryModel({
    required String id,
    String? userId,
    required String name,
    @Default('💳') String icon,
    @Default('#6C63FF') String color,
    @Default(false) bool isSystem,
    required DateTime createdAt,
  }) = _ExpenseCategoryModel;

  factory ExpenseCategoryModel.fromJson(Map<String, dynamic> json) =>
      _$ExpenseCategoryModelFromJson(json);
}

@freezed
class BudgetModel with _$BudgetModel {
  const factory BudgetModel({
    required String id,
    required String userId,
    required String categoryId,
    required int amount,          // Montant en FCFA
    required int month,
    required int year,
    // Calculé côté client
    @Default(0) int spent,
    // Relations
    ExpenseCategoryModel? category,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _BudgetModel;

  const BudgetModel._();

  /// Solde restant
  int get remaining => amount - spent;

  /// Pourcentage utilisé (0.0 → 1.0)
  double get usageRatio => amount == 0 ? 0 : (spent / amount).clamp(0.0, 1.0);

  /// Dépassement du budget
  bool get isOverBudget => spent > amount;

  factory BudgetModel.fromJson(Map<String, dynamic> json) =>
      _$BudgetModelFromJson(json);
}

/// Résumé financier mensuel
class MonthlyFinanceSummary {
  final int totalSpent;
  final int? totalBudget;
  final int transactionCount;
  final Map<String, int> spentByCategory;
  final List<DailySpending> dailySpending;

  const MonthlyFinanceSummary({
    required this.totalSpent,
    this.totalBudget,
    required this.transactionCount,
    required this.spentByCategory,
    required this.dailySpending,
  });

  int? get balance =>
      totalBudget != null ? totalBudget! - totalSpent : null;

  String get formattedTotal => '${_formatFcfa(totalSpent)} FCFA';

  static String _formatFcfa(int amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    }
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}k';
    }
    return amount.toString();
  }
}

class DailySpending {
  final DateTime date;
  final int amount;

  const DailySpending({required this.date, required this.amount});
}

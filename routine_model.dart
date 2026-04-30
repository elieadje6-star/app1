import 'package:freezed_annotation/freezed_annotation.dart';

part 'routine_model.freezed.dart';
part 'routine_model.g.dart';

@freezed
class RoutineModel with _$RoutineModel {
  const factory RoutineModel({
    required String id,
    required String userId,
    required String title,
    String? description,
    @Default('✅') String icon,
    @Default('#6C63FF') String color,
    @Default(10) int xpReward,
    @Default('general') String category,
    @Default('daily') String frequency,
    @Default([1, 2, 3, 4, 5, 6, 7]) List<int> targetDays,
    String? reminderTime,
    @Default(true) bool isActive,
    @Default(0) int orderIndex,
    // État courant (non persisté, calculé)
    @Default(false) bool isCompletedToday,
    @Default(0) int currentStreak,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _RoutineModel;

  factory RoutineModel.fromJson(Map<String, dynamic> json) =>
      _$RoutineModelFromJson(json);
}

/// Modèle d'une completion de routine
@freezed
class RoutineCompletion with _$RoutineCompletion {
  const factory RoutineCompletion({
    required String id,
    required String routineId,
    required String userId,
    required DateTime completedAt,
    required DateTime completionDate,
    String? mood,
    String? note,
  }) = _RoutineCompletion;

  factory RoutineCompletion.fromJson(Map<String, dynamic> json) =>
      _$RoutineCompletionFromJson(json);
}

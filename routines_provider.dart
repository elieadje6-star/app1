import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/models/routine_model.dart';
import '../../data/repositories/routines_repository.dart';

part 'routines_provider.g.dart';

// ── Profil utilisateur ──────────────────────────────────────────
@riverpod
Future<Map<String, dynamic>> userProfile(UserProfileRef ref) async {
  final repo = ref.watch(routinesRepositoryProvider);
  return repo.getUserProfile();
}

// ── Liste des routines ──────────────────────────────────────────
@riverpod
Future<List<RoutineModel>> routinesList(RoutinesListRef ref) async {
  final repo = ref.watch(routinesRepositoryProvider);
  return repo.getRoutines();
}

// ── Actions routines ────────────────────────────────────────────
@riverpod
class RoutinesNotifier extends _$RoutinesNotifier {
  @override
  Future<List<RoutineModel>> build() async {
    final repo = ref.watch(routinesRepositoryProvider);
    return repo.getRoutines();
  }

  Future<void> toggleRoutine(String routineId, bool isCompleted) async {
    final repo = ref.read(routinesRepositoryProvider);

    // Mise à jour optimiste de l'UI
    state = state.whenData((routines) {
      return routines.map((r) {
        if (r.id == routineId) {
          return r.copyWith(isCompletedToday: !isCompleted);
        }
        return r;
      }).toList();
    });

    try {
      if (isCompleted) {
        await repo.uncompleteRoutine(routineId);
      } else {
        await repo.completeRoutine(routineId);
      }
      // Rafraîchir le profil (XP mis à jour)
      ref.invalidate(userProfileProvider);
    } catch (e) {
      // Rollback en cas d'erreur
      ref.invalidateSelf();
    }
  }

  Future<void> createRoutine({
    required String title,
    String? description,
    String icon = '✅',
    String color = '#6C63FF',
    int xpReward = 10,
  }) async {
    final repo = ref.read(routinesRepositoryProvider);
    await repo.createRoutine(
      title: title,
      description: description,
      icon: icon,
      color: color,
      xpReward: xpReward,
    );
    ref.invalidateSelf();
  }

  Future<void> deleteRoutine(String routineId) async {
    final repo = ref.read(routinesRepositoryProvider);
    await repo.deleteRoutine(routineId);
    ref.invalidateSelf();
  }
}

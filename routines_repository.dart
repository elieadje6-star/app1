import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/providers/auth_provider.dart';
import '../models/routine_model.dart';

class RoutinesRepository {
  final SupabaseClient _client;
  final String _userId;

  RoutinesRepository(this._client, this._userId);

  // ── LIRE ──────────────────────────────────────────────────────

  Future<List<RoutineModel>> getRoutines() async {
    final data = await _client
        .from('routines')
        .select()
        .eq('user_id', _userId)
        .eq('is_active', true)
        .order('order_index');

    final routines = (data as List)
        .map((e) => RoutineModel.fromJson(e as Map<String, dynamic>))
        .toList();

    // Enrichir avec l'état du jour
    final today = DateTime.now();
    final completedToday = await _getCompletedTodayIds(today);

    return routines.map((r) {
      return r.copyWith(isCompletedToday: completedToday.contains(r.id));
    }).toList();
  }

  Future<Set<String>> _getCompletedTodayIds(DateTime date) async {
    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final data = await _client
        .from('routine_completions')
        .select('routine_id')
        .eq('user_id', _userId)
        .eq('completion_date', dateStr);

    return (data as List).map((e) => e['routine_id'] as String).toSet();
  }

  // ── CRÉER ─────────────────────────────────────────────────────

  Future<RoutineModel> createRoutine({
    required String title,
    String? description,
    String icon = '✅',
    String color = '#6C63FF',
    int xpReward = 10,
    String category = 'general',
  }) async {
    final data = await _client.from('routines').insert({
      'user_id': _userId,
      'title': title,
      'description': description,
      'icon': icon,
      'color': color,
      'xp_reward': xpReward,
      'category': category,
    }).select().single();

    return RoutineModel.fromJson(data);
  }

  // ── COMPLÉTER ─────────────────────────────────────────────────

  Future<void> completeRoutine(String routineId, {String? mood}) async {
    final today = DateTime.now();
    final dateStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    // Enregistrer la complétion (upsert = pas de doublons)
    await _client.from('routine_completions').upsert({
      'routine_id': routineId,
      'user_id': _userId,
      'completion_date': dateStr,
      'mood': mood,
    }, onConflict: 'routine_id,completion_date');

    // Récupérer l'XP de la routine et le créditer
    final routine = await _client
        .from('routines')
        .select('xp_reward')
        .eq('id', routineId)
        .single();

    await _client.rpc('update_user_xp', params: {
      'p_user_id': _userId,
      'p_xp_gained': routine['xp_reward'],
    });
  }

  // ── DÉCOMPLÉTER ───────────────────────────────────────────────

  Future<void> uncompleteRoutine(String routineId) async {
    final today = DateTime.now();
    final dateStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    await _client
        .from('routine_completions')
        .delete()
        .eq('routine_id', routineId)
        .eq('completion_date', dateStr);
  }

  // ── SUPPRIMER ─────────────────────────────────────────────────

  Future<void> deleteRoutine(String routineId) async {
    await _client
        .from('routines')
        .update({'is_active': false})
        .eq('id', routineId)
        .eq('user_id', _userId);
  }

  // ── STATS STREAK ──────────────────────────────────────────────

  Future<int> getUserStreak() async {
    final data = await _client
        .from('profiles')
        .select('streak_days')
        .eq('id', _userId)
        .single();
    return data['streak_days'] as int? ?? 0;
  }

  // ── PROFIL ────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getUserProfile() async {
    return await _client
        .from('profiles')
        .select('level, xp, xp_to_next, total_xp, streak_days, longest_streak, full_name, avatar_url')
        .eq('id', _userId)
        .single();
  }
}

final routinesRepositoryProvider = Provider<RoutinesRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final user = ref.watch(currentUserProvider);
  if (user == null) throw Exception('Non authentifié');
  return RoutinesRepository(client, user.id);
});

import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  final SupabaseClient _client;

  ProfileRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<Map<String, dynamic>?> getProfileById(String userId) async {
    if (userId.trim().isEmpty) {
      throw ArgumentError('ID pengguna wajib diisi.');
    }

    try {
      final response = await _client
          .from('profiles')
          .select('id, role, created_at')
          .eq('id', userId)
          .maybeSingle();

      return response;
    } on PostgrestException {
      rethrow;
    } catch (error) {
      throw Exception('Gagal mengambil profil pengguna: $error');
    }
  }

  Future<Map<String, dynamic>?> getCurrentProfile() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw StateError('Tidak ada pengguna yang sedang login.');
    }

    return getProfileById(user.id);
  }
}

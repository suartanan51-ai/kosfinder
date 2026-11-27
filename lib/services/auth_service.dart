import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/profile_repository.dart';

class AuthService {
  final SupabaseClient _client;
  late final ProfileRepository _profileRepository;

  AuthService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client {
    _profileRepository = ProfileRepository(client: _client);
  }

  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();

    if (normalizedEmail.isEmpty) {
      throw ArgumentError('Email wajib diisi.');
    }
    if (password.isEmpty) {
      throw ArgumentError('Password wajib diisi.');
    }

    try {
      final response = await _client.auth.signInWithPassword(
        email: normalizedEmail,
        password: password,
      );
      return response.user;
    } on AuthException {
      rethrow;
    } catch (error) {
      throw Exception('Terjadi kesalahan saat login: $error');
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<Map<String, dynamic>?> getProfile(String userId) {
    return _profileRepository.getProfileById(userId);
  }

  Future<Map<String, dynamic>?> getCurrentProfile() {
    return _profileRepository.getCurrentProfile();
  }
}

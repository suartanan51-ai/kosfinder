import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client;

  AuthService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  /// Login menggunakan email dan password.
  ///
  /// Mengembalikan User jika login berhasil.
  /// AuthException diteruskan jika kredensial tidak valid.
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
}

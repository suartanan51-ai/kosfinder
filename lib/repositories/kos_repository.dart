import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

class KosRepository {
  KosRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<Kos>> getApprovedKos() async {
    try {
      final response = await _client
          .from('kos')
          .select()
          .eq('status', 'approved')
          .order('created_at', ascending: false);

      return response.map((item) => Kos.fromJson(item)).toList();
    } on PostgrestException {
      rethrow;
    } catch (error) {
      throw Exception('Gagal mengambil daftar kos: $error');
    }
  }

  Future<List<Kos>> searchApprovedKosByName(String name) async {
    try {
      final keyword = name.trim();

      final response = await _client
          .from('kos')
          .select()
          .eq('status', 'approved')
          .ilike('name', '%$keyword%')
          .order('created_at', ascending: false);

      return response.map((item) => Kos.fromJson(item)).toList();
    } on PostgrestException {
      rethrow;
    } catch (error) {
      throw Exception('Gagal mencari kos: $error');
    }
  }
}

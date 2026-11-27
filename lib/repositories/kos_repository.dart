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

  Future<List<Kos>> getMyKos() async {
    try {
      final user = _client.auth.currentUser;

      if (user == null) {
        throw StateError('Pengguna belum login.');
      }

      final response = await _client
          .from('kos')
          .select()
          .eq('owner_id', user.id)
          .order('created_at', ascending: false);

      return response.map((item) => Kos.fromJson(item)).toList();
    } on PostgrestException {
      rethrow;
    } catch (error) {
      if (error is StateError) rethrow;
      throw Exception('Gagal mengambil daftar kos milik Anda: $error');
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

  Future<List<Kos>> filterApprovedKosByPrice({
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      var query = _client.from('kos').select().eq('status', 'approved');

      if (minPrice != null) {
        query = query.gte('price', minPrice);
      }

      if (maxPrice != null) {
        query = query.lte('price', maxPrice);
      }

      final response = await query.order('created_at', ascending: false);

      return response.map((item) => Kos.fromJson(item)).toList();
    } on PostgrestException {
      rethrow;
    } catch (error) {
      throw Exception('Gagal memfilter kos: $error');
    }
  }

  Future<List<Kos>> searchAndFilterApprovedKos({
    String name = '',
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      var query = _client.from('kos').select().eq('status', 'approved');

      final keyword = name.trim();

      if (keyword.isNotEmpty) {
        query = query.ilike('name', '%$keyword%');
      }

      if (minPrice != null) {
        query = query.gte('price', minPrice);
      }

      if (maxPrice != null) {
        query = query.lte('price', maxPrice);
      }

      final response = await query.order('created_at', ascending: false);

      return response.map((item) => Kos.fromJson(item)).toList();
    } on PostgrestException {
      rethrow;
    } catch (error) {
      throw Exception('Gagal mencari dan memfilter kos: $error');
    }
  }
}

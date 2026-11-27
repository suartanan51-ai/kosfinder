import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

class KosRepository {
  KosRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<Kos> createKos({
    required String name,
    required double price,
    required String facilities,
    required String address,
    required Uint8List photoBytes,
    required String photoExtension,
    required String photoContentType,
    required double latitude,
    required double longitude,
  }) async {
    final user = _client.auth.currentUser;

    if (user == null) throw StateError('Silakan login terlebih dahulu.');
    if (photoBytes.isEmpty) throw ArgumentError('Foto kamar wajib dipilih.');

    final photoPath =
        '${user.id}/${DateTime.now().microsecondsSinceEpoch}.$photoExtension';

    try {
      await _client.storage
          .from('kos-photos')
          .uploadBinary(
            photoPath,
            photoBytes,
            fileOptions: FileOptions(
              contentType: photoContentType,
              upsert: false,
            ),
          );

      try {
        final response = await _client
            .from('kos')
            .insert({
              'owner_id': user.id,
              'name': name.trim(),
              'price': price,
              'facilities': facilities.trim(),
              'photo_path': photoPath,
              'address': address.trim(),
              'latitude': latitude,
              'longitude': longitude,
              'status': 'pending',
            })
            .select()
            .single();

        return Kos.fromJson(response);
      } catch (_) {
        await _client.storage.from('kos-photos').remove([photoPath]);
        rethrow;
      }
    } on PostgrestException {
      rethrow;
    } catch (error) {
      if (error is StateError || error is ArgumentError) rethrow;
      throw Exception('Gagal menyimpan data kos: $error');
    }
  }

  Future<Kos> updateKos({
    required Kos kos,
    required String name,
    required double price,
    required String facilities,
    required String address,
    required double latitude,
    required double longitude,
    Uint8List? photoBytes,
    String photoExtension = 'jpg',
    String photoContentType = 'image/jpeg',
  }) async {
    final user = _client.auth.currentUser;

    if (user == null) throw StateError('Silakan login terlebih dahulu.');

    if (kos.ownerId != user.id) {
      throw StateError('Anda tidak memiliki izin mengubah kos ini.');
    }

    String updatedPhotoPath = kos.photoPath;
    String? newPhotoPath;

    try {
      if (photoBytes != null) {
        newPhotoPath =
            '${user.id}/${DateTime.now().microsecondsSinceEpoch}.$photoExtension';

        await _client.storage
            .from('kos-photos')
            .uploadBinary(
              newPhotoPath,
              photoBytes,
              fileOptions: FileOptions(
                contentType: photoContentType,
                upsert: false,
              ),
            );

        updatedPhotoPath = newPhotoPath;
      }

      try {
        final response = await _client
            .from('kos')
            .update({
              'name': name.trim(),
              'price': price,
              'facilities': facilities.trim(),
              'photo_path': updatedPhotoPath,
              'address': address.trim(),
              'latitude': latitude,
              'longitude': longitude,
            })
            .eq('id', kos.id)
            .eq('owner_id', user.id)
            .select()
            .maybeSingle();

        if (response == null) {
          throw StateError('Data kos tidak ditemukan atau bukan milik Anda.');
        }

        final updatedKos = Kos.fromJson(response);

        if (newPhotoPath != null) {
          try {
            await _client.storage.from('kos-photos').remove([kos.photoPath]);
          } catch (_) {
            // Data sudah berhasil diperbarui; foto lama bisa dibersihkan nanti.
          }
        }

        return updatedKos;
      } catch (_) {
        if (newPhotoPath != null) {
          try {
            await _client.storage.from('kos-photos').remove([newPhotoPath]);
          } catch (_) {}
        }
        rethrow;
      }
    } on PostgrestException {
      rethrow;
    } catch (error) {
      if (error is StateError) rethrow;
      throw Exception('Gagal memperbarui data kos: $error');
    }
  }

  Future<void> deleteKos(Kos kos) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw StateError('Silakan login terlebih dahulu.');
    }

    if (kos.ownerId != user.id) {
      throw StateError('Anda tidak memiliki izin menghapus kos ini.');
    }

    try {
      final response = await _client
          .from('kos')
          .delete()
          .eq('id', kos.id)
          .eq('owner_id', user.id)
          .select('id')
          .maybeSingle();

      if (response == null) {
        throw StateError('Data kos tidak ditemukan atau bukan milik Anda.');
      }

      if (kos.photoPath.startsWith('${user.id}/')) {
        try {
          await _client.storage.from('kos-photos').remove([kos.photoPath]);
        } catch (_) {
          // Data kos sudah terhapus; foto yang gagal dihapus bisa dibersihkan nanti.
        }
      }
    } on PostgrestException {
      rethrow;
    } catch (error) {
      if (error is StateError) rethrow;
      throw Exception('Gagal menghapus data kos: $error');
    }
  }

  Future<Kos> resubmitRejectedKos({
    required Kos kos,
    required String name,
    required double price,
    required String facilities,
    required String address,
    required double latitude,
    required double longitude,
    Uint8List? photoBytes,
    String photoExtension = 'jpg',
    String photoContentType = 'image/jpeg',
  }) async {
    if (kos.status != 'rejected') {
      throw StateError('Hanya pengajuan yang ditolak dapat dikirim ulang.');
    }

    final updatedKos = await updateKos(
      kos: kos,
      name: name,
      price: price,
      facilities: facilities,
      address: address,
      latitude: latitude,
      longitude: longitude,
      photoBytes: photoBytes,
      photoExtension: photoExtension,
      photoContentType: photoContentType,
    );

    if (updatedKos.status != 'pending') {
      throw StateError('Pengajuan belum berhasil dikirim ulang.');
    }

    return updatedKos;
  }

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

      if (user == null) throw StateError('Pengguna belum login.');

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

      if (minPrice != null) query = query.gte('price', minPrice);
      if (maxPrice != null) query = query.lte('price', maxPrice);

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

      if (minPrice != null) query = query.gte('price', minPrice);
      if (maxPrice != null) query = query.lte('price', maxPrice);

      final response = await query.order('created_at', ascending: false);
      return response.map((item) => Kos.fromJson(item)).toList();
    } on PostgrestException {
      rethrow;
    } catch (error) {
      throw Exception('Gagal mencari dan memfilter kos: $error');
    }
  }

  Future<void> _ensureAdmin() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('Silakan login terlebih dahulu.');
    }

    final profile = await _client
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();

    if (profile == null || profile['role'] != 'admin') {
      throw StateError('Hanya admin yang dapat memeriksa pengajuan.');
    }
  }

  Future<void> approveSubmission(String kosId) async {
    await _ensureAdmin();

    final result = await _client
        .from('kos')
        .update({'status': 'approved', 'rejection_reason': null})
        .eq('id', kosId)
        .eq('status', 'pending')
        .select('id')
        .maybeSingle();

    if (result == null) {
      throw StateError('Pengajuan tidak ditemukan atau sudah diperiksa.');
    }
  }

  Future<void> rejectSubmission({
    required String kosId,
    required String reason,
  }) async {
    final cleanReason = reason.trim();
    if (cleanReason.isEmpty) {
      throw ArgumentError('Alasan penolakan wajib diisi.');
    }

    await _ensureAdmin();

    final result = await _client
        .from('kos')
        .update({'status': 'rejected', 'rejection_reason': cleanReason})
        .eq('id', kosId)
        .eq('status', 'pending')
        .select('id')
        .maybeSingle();

    if (result == null) {
      throw StateError('Pengajuan tidak ditemukan atau sudah diperiksa.');
    }
  }

  Future<List<Kos>> getPendingSubmissions() async {
    try {
      final user = _client.auth.currentUser;

      if (user == null) {
        throw StateError('Silakan login terlebih dahulu.');
      }

      final profile = await _client
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();

      if (profile == null || profile['role'] != 'admin') {
        throw StateError('Hanya admin yang dapat melihat antrean pengajuan.');
      }

      final response = await _client
          .from('kos')
          .select()
          .eq('status', 'pending')
          .order('created_at', ascending: true);

      return response.map((item) => Kos.fromJson(item)).toList();
    } on PostgrestException {
      rethrow;
    } catch (error) {
      if (error is StateError) rethrow;
      throw Exception('Gagal mengambil antrean pengajuan: $error');
    }
  }

  String photoUrl(String photoPath) {
    return _client.storage.from('kos-photos').getPublicUrl(photoPath);
  }
}

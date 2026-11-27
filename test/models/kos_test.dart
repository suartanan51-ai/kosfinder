import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';

void main() {
  final sample = {
    'id': 'kos-001',
    'owner_id': 'owner-001',
    'name': 'Kos Singaraja',
    'price': 900000,
    'facilities': 'WiFi, kamar mandi',
    'photo_path': 'owner-001/kamar.jpg',
    'address': 'Singaraja',
    'latitude': -8.112,
    'longitude': 115.088,
    'status': 'approved',
    'rejection_reason': null,
    'reviewed_by': null,
    'reviewed_at': null,
    'created_at': '2026-11-28T08:00:00.000Z',
    'updated_at': '2026-11-28T08:00:00.000Z',
  };

  test('mem-parsing data kos dengan benar', () {
    final kos = Kos.fromJson(sample);

    expect(kos.name, 'Kos Singaraja');
    expect(kos.price, 900000.0);
    expect(kos.latitude, -8.112);
    expect(kos.longitude, 115.088);
  });

  test('menerima harga dan koordinat dalam bentuk angka desimal', () {
    final data = {
      ...sample,
      'price': 1250000.50,
      'latitude': -8.12345,
      'longitude': 115.12345,
    };

    final kos = Kos.fromJson(data);

    expect(kos.price, 1250000.50);
    expect(kos.latitude, -8.12345);
    expect(kos.longitude, 115.12345);
  });

  test('menerima koordinat dan informasi opsional null', () {
    final data = {
      ...sample,
      'latitude': null,
      'longitude': null,
      'address': null,
    };

    final kos = Kos.fromJson(data);

    expect(kos.latitude, isNull);
    expect(kos.longitude, isNull);
    expect(kos.address, isNull);
  });

  test('mengubah model kos kembali menjadi JSON', () {
    final kos = Kos.fromJson(sample);
    final json = kos.toJson();

    expect(json['name'], 'Kos Singaraja');
    expect(json['price'], 900000.0);
    expect(json['status'], 'approved');
  });
}

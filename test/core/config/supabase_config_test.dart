import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/config/supabase_config.dart';

void main() {
  group('SupabaseConfig', () {
    test('menerima URL dan anon key yang terisi', () {
      const config = SupabaseConfig(
        url: 'https://example.supabase.co',
        anonKey: 'example-anon-key',
      );

      expect(() => config.validate(), returnsNormally);
    });

    test('menolak URL kosong', () {
      const config = SupabaseConfig(url: '', anonKey: 'example-anon-key');

      expect(() => config.validate(), throwsArgumentError);
    });

    test('menolak anon key kosong', () {
      const config = SupabaseConfig(
        url: 'https://example.supabase.co',
        anonKey: '',
      );

      expect(() => config.validate(), throwsArgumentError);
    });
  });
}

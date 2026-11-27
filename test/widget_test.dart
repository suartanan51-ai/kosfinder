import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';

void main() {
  testWidgets('KosFinder menampilkan halaman utama', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('KosFinder'), findsOneWidget);
    expect(find.text('Selamat datang di KosFinder!'), findsOneWidget);
  });
}

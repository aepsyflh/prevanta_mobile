import 'package:flutter_test/flutter_test.dart';
import 'package:prevanta_mobile/app/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PrevantaApp());

    // Verifikasi widget dasar berhasil di-render
    expect(find.byType(PrevantaApp), findsOneWidget);
  });
}
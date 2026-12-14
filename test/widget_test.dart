import 'package:flutter_test/flutter_test.dart';
import 'package:atur_toko/main.dart';

void main() {
  testWidgets('AturToko app renders navigation bar', (WidgetTester tester) async {
    await tester.pumpWidget(const AturTokoApp());
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Karyawan'), findsOneWidget);
    expect(find.text('Toko'), findsOneWidget);
    expect(find.text('Penempatan'), findsOneWidget);
  });
}

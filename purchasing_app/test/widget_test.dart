import 'package:flutter_test/flutter_test.dart';
import 'package:purchasing_app/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const PurchasingApp());
  });
}
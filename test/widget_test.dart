import 'package:flutter_test/flutter_test.dart';
import 'package:naftkesha/main.dart';

void main() {
  testWidgets('dashboard shell renders core modules', (tester) async {
    await tester.pumpWidget(const NaftkeshaApp());
    expect(find.text('نفتکش‌های تدارکاتی اصفهان'), findsOneWidget);
    expect(find.text('لیست خروج سرویس'), findsOneWidget);
    expect(find.text('دریافت و پرداخت'), findsOneWidget);
    expect(find.text('تحویل به حسابداری'), findsOneWidget);
  });
}

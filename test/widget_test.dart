import 'package:flutter_test/flutter_test.dart';
import 'package:naftkesha/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('dashboard shell renders consolidated modules during free trial', (tester) async {
    await tester.pumpWidget(const NaftkeshaApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('نفتکش‌های تدارکاتی اصفهان'), findsOneWidget);
    expect(find.text('رانندگان، طرف‌حساب‌ها و ناوگان'), findsOneWidget);
    expect(find.text('لیست خروج و امور مالی'), findsOneWidget);
    expect(find.text('دفتر حساب طرف‌حساب'), findsOneWidget);
    expect(find.text('تحویل به حسابداری'), findsOneWidget);
    expect(find.text('گزارش‌ها و خروجی'), findsOneWidget);
  });
}

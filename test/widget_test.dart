import 'package:flutter_test/flutter_test.dart';
import 'package:naftkesha/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('dashboard shell renders core modules during free trial', (tester) async {
    await tester.pumpWidget(const NaftkeshaApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('نفتکش‌های تدارکاتی اصفهان'), findsOneWidget);
    expect(find.text('لیست خروج سرویس'), findsOneWidget);
    expect(find.text('دریافت و پرداخت'), findsOneWidget);
    expect(find.text('تحویل به حسابداری'), findsOneWidget);
  });
}

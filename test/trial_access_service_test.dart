import 'package:flutter_test/flutter_test.dart';
import 'package:naftkesha/core/licensing/trial_access_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('starts a full 60-day trial on first launch without exposing a banner', () async {
    final start = DateTime.utc(2026, 12, 22, 10);
    final state = await TrialAccessService().load(now: start);
    expect(state.isExpired, isFalse);
    expect(state.daysRemaining, 60);
  });

  test('allows full access before the 60-day boundary', () async {
    final start = DateTime.utc(2026, 12, 22, 10);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      'naftkesha.license.trial_started_at.v1',
      start.millisecondsSinceEpoch,
    );
    await prefs.setInt(
      'naftkesha.license.last_seen_at.v1',
      start.millisecondsSinceEpoch,
    );

    final state = await TrialAccessService().load(
      now: start.add(const Duration(days: 59, hours: 23, minutes: 59)),
    );
    expect(state.isExpired, isFalse);
    expect(state.daysRemaining, 1);
  });

  test('expires exactly after 60 days', () async {
    final start = DateTime.utc(2026, 12, 22, 10);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      'naftkesha.license.trial_started_at.v1',
      start.millisecondsSinceEpoch,
    );
    await prefs.setInt(
      'naftkesha.license.last_seen_at.v1',
      start.millisecondsSinceEpoch,
    );

    final state = await TrialAccessService().load(
      now: start.add(const Duration(days: 60)),
    );
    expect(state.isExpired, isTrue);
    expect(state.daysRemaining, 0);
  });

  test('detects a system clock moved backwards', () async {
    final start = DateTime.utc(2026, 12, 22, 10);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      'naftkesha.license.trial_started_at.v1',
      start.millisecondsSinceEpoch,
    );
    await prefs.setInt(
      'naftkesha.license.last_seen_at.v1',
      start.add(const Duration(days: 2)).millisecondsSinceEpoch,
    );

    final state = await TrialAccessService().load(
      now: start.add(const Duration(days: 1)),
    );
    expect(state.clockRollbackDetected, isTrue);
  });
}

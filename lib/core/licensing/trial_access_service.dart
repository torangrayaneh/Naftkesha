import 'package:shared_preferences/shared_preferences.dart';

class TrialAccessState {
  const TrialAccessState({
    required this.startedAt,
    required this.daysRemaining,
    required this.isExpired,
    required this.clockRollbackDetected,
  });

  final DateTime startedAt;
  final int daysRemaining;
  final bool isExpired;
  final bool clockRollbackDetected;
}

class TrialAccessService {
  static const int trialDays = 60;
  // Keep these keys stable: changing them would restart existing trials.
  static const _startedAtKey = 'naftkesha.license.trial_started_at.v1';
  static const _lastSeenAtKey = 'naftkesha.license.last_seen_at.v1';

  Future<TrialAccessState> load({DateTime? now}) async {
    final preferences = await SharedPreferences.getInstance();
    final current = (now ?? DateTime.now()).toUtc();
    final startedMillis = preferences.getInt(_startedAtKey);

    if (startedMillis == null) {
      final millis = current.millisecondsSinceEpoch;
      await preferences.setInt(_startedAtKey, millis);
      await preferences.setInt(_lastSeenAtKey, millis);
      return TrialAccessState(
        startedAt: current,
        daysRemaining: trialDays,
        isExpired: false,
        clockRollbackDetected: false,
      );
    }

    final startedAt = DateTime.fromMillisecondsSinceEpoch(startedMillis, isUtc: true);
    final lastSeenMillis = preferences.getInt(_lastSeenAtKey) ?? startedMillis;
    final lastSeenAt = DateTime.fromMillisecondsSinceEpoch(lastSeenMillis, isUtc: true);
    final rollback = current.isBefore(lastSeenAt.subtract(const Duration(minutes: 5)));
    if (!rollback && current.isAfter(lastSeenAt)) {
      await preferences.setInt(_lastSeenAtKey, current.millisecondsSinceEpoch);
    }

    final elapsed = current.difference(startedAt);
    final expired = elapsed >= const Duration(days: trialDays);
    final remaining = expired ? 0 : (trialDays - elapsed.inDays).clamp(0, trialDays);
    return TrialAccessState(
      startedAt: startedAt,
      daysRemaining: remaining,
      isExpired: expired,
      clockRollbackDetected: rollback,
    );
  }
}

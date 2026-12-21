import 'ledger_entry.dart';

/// Deterministic ledger calculation. Draft entries are never included.
/// Signed balance convention: debit increases the balance, credit decreases it.
/// This is a technical default; the organization's accounting policy must approve it.
class LedgerCalculator {
  const LedgerCalculator();

  LedgerReport calculate({
    required Iterable<LedgerEntry> entries,
    required DateTime from,
    required DateTime through,
    int openingBalance = 0,
  }) {
    if (through.isBefore(from)) {
      throw ArgumentError.value(through, 'through', 'Must not precede from');
    }

    final posted = entries.where((e) => e.isPosted).toList()
      ..sort((a, b) {
        final byDate = a.transactionDate.compareTo(b.transactionDate);
        if (byDate != 0) return byDate;
        final byRecorded = a.recordedAt.compareTo(b.recordedAt);
        if (byRecorded != 0) return byRecorded;
        return a.id.compareTo(b.id);
      });

    DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);
    final startDay = dateOnly(from);
    final endDay = dateOnly(through);

    var opening = openingBalance;
    for (final entry in posted) {
      if (dateOnly(entry.transactionDate).isBefore(startDay)) {
        opening += entry.debit - entry.credit;
      }
    }

    final period = posted.where((e) {
      final day = dateOnly(e.transactionDate);
      return !day.isBefore(startDay) && !day.isAfter(endDay);
    }).toList(growable: false);

    var balance = opening;
    var debitTotal = 0;
    var creditTotal = 0;
    final lines = <LedgerLine>[];
    for (final entry in period) {
      debitTotal += entry.debit;
      creditTotal += entry.credit;
      balance += entry.debit - entry.credit;
      lines.add(LedgerLine(entry: entry, balanceAfter: balance));
    }

    return LedgerReport(
      openingBalance: opening,
      lines: List.unmodifiable(lines),
      debitTotal: debitTotal,
      creditTotal: creditTotal,
      closingBalance: balance,
    );
  }
}

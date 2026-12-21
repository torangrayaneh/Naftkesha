/// A finalized or draft movement in one account's ledger.
/// Amounts are stored as integer minor units (the project's configured currency unit).
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.transactionDate,
    required this.recordedAt,
    required this.description,
    required this.debit,
    required this.credit,
    this.isPosted = true,
  })  : assert(debit >= 0),
        assert(credit >= 0),
        assert(debit == 0 || credit == 0);

  final String id;
  final DateTime transactionDate;
  final DateTime recordedAt;
  final String description;
  final int debit;
  final int credit;
  final bool isPosted;
}

/// One row as it should appear in the ledger, including its running balance.
class LedgerLine {
  const LedgerLine({required this.entry, required this.balanceAfter});
  final LedgerEntry entry;
  /// Positive = debit balance; negative = credit balance.
  final int balanceAfter;
}

class LedgerReport {
  const LedgerReport({
    required this.openingBalance,
    required this.lines,
    required this.debitTotal,
    required this.creditTotal,
    required this.closingBalance,
  });

  /// Signed balance: positive is debit, negative is credit.
  final int openingBalance;
  final List<LedgerLine> lines;
  final int debitTotal;
  final int creditTotal;
  /// Signed balance: positive is debit, negative is credit.
  final int closingBalance;
}

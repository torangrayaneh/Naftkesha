import 'ledger_entry.dart';

/// The two cash directions for a driver's personal ledger.
/// This mapping is intentionally driver-specific; do not reuse it for cash,
/// bank, revenue, or expense accounts without an approved accounting policy.
enum DriverLedgerMovement {
  paymentToDriver,
  receiptFromDriver,
}

class DriverLedgerEntryFactory {
  const DriverLedgerEntryFactory();

  LedgerEntry create({
    required String id,
    required DateTime transactionDate,
    required DateTime recordedAt,
    required String description,
    required DriverLedgerMovement movement,
    required int amount,
    bool isPosted = false,
  }) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'Must be greater than zero');
    }

    switch (movement) {
      case DriverLedgerMovement.paymentToDriver:
        return LedgerEntry(
          id: id,
          transactionDate: transactionDate,
          recordedAt: recordedAt,
          description: description,
          debit: amount,
          credit: 0,
          isPosted: isPosted,
        );
      case DriverLedgerMovement.receiptFromDriver:
        return LedgerEntry(
          id: id,
          transactionDate: transactionDate,
          recordedAt: recordedAt,
          description: description,
          debit: 0,
          credit: amount,
          isPosted: isPosted,
        );
    }
  }
}

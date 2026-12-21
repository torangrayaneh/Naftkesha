import 'package:flutter_test/flutter_test.dart';
import 'package:naftkesha/features/accounting/domain/driver_ledger_entry_factory.dart';

void main() {
  const factory = DriverLedgerEntryFactory();
  final date = DateTime(2026, 12, 21);

  test('payment to driver increases debit balance', () {
    final entry = factory.create(
      id: 'p1',
      transactionDate: date,
      recordedAt: date,
      description: 'پرداخت به راننده',
      movement: DriverLedgerMovement.paymentToDriver,
      amount: 20000000,
    );
    expect(entry.debit, 20000000);
    expect(entry.credit, 0);
  });

  test('receipt from driver increases credit balance', () {
    final entry = factory.create(
      id: 'r1',
      transactionDate: date,
      recordedAt: date,
      description: 'دریافت از راننده',
      movement: DriverLedgerMovement.receiptFromDriver,
      amount: 5000000,
    );
    expect(entry.debit, 0);
    expect(entry.credit, 5000000);
  });

  test('rejects zero or negative amounts', () {
    expect(
      () => factory.create(
        id: 'bad',
        transactionDate: date,
        recordedAt: date,
        description: 'invalid',
        movement: DriverLedgerMovement.paymentToDriver,
        amount: 0,
      ),
      throwsArgumentError,
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:naftkesha/core/storage/local_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists and updates counterparties locally', () async {
    final repository = await LocalRepository.create();
    await repository.saveCounterparty({
      'id': 'p1',
      'displayName': 'راننده اول',
    });
    await repository.saveCounterparty({
      'id': 'p1',
      'displayName': 'راننده اصلاح‌شده',
    });

    final records = await repository.listCounterparties();
    expect(records, hasLength(1));
    expect(records.single['displayName'], 'راننده اصلاح‌شده');
  });

  test('appends ledger transactions and rejects duplicate IDs', () async {
    final repository = await LocalRepository.create();
    final transaction = {
      'id': 't1',
      'amount': 250000,
      'movement': 'paymentToDriver',
    };
    await repository.appendLedgerTransaction(transaction);
    await expectLater(
      repository.appendLedgerTransaction(transaction),
      throwsArgumentError,
    );
    expect(await repository.listLedgerTransactions(), hasLength(1));
  });

  test('rejects zero or non-integer ledger amounts', () async {
    final repository = await LocalRepository.create();
    await expectLater(
      repository.appendLedgerTransaction({'id': 't1', 'amount': 0}),
      throwsArgumentError,
    );
    await expectLater(
      repository.appendLedgerTransaction({'id': 't2', 'amount': 1.5}),
      throwsArgumentError,
    );
  });
  test('validates driver payment and receipt directions', () async {
    final repository = await LocalRepository.create();
    final common = {
      'driverId': 'driver-1',
      'transactionDate': DateTime(2026, 12, 21).toIso8601String(),
      'recordedAt': DateTime(2026, 12, 21, 10).toIso8601String(),
      'amount': 1000,
      'isPosted': true,
      'description': 'تست',
    };

    await repository.appendDriverLedgerTransaction({
      ...common,
      'id': 'payment-1',
      'movement': 'paymentToDriver',
      'debit': 1000,
      'credit': 0,
    });
    await repository.appendDriverLedgerTransaction({
      ...common,
      'id': 'receipt-1',
      'movement': 'receiptFromDriver',
      'debit': 0,
      'credit': 1000,
    });

    await expectLater(
      repository.appendDriverLedgerTransaction({
        ...common,
        'id': 'wrong-direction',
        'movement': 'paymentToDriver',
        'debit': 0,
        'credit': 1000,
      }),
      throwsArgumentError,
    );

    expect(await repository.listLedgerTransactions(), hasLength(2));
  });

  test('rejects unposted driver movements and missing driver IDs', () async {
    final repository = await LocalRepository.create();
    final base = {
      'id': 'draft-driver',
      'transactionDate': DateTime(2026, 12, 21).toIso8601String(),
      'recordedAt': DateTime(2026, 12, 21, 10).toIso8601String(),
      'amount': 100,
      'movement': 'paymentToDriver',
      'debit': 100,
      'credit': 0,
      'isPosted': false,
    };
    await expectLater(
      repository.appendDriverLedgerTransaction(base),
      throwsArgumentError,
    );
    await expectLater(
      repository.appendDriverLedgerTransaction({
        ...base,
        'id': 'no-driver',
        'isPosted': true,
        'driverId': '',
      }),
      throwsArgumentError,
    );
  });

}

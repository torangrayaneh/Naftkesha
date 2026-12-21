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
}

import 'package:flutter_test/flutter_test.dart';
import 'package:naftkesha/features/accounting/domain/ledger_calculator.dart';
import 'package:naftkesha/features/accounting/domain/ledger_entry.dart';

void main() {
  final calculator = LedgerCalculator();
  final from = DateTime(2026, 3, 21);
  final through = DateTime(2026, 3, 31);

  LedgerEntry entry(String id, int day, int debit, int credit,
      {bool posted = true, int minute = 0}) => LedgerEntry(
        id: id,
        transactionDate: DateTime(2026, 3, day),
        recordedAt: DateTime(2026, 3, day, 9, minute),
        description: id,
        debit: debit,
        credit: credit,
        isPosted: posted,
      );

  test('calculates opening, period totals and running/closing balance', () {
    final report = calculator.calculate(
      from: from,
      through: through,
      openingBalance: 100,
      entries: [
        entry('before', 20, 50, 0),
        entry('expense', 22, 300, 0),
        entry('receipt', 24, 0, 120),
      ],
    );

    expect(report.openingBalance, 150);
    expect(report.debitTotal, 300);
    expect(report.creditTotal, 120);
    expect(report.lines.map((e) => e.balanceAfter), [450, 330]);
    expect(report.closingBalance, 330);
  });

  test('excludes drafts and entries outside report period', () {
    final report = calculator.calculate(
      from: from,
      through: through,
      entries: [
        entry('draft', 22, 900, 0, posted: false),
        LedgerEntry(
          id: 'after',
          transactionDate: DateTime(2026, 4, 1),
          recordedAt: DateTime(2026, 4, 1, 9),
          description: 'after', debit: 500, credit: 0,
        ),
        entry('inside', 25, 0, 75),
      ],
    );
    expect(report.lines, hasLength(1));
    expect(report.creditTotal, 75);
    expect(report.closingBalance, -75);
  });

  test('includes transactions throughout the final calendar day', () {
    final report = calculator.calculate(
      from: from,
      through: through,
      entries: [
        LedgerEntry(
          id: 'last-day', transactionDate: DateTime(2026, 3, 31, 23, 59),
          recordedAt: DateTime(2026, 3, 31, 23, 59),
          description: 'last day', debit: 25, credit: 0,
        ),
      ],
    );
    expect(report.debitTotal, 25);
    expect(report.closingBalance, 25);
  });

  test('sorts by transaction date, recording time, then id', () {
    final report = calculator.calculate(
      from: from,
      through: through,
      entries: [
        entry('b', 22, 20, 0, minute: 2),
        entry('c', 22, 30, 0, minute: 2),
        entry('a', 22, 10, 0, minute: 1),
      ],
    );
    expect(report.lines.map((e) => e.entry.id), ['a', 'b', 'c']);
  });

  test('rejects reversed date range', () {
    expect(
      () => calculator.calculate(
        from: through,
        through: from,
        entries: const [],
      ),
      throwsArgumentError,
    );
  });
}

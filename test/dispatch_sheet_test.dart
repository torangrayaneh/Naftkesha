import 'package:flutter_test/flutter_test.dart';
import 'package:naftkesha/features/dispatch/domain/dispatch_sheet.dart';

void main() {
  DispatchItem item(String id, int row, int amount) => DispatchItem(
        id: id,
        counterpartyId: 'driver-1',
        rowNumber: row,
        amount: amount,
      );

  test('creates an immutable sheet and calculates total', () {
    final source = [item('a', 1, 1200000), item('b', 2, 800000)];
    final sheet = DispatchSheet(
      id: 'sheet-1',
      sheetNumber: 'OUT-0001',
      serviceDate: DateTime(2026, 12, 21),
      items: source,
    );

    source.add(item('c', 3, 100000));
    expect(sheet.items, hasLength(2));
    expect(sheet.totalAmount, 2000000);
    expect(() => sheet.items.add(item('d', 4, 1)), throwsUnsupportedError);
  });

  test('rejects empty sheets', () {
    expect(
      () => DispatchSheet(
        id: 'sheet-2',
        sheetNumber: 'OUT-0002',
        serviceDate: DateTime(2026, 12, 21),
        items: const [],
      ),
      throwsArgumentError,
    );
  });

  test('rejects duplicate row numbers', () {
    expect(
      () => DispatchSheet(
        id: 'sheet-3',
        sheetNumber: 'OUT-0003',
        serviceDate: DateTime(2026, 12, 21),
        items: [item('a', 1, 10), item('b', 1, 20)],
      ),
      throwsArgumentError,
    );
  });

  test('rejects duplicate item ids', () {
    expect(
      () => DispatchSheet(
        id: 'sheet-4',
        sheetNumber: 'OUT-0004',
        serviceDate: DateTime(2026, 12, 21),
        items: [item('same', 1, 10), item('same', 2, 20)],
      ),
      throwsArgumentError,
    );
  });
  test('stores optional vehicle id on a dispatch row', () {
    final row = DispatchItem(
      id: 'vehicle-row',
      counterpartyId: 'driver-1',
      vehicleId: 'truck-7',
      rowNumber: 1,
      amount: 500,
    );
    expect(row.vehicleId, 'truck-7');
  });

  test('rejects invalid row data at runtime', () {
    expect(
      () => DispatchItem(
        id: 'bad',
        counterpartyId: 'driver-1',
        rowNumber: 0,
        amount: 10,
      ),
      throwsArgumentError,
    );
    expect(
      () => DispatchItem(
        id: 'bad-amount',
        counterpartyId: 'driver-1',
        rowNumber: 1,
        amount: 0,
      ),
      throwsArgumentError,
    );
  });

}

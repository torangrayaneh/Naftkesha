import 'package:flutter_test/flutter_test.dart';
import 'package:naftkesha/features/parties/domain/counterparty.dart';

void main() {
  test('accepts a counterparty without a phone number', () {
    final party = Counterparty(id: 'p1', displayName: 'راننده نمونه');
    expect(party.phone, isNull);
    expect(party.isActive, isTrue);
  });

  test('rejects an empty display name', () {
    expect(
      () => Counterparty(id: 'p1', displayName: '  '),
      throwsArgumentError,
    );
  });

  test('rejects an invalid phone number', () {
    expect(
      () => Counterparty(
        id: 'p1',
        displayName: 'راننده نمونه',
        phone: 'abc',
      ),
      throwsArgumentError,
    );
  });
}

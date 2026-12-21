import 'package:flutter_test/flutter_test.dart';
import 'package:naftkesha/features/fleet/domain/vehicle.dart';

void main() {
  test('preserves plate number as text', () {
    final vehicle = Vehicle(
      id: 'v1',
      plateNumber: '۰۰۱-الف-۱۲',
      vehicleType: 'کامیون',
    );
    expect(vehicle.plateNumber, '۰۰۱-الف-۱۲');
    expect(vehicle.counterpartyId, isNull);
  });

  test('requires a plate number and vehicle type', () {
    expect(
      () => Vehicle(id: 'v1', plateNumber: ' ', vehicleType: 'کامیون'),
      throwsArgumentError,
    );
    expect(
      () => Vehicle(id: 'v1', plateNumber: '۱۲الف۳۴', vehicleType: ' '),
      throwsArgumentError,
    );
  });
}

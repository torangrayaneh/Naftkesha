/// Vehicle registered in the local fleet directory.
class Vehicle {
  Vehicle({
    required this.id,
    required this.plateNumber,
    required this.vehicleType,
    this.counterpartyId,
    this.description = '',
    this.isActive = true,
  }) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'شناسه خودرو الزامی است');
    }
    if (plateNumber.trim().isEmpty) {
      throw ArgumentError.value(
        plateNumber,
        'plateNumber',
        'شماره پلاک الزامی است',
      );
    }
    if (vehicleType.trim().isEmpty) {
      throw ArgumentError.value(
        vehicleType,
        'vehicleType',
        'نوع خودرو الزامی است',
      );
    }
    if (counterpartyId != null && counterpartyId!.trim().isEmpty) {
      throw ArgumentError.value(
        counterpartyId,
        'counterpartyId',
        'شناسه طرف‌حساب در صورت ثبت باید معتبر باشد',
      );
    }
  }

  final String id;
  /// Store plate as text to preserve Iranian letters and leading zeroes.
  final String plateNumber;
  final String vehicleType;
  final String? counterpartyId;
  final String description;
  final bool isActive;
}

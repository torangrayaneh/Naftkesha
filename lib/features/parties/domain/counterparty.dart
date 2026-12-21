/// A person or organization that can own a driver account.
/// Keep phone optional because legacy paper records may not include it.
class Counterparty {
  Counterparty({
    required this.id,
    required this.displayName,
    this.phone,
    this.description = '',
    this.isActive = true,
  }) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'شناسه طرف‌حساب الزامی است');
    }
    if (displayName.trim().isEmpty) {
      throw ArgumentError.value(
        displayName,
        'displayName',
        'نام طرف‌حساب الزامی است',
      );
    }
    final normalizedPhone = phone?.trim();
    if (normalizedPhone != null && normalizedPhone.isNotEmpty &&
        !RegExp(r'^[0-9+()\\-\\s]{7,20}$').hasMatch(normalizedPhone)) {
      throw ArgumentError.value(phone, 'phone', 'شماره تماس معتبر نیست');
    }
  }

  final String id;
  final String displayName;
  final String? phone;
  final String description;
  final bool isActive;
}

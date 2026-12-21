enum DispatchSheetStatus {
  draft,
  posted,
  handedOver,
  archived,
}

/// A single driver/vehicle service row on an outbound dispatch sheet.
class DispatchItem {
  DispatchItem({
    required this.id,
    required this.counterpartyId,
    required this.rowNumber,
    required this.amount,
    this.vehicleId,
    this.receiptNumber,
    this.description = '',
  }) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'شناسه ردیف الزامی است');
    }
    if (counterpartyId.trim().isEmpty) {
      throw ArgumentError.value(
        counterpartyId,
        'counterpartyId',
        'راننده یا طرف‌حساب الزامی است',
      );
    }
    if (rowNumber <= 0) {
      throw ArgumentError.value(rowNumber, 'rowNumber', 'شماره ردیف باید مثبت باشد');
    }
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'مبلغ باید مثبت باشد');
    }
    if (vehicleId != null && vehicleId!.trim().isEmpty) {
      throw ArgumentError.value(vehicleId, 'vehicleId', 'شناسه خودرو نامعتبر است');
    }
  }

  final String id;
  final String counterpartyId;
  final String? vehicleId;
  final int rowNumber;

  /// Integer amount in the currency unit configured by the application.
  final int amount;
  final String? receiptNumber;
  final String description;
}

/// Domain model for a numbered outbound service sheet.
/// Posted sheets are immutable at the domain boundary; corrections must be
/// represented by a separate correction/reversal workflow.
class DispatchSheet {
  DispatchSheet({
    required this.id,
    required this.sheetNumber,
    required this.serviceDate,
    required Iterable<DispatchItem> items,
    this.status = DispatchSheetStatus.draft,
    this.notes = '',
  }) : items = List.unmodifiable(items) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'شناسه لیست الزامی است');
    }
    if (sheetNumber.trim().isEmpty) {
      throw ArgumentError.value(sheetNumber, 'sheetNumber', 'شماره لیست الزامی است');
    }
    if (this.items.isEmpty) {
      throw ArgumentError('لیست خروج باید حداقل یک ردیف داشته باشد');
    }
    final rowNumbers = this.items.map((item) => item.rowNumber).toSet();
    if (rowNumbers.length != this.items.length) {
      throw ArgumentError('شماره ردیف‌ها در یک لیست نباید تکراری باشد');
    }
    final itemIds = this.items.map((item) => item.id).toSet();
    if (itemIds.length != this.items.length) {
      throw ArgumentError('شناسه ردیف‌ها باید یکتا باشد');
    }
  }

  final String id;
  final String sheetNumber;
  final DateTime serviceDate;
  final List<DispatchItem> items;
  final DispatchSheetStatus status;
  final String notes;

  int get totalAmount =>
      items.fold<int>(0, (total, item) => total + item.amount);
}

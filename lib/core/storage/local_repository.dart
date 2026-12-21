import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Offline local repository shared by Android and Windows builds.
///
/// Records are stored as JSON in the platform's application preferences.
/// The repository never sends data over the network.
class LocalRepository {
  LocalRepository(this._preferences);

  static const _counterpartiesKey = 'naftkesha.counterparties.v1';
  static const _vehiclesKey = 'naftkesha.vehicles.v1';
  static const _sheetsKey = 'naftkesha.dispatchSheets.v1';
  static const _transactionsKey = 'naftkesha.ledgerTransactions.v1';

  final SharedPreferences _preferences;

  static Future<LocalRepository> create() async =>
      LocalRepository(await SharedPreferences.getInstance());

  List<Map<String, dynamic>> _read(String key) {
    final raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('ساختار اطلاعات ذخیره‌شده معتبر نیست');
    }
    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: true);
  }

  Future<void> _write(String key, List<Map<String, dynamic>> records) async {
    final saved = await _preferences.setString(key, jsonEncode(records));
    if (!saved) throw StateError('ذخیره اطلاعات در حافظه دستگاه انجام نشد');
  }

  Future<List<Map<String, dynamic>>> listCounterparties() async =>
      _read(_counterpartiesKey);

  Future<void> saveCounterparty(Map<String, dynamic> record) =>
      _upsert(_counterpartiesKey, record);

  Future<List<Map<String, dynamic>>> listVehicles() async => _read(_vehiclesKey);

  Future<void> saveVehicle(Map<String, dynamic> record) =>
      _upsert(_vehiclesKey, record);

  Future<List<Map<String, dynamic>>> listDispatchSheets() async =>
      _read(_sheetsKey);

  Future<void> saveDispatchSheet(Map<String, dynamic> record) =>
      _upsert(_sheetsKey, record);

  Future<List<Map<String, dynamic>>> listLedgerTransactions() async =>
      _read(_transactionsKey);

  /// Append a validated driver-ledger movement. Driver account convention:
  /// payment to driver = debit; receipt from driver = credit.
  Future<void> appendDriverLedgerTransaction(
    Map<String, dynamic> record,
  ) async {
    final driverId = (record['driverId'] ?? '').toString().trim();
    final movement = record['movement'];
    final amount = record['amount'];
    final debit = record['debit'];
    final credit = record['credit'];
    final transactionDate = record['transactionDate'];
    final recordedAt = record['recordedAt'];

    if (driverId.isEmpty) {
      throw ArgumentError('شناسه راننده برای ثبت دفتر حساب الزامی است');
    }
    if (movement != 'paymentToDriver' &&
        movement != 'receiptFromDriver') {
      throw ArgumentError('نوع گردش حساب راننده معتبر نیست');
    }
    if (amount is! int || amount <= 0 ||
        debit is! int || credit is! int ||
        debit < 0 || credit < 0 ||
        debit + credit != amount ||
        (debit > 0 && credit > 0)) {
      throw ArgumentError('مبلغ و ستون بدهکار/بستانکار هم‌خوانی ندارند');
    }
    if (movement == 'paymentToDriver' && (debit != amount || credit != 0)) {
      throw ArgumentError('پرداخت به راننده باید بدهکار ثبت شود');
    }
    if (movement == 'receiptFromDriver' && (credit != amount || debit != 0)) {
      throw ArgumentError('دریافت از راننده باید بستانکار ثبت شود');
    }
    if (transactionDate is! String || recordedAt is! String) {
      throw ArgumentError('تاریخ تراکنش و زمان ثبت الزامی است');
    }
    DateTime.parse(transactionDate);
    DateTime.parse(recordedAt);
    if (record['isPosted'] != true) {
      throw ArgumentError('ثبت دفتر حساب فقط برای تراکنش قطعی مجاز است');
    }
    await appendLedgerTransaction(record);
  }

  /// Posted financial records are append-only. Corrections must be reversal
  /// records with their own IDs and a reference to the original transaction.
  Future<void> appendLedgerTransaction(Map<String, dynamic> record) async {
    final id = (record['id'] ?? '').toString().trim();
    final amount = record['amount'];
    if (id.isEmpty) throw ArgumentError('شناسه تراکنش الزامی است');
    if (amount is! int || amount <= 0) {
      throw ArgumentError('مبلغ تراکنش باید عدد صحیح مثبت باشد');
    }
    final records = _read(_transactionsKey);
    if (records.any((item) => item['id'] == id)) {
      throw ArgumentError('شناسه تراکنش تکراری است');
    }
    records.add(Map<String, dynamic>.from(record));
    await _write(_transactionsKey, records);
  }

  Future<void> _upsert(String key, Map<String, dynamic> record) async {
    final id = (record['id'] ?? '').toString().trim();
    if (id.isEmpty) throw ArgumentError('شناسه رکورد الزامی است');
    final records = _read(key);
    final index = records.indexWhere((item) => item['id'] == id);
    if (index < 0) {
      records.add(Map<String, dynamic>.from(record));
    } else {
      records[index] = Map<String, dynamic>.from(record);
    }
    await _write(key, records);
  }
}

import 'package:flutter/material.dart';
import '../../../core/storage/local_repository.dart';
import '../../../core/formatters/app_formatters.dart';
import '../../accounting/presentation/driver_accounting_page.dart';

class _DispatchRowForm {
  _DispatchRowForm()
      : amount = TextEditingController(),
        receipt = TextEditingController(),
        description = TextEditingController();

  String? counterpartyId;
  String? vehicleId;
  final TextEditingController amount;
  final TextEditingController receipt;
  final TextEditingController description;

  void dispose() {
    amount.dispose();
    receipt.dispose();
    description.dispose();
  }
}

class DispatchSheetsPage extends StatefulWidget {
  const DispatchSheetsPage({super.key});

  @override
  State<DispatchSheetsPage> createState() => _DispatchSheetsPageState();
}

class _DispatchSheetsPageState extends State<DispatchSheetsPage> {
  final _sheetNumber = TextEditingController();
  final List<_DispatchRowForm> _rows = [_DispatchRowForm()];
  DateTime _serviceDate = DateTime.now();
  late Future<List<Map<String, dynamic>>> _records;
  List<Map<String, dynamic>> _counterparties = [];
  List<Map<String, dynamic>> _vehicles = [];
  bool _catalogsLoading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _records = _loadRecords();
    _loadCatalogs();
  }

  Future<List<Map<String, dynamic>>> _loadRecords() async =>
      (await LocalRepository.create()).listDispatchSheets();

  Future<void> _loadCatalogs() async {
    final repository = await LocalRepository.create();
    final parties = await repository.listCounterparties();
    final vehicles = await repository.listVehicles();
    if (!mounted) return;
    setState(() {
      _counterparties = parties
          .where((item) => item['isActive'] != false)
          .toList();
      _vehicles = vehicles
          .where((item) => item['isActive'] != false)
          .toList();
      _catalogsLoading = false;
    });
  }

  void _addRow() => setState(() => _rows.add(_DispatchRowForm()));

  void _removeRow(int index) {
    if (_rows.length == 1) return;
    setState(() {
      _rows.removeAt(index).dispose();
    });
  }

  int? _parseAmount(String value) => AppFormatters.parseRial(value);

  Future<void> _save() async {
    if (_saving) return;
    final number = _sheetNumber.text.trim();
    if (number.isEmpty) {
      _message('شماره لیست خروج را وارد کنید');
      return;
    }
    if (_rows.isEmpty) {
      _message('حداقل یک ردیف لازم است');
      return;
    }

    final items = <Map<String, dynamic>>[];
    for (var index = 0; index < _rows.length; index++) {
      final row = _rows[index];
      final amount = _parseAmount(row.amount.text);
      if (row.counterpartyId == null ||
          amount == null ||
          amount <= 0) {
        _message('در ردیف ${index + 1} راننده و مبلغ معتبر را انتخاب کنید');
        return;
      }
      items.add({
        'id': '${DateTime.now().microsecondsSinceEpoch}_$index',
        'counterpartyId': row.counterpartyId,
        'vehicleId': row.vehicleId,
        'rowNumber': index + 1,
        'amount': amount,
        'receiptNumber': row.receipt.text.trim(),
        'description': row.description.text.trim(),
      });
    }

    setState(() => _saving = true);
    try {
      final repository = await LocalRepository.create();
      final existing = await repository.listDispatchSheets();
      if (existing.any((item) => item['sheetNumber'] == number)) {
        _message('شماره لیست خروج تکراری است');
        return;
      }
      final total = items.fold<int>(
        0,
        (sum, item) => sum + (item['amount'] as int),
      );
      await repository.saveDispatchSheet({
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
        'sheetNumber': number,
        'serviceDate': DateTime(
          _serviceDate.year,
          _serviceDate.month,
          _serviceDate.day,
        ).toIso8601String(),
        'status': 'draft',
        'items': items,
        'totalAmount': total,
      });
      _sheetNumber.clear();
      for (final row in _rows) {
        row.dispose();
      }
      _rows
        ..clear()
        ..add(_DispatchRowForm());
      if (!mounted) return;
      setState(() => _records = repository.listDispatchSheets());
      _message('لیست خروج با ${items.length} ردیف ذخیره شد');
    } catch (error) {
      _message('ذخیره انجام نشد: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  String _vehicleLabel(String? id) {
    if (id == null || id.isEmpty) return 'ثبت نشده';
    for (final item in _vehicles) {
      if (item['id'] == id) {
        final plate = item['plateNumber']?.toString() ?? '';
        final type = item['vehicleType']?.toString() ?? '';
        return type.isEmpty ? plate : '$plate · $type';
      }
    }
    return 'خودروی حذف‌شده ($id)';
  }

  String _partyName(String? id) {
    for (final item in _counterparties) {
      if (item['id'] == id) return item['displayName']?.toString() ?? '';
    }
    return 'راننده انتخاب نشده';
  }

  @override
  void dispose() {
    _sheetNumber.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('لیست خروج و امور مالی'),
      actions: [
        IconButton(
          tooltip: 'ثبت دریافت و پرداخت',
          icon: const Icon(Icons.account_balance_wallet_outlined),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const DriverAccountingPage(initialTab: 0),
            ),
          ),
        ),
        IconButton(
          tooltip: 'دفتر حساب رانندگان',
          icon: const Icon(Icons.menu_book_outlined),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const DriverAccountingPage(initialTab: 1),
            ),
          ),
        ),
      ],
    ),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _records,
      builder: (context, snapshot) {
        final records = snapshot.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _sheetNumber,
              decoration: const InputDecoration(labelText: 'شماره لیست خروج'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('تاریخ سرویس'),
              subtitle: Text(
                AppFormatters.date(_serviceDate),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_month),
                onPressed: () async {
                  final date = await AppFormatters.pickDate(
                    context,
                    initialDate: _serviceDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) setState(() => _serviceDate = date);
                },
              ),
            ),
            const SizedBox(height: 8),
            Text('ردیف‌های سرویس', style: Theme.of(context).textTheme.titleLarge),
            if (_catalogsLoading)
              const LinearProgressIndicator()
            else if (_counterparties.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('ابتدا از بخش رانندگان و طرف‌حساب‌ها، راننده ثبت کنید.'),
                ),
              ),
            for (var index = 0; index < _rows.length; index++)
              _buildRow(index),
            OutlinedButton.icon(
              onPressed: _catalogsLoading ? null : _addRow,
              icon: const Icon(Icons.add),
              label: const Text('افزودن ردیف سرویس'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _saving || _catalogsLoading ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(_saving ? 'در حال ذخیره...' : 'ذخیره پیش‌نویس لیست'),
            ),
            const Divider(height: 32),
            Text(
              'لیست‌های ذخیره‌شده: ${records.length}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final item in records)
              Card(
                child: ExpansionTile(
                  leading: const Icon(Icons.receipt_long),
                  title: Text('لیست ${item['sheetNumber']}'),
                  subtitle: Text(
                    'تاریخ: ${AppFormatters.date(DateTime.tryParse(item['serviceDate']?.toString() ?? ''))} · مبلغ کل: ${AppFormatters.rial((item['totalAmount'] as num?)?.toInt())} ریال · وضعیت: ${item['status']} · ردیف‌ها: ${(item['items'] as List?)?.length ?? 0}',
                  ),
                  children: [
                    for (final raw in (item['items'] as List? ?? const []))
                      ListTile(
                        dense: true,
                        title: Text(_partyName(
                          (raw as Map)['counterpartyId']?.toString(),
                        )),
                        subtitle: Text(
                          'خودرو: ${_vehicleLabel(raw['vehicleId']?.toString())} · رسید: ${raw['receiptNumber'] ?? '-'}',
                        ),
                        trailing: Text('${AppFormatters.rial((raw['amount'] as num?)?.toInt())} ریال'),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _buildRow(int index) {
    final row = _rows[index];
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 7),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'ردیف ${index + 1}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (_rows.length > 1)
                  IconButton(
                    tooltip: 'حذف ردیف',
                    onPressed: () => _removeRow(index),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            DropdownButtonFormField<String>(
              value: row.counterpartyId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'راننده / طرف‌حساب'),
              items: _counterparties.map((item) {
                final id = item['id'].toString();
                final name = item['displayName']?.toString() ?? id;
                final code = item['identificationCode']?.toString() ?? '';
                return DropdownMenuItem(
                  value: id,
                  child: Text(code.isEmpty ? name : '$name · کد شناسایی: $code'),
                );
              }).toList(),
              onChanged: (value) => setState(() {
                row.counterpartyId = value;
                if (row.vehicleId != null) {
                  final selected = _vehicles.where(
                    (vehicle) => vehicle['id'] == row.vehicleId,
                  );
                  if (selected.isNotEmpty &&
                      selected.first['counterpartyId'] != null &&
                      selected.first['counterpartyId'] != value) {
                    row.vehicleId = null;
                  }
                }
              }),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: row.vehicleId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'خودرو (اختیاری)'),
              items: _vehicles
                  .where((vehicle) =>
                      vehicle['counterpartyId'] == null ||
                      vehicle['counterpartyId'].toString().isEmpty ||
                      vehicle['counterpartyId'] == row.counterpartyId)
                  .map((vehicle) {
                final id = vehicle['id'].toString();
                final plate = vehicle['plateNumber']?.toString() ?? id;
                final type = vehicle['vehicleType']?.toString() ?? '';
                return DropdownMenuItem(
                  value: id,
                  child: Text('$plate · $type'),
                );
              }).toList(),
              onChanged: (value) => setState(() => row.vehicleId = value),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: row.amount,
              keyboardType: TextInputType.number,
              inputFormatters: [RialInputFormatter()],
              decoration: const InputDecoration(labelText: 'مبلغ ردیف (ریال)'),
            ),
            TextField(
              controller: row.receipt,
              decoration: const InputDecoration(labelText: 'شماره فیش / رسید'),
            ),
            TextField(
              controller: row.description,
              decoration: const InputDecoration(labelText: 'شرح سرویس'),
            ),
          ],
        ),
      ),
    );
  }
}

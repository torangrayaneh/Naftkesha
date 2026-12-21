import 'package:flutter/material.dart';
import '../../../core/storage/local_repository.dart';

class DispatchSheetsPage extends StatefulWidget {
  const DispatchSheetsPage({super.key});

  @override
  State<DispatchSheetsPage> createState() => _DispatchSheetsPageState();
}

class _DispatchSheetsPageState extends State<DispatchSheetsPage> {
  final _sheetNumber = TextEditingController();
  final _driver = TextEditingController();
  final _amount = TextEditingController();
  final _receipt = TextEditingController();
  final _description = TextEditingController();
  DateTime _serviceDate = DateTime.now();
  late Future<List<Map<String, dynamic>>> _records;

  @override
  void initState() {
    super.initState();
    _records = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async =>
      (await LocalRepository.create()).listDispatchSheets();

  Future<void> _save() async {
    final number = _sheetNumber.text.trim();
    final driver = _driver.text.trim();
    final amount = int.tryParse(_amount.text.replaceAll(',', '').trim());
    if (number.isEmpty || driver.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('شماره لیست، راننده و مبلغ معتبر الزامی است')),
      );
      return;
    }
    final repository = await LocalRepository.create();
    final rows = await repository.listDispatchSheets();
    if (rows.any((row) => row['sheetNumber'] == number)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('شماره لیست خروج تکراری است')),
      );
      return;
    }
    await repository.saveDispatchSheet({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'sheetNumber': number,
      'serviceDate': _serviceDate.toIso8601String(),
      'status': 'draft',
      'items': [{
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
        'counterpartyId': driver,
        'rowNumber': 1,
        'amount': amount,
        'receiptNumber': _receipt.text.trim(),
        'description': _description.text.trim(),
      }],
      'totalAmount': amount,
    });
    _sheetNumber.clear();
    _driver.clear();
    _amount.clear();
    _receipt.clear();
    _description.clear();
    if (!mounted) return;
    setState(() => _records = repository.listDispatchSheets());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('لیست خروج به‌صورت پیش‌نویس ذخیره شد')),
    );
  }

  @override
  void dispose() {
    _sheetNumber.dispose();
    _driver.dispose();
    _amount.dispose();
    _receipt.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ثبت لیست خروج سرویس')),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _records,
      builder: (context, snapshot) {
        final records = snapshot.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(controller: _sheetNumber, decoration: const InputDecoration(labelText: 'شماره لیست خروج')),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('تاریخ سرویس'),
              subtitle: Text('${_serviceDate.year}/${_serviceDate.month}/${_serviceDate.day}'),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_month),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _serviceDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) setState(() => _serviceDate = date);
                },
              ),
            ),
            TextField(controller: _driver, decoration: const InputDecoration(labelText: 'شناسه راننده / طرف‌حساب')),
            TextField(controller: _amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'مبلغ (واحد پول نیازمند تأیید)')),
            TextField(controller: _receipt, decoration: const InputDecoration(labelText: 'شماره فیش / رسید')),
            TextField(controller: _description, decoration: const InputDecoration(labelText: 'شرح سرویس')),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('ذخیره پیش‌نویس لیست')),
            const Divider(height: 28),
            Text('لیست‌های ذخیره‌شده: ${records.length}', style: Theme.of(context).textTheme.titleMedium),
            for (final item in records)
              Card(child: ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text('لیست ${item['sheetNumber']}'),
                subtitle: Text('مبلغ: ${item['totalAmount']} · وضعیت: ${item['status']}'),
              )),
          ],
        );
      },
    ),
  );
}

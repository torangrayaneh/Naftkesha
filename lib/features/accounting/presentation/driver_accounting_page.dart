import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/storage/local_repository.dart';
import '../domain/driver_ledger_entry_factory.dart';
import '../domain/ledger_calculator.dart';
import '../domain/ledger_entry.dart';

class DriverAccountingPage extends StatefulWidget {
  const DriverAccountingPage({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<DriverAccountingPage> createState() => _DriverAccountingPageState();
}

class _DriverAccountingPageState extends State<DriverAccountingPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _amount = TextEditingController();
  final _description = TextEditingController();
  final _number = NumberFormat.decimalPattern('en_US');
  final _factory = const DriverLedgerEntryFactory();
  final _calculator = const LedgerCalculator();

  LocalRepository? _repository;
  List<Map<String, dynamic>> _parties = [];
  List<Map<String, dynamic>> _transactions = [];
  String? _selectedParty;
  DriverLedgerMovement _movement = DriverLedgerMovement.paymentToDriver;
  DateTime _transactionDate = DateTime.now();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
    _load();
  }

  Future<void> _load() async {
    try {
      final repository = await LocalRepository.create();
      final parties = await repository.listCounterparties();
      final transactions = await repository.listLedgerTransactions();
      if (!mounted) return;
      setState(() {
        _repository = repository;
        _parties = parties.where((p) => p['isActive'] != false).toList();
        _transactions = transactions;
        if (_selectedParty == null && _parties.isNotEmpty) {
          _selectedParty = _parties.first['id'].toString();
        }
        _loading = false;
      });
    } catch (error) {
      if (mounted) _message('خواندن اطلاعات ناموفق بود: $error');
    }
  }

  int? _parseAmount(String value) =>
      int.tryParse(value.replaceAll(',', '').replaceAll('٬', '').trim());

  Future<void> _save() async {
    if (_saving) return;
    final amount = _parseAmount(_amount.text);
    if (_selectedParty == null || amount == null || amount <= 0) {
      _message('راننده و مبلغ صحیح و مثبت را وارد کنید');
      return;
    }
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final id = now.microsecondsSinceEpoch.toString();
      final entry = _factory.create(
        id: id,
        transactionDate: _transactionDate,
        recordedAt: now,
        description: _description.text.trim(),
        movement: _movement,
        amount: amount,
        isPosted: true,
      );
      await _repository!.appendDriverLedgerTransaction({
        'id': entry.id,
        'driverId': _selectedParty,
        'transactionDate': entry.transactionDate.toIso8601String(),
        'recordedAt': entry.recordedAt.toIso8601String(),
        'description': entry.description,
        'debit': entry.debit,
        'credit': entry.credit,
        'amount': amount,
        'movement': _movement.name,
        'isPosted': true,
      });
      _amount.clear();
      _description.clear();
      await _load();
      _message(_movement == DriverLedgerMovement.paymentToDriver
          ? 'پرداخت به راننده در ستون بدهکار ثبت شد'
          : 'دریافت از راننده در ستون بستانکار ثبت شد');
    } catch (error) {
      _message('ثبت تراکنش انجام نشد: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<LedgerEntry> _entriesForSelectedDriver() {
    return _transactions
        .where((item) => item['driverId'] == _selectedParty)
        .map((item) => LedgerEntry(
              id: item['id'].toString(),
              transactionDate: DateTime.parse(item['transactionDate'].toString()),
              recordedAt: DateTime.parse(item['recordedAt'].toString()),
              description: item['description']?.toString() ?? '',
              debit: item['debit'] as int? ?? 0,
              credit: item['credit'] as int? ?? 0,
              isPosted: item['isPosted'] == true,
            ))
        .toList();
  }

  String _money(int value) => _number.format(value).replaceAll(',', '٬');

  String _partyName(String? id) {
    for (final party in _parties) {
      if (party['id'] == id) return party['displayName']?.toString() ?? '';
    }
    return 'طرف‌حساب';
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  void dispose() {
    _tabs.dispose();
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entriesForSelectedDriver();
    final today = DateTime.now();
    final report = _calculator.calculate(
      entries: entries,
      from: DateTime(2000),
      through: DateTime(today.year, today.month, today.day),
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('حساب رانندگان'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'ثبت دریافت و پرداخت'),
            Tab(text: 'دفتر حساب'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _parties.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('برای شروع، ابتدا راننده را در بخش رانندگان و طرف‌حساب‌ها ثبت کنید.'),
                  ),
                )
              : TabBarView(
                  controller: _tabs,
                  children: [
                    _buildEntryForm(),
                    _buildLedger(entries, report),
                  ],
                ),
    );
  }

  Widget _buildEntryForm() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            value: _selectedParty,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'راننده / طرف‌حساب'),
            items: _parties.map((party) {
              final id = party['id'].toString();
              return DropdownMenuItem(
                value: id,
                child: Text(party['displayName']?.toString() ?? id),
              );
            }).toList(),
            onChanged: (value) => setState(() => _selectedParty = value),
          ),
          const SizedBox(height: 12),
          SegmentedButton<DriverLedgerMovement>(
            segments: const [
              ButtonSegment(
                value: DriverLedgerMovement.paymentToDriver,
                label: Text('پرداخت به راننده'),
                icon: Icon(Icons.call_made),
              ),
              ButtonSegment(
                value: DriverLedgerMovement.receiptFromDriver,
                label: Text('دریافت از راننده'),
                icon: Icon(Icons.call_received),
              ),
            ],
            selected: {_movement},
            onSelectionChanged: (value) => setState(() => _movement = value.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'مبلغ (واحد پول مصوب پروژه)'),
          ),
          TextField(
            controller: _description,
            decoration: const InputDecoration(labelText: 'شرح / بابت'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('تاریخ تراکنش'),
            subtitle: Text(DateFormat('yyyy/MM/dd').format(_transactionDate)),
            trailing: IconButton(
              icon: const Icon(Icons.calendar_month),
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _transactionDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date != null) setState(() => _transactionDate = date);
              },
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save),
            label: Text(_saving ? 'در حال ثبت...' : 'ثبت قطعی تراکنش'),
          ),
          const SizedBox(height: 12),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'قاعده دفتر راننده: پرداخت به راننده بدهکار و دریافت از راننده بستانکار ثبت می‌شود. تراکنش ثبت‌شده حذف فیزیکی نمی‌شود.',
                style: TextStyle(height: 1.6),
              ),
            ),
          ),
        ],
      );

  Widget _buildLedger(List<LedgerEntry> entries, LedgerReport report) {
    final rows = report.lines;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<String>(
          value: _selectedParty,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'حساب راننده'),
          items: _parties.map((party) {
            final id = party['id'].toString();
            return DropdownMenuItem(
              value: id,
              child: Text(party['displayName']?.toString() ?? id),
            );
          }).toList(),
          onChanged: (value) => setState(() => _selectedParty = value),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('دفتر حساب · ${_partyName(_selectedParty)}',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                _summary('جمع بدهکار', report.debitTotal),
                _summary('جمع بستانکار', report.creditTotal),
                _summary(
                  report.closingBalance > 0
                      ? 'مانده بدهکار'
                      : report.closingBalance < 0
                          ? 'مانده بستانکار'
                          : 'وضعیت حساب',
                  report.closingBalance.abs(),
                  trailing: report.closingBalance == 0 ? 'تسویه' : null,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (rows.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('برای این راننده هنوز گردش ثبت نشده است.', textAlign: TextAlign.center),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('تاریخ')),
                DataColumn(label: Text('شرح')),
                DataColumn(label: Text('بدهکار')),
                DataColumn(label: Text('بستانکار')),
                DataColumn(label: Text('مانده')),
              ],
              rows: rows.map((line) {
                final entry = line.entry;
                return DataRow(cells: [
                  DataCell(Text(DateFormat('yyyy/MM/dd').format(entry.transactionDate))),
                  DataCell(SizedBox(
                    width: 140,
                    child: Text(entry.description.isEmpty ? 'بدون شرح' : entry.description),
                  )),
                  DataCell(Text(entry.debit == 0 ? '—' : _money(entry.debit))),
                  DataCell(Text(entry.credit == 0 ? '—' : _money(entry.credit))),
                  DataCell(Text(_money(line.balanceAfter.abs()) +
                      (line.balanceAfter > 0 ? ' بدهکار' : line.balanceAfter < 0 ? ' بستانکار' : ''))),
                ]);
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _summary(String label, int value, {String? trailing}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            Text(trailing ?? _money(value),
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      );
}

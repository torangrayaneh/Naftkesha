import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/storage/local_repository.dart';
import '../../../core/formatters/app_formatters.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  DateTimeRange _range = _currentJalaliMonth();

  static DateTimeRange _currentJalaliMonth() {
    final now = Jalali.now();
    return DateTimeRange(
      start: Jalali(now.year, now.month, 1).toDateTime(),
      end: DateTime.now(),
    );
  }
  bool _loading = true;
  bool _exporting = false;
  String? _error;
  List<Map<String, dynamic>> _sheets = [];
  List<Map<String, dynamic>> _parties = [];
  List<Map<String, dynamic>> _vehicles = [];
  String? _selectedPartyId;
  String? _selectedVehicleId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final repository = await LocalRepository.create();
      final values = await Future.wait([
        repository.listDispatchSheets(),
        repository.listCounterparties(),
        repository.listVehicles(),
      ]);
      if (!mounted) return;
      setState(() {
        _sheets = values[0];
        _parties = values[1];
        _vehicles = values[2];
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() { _loading = false; _error = error.toString(); });
    }
  }

  List<Map<String, dynamic>> get _filtered => _sheets.where((sheet) {
    final raw = sheet['serviceDate']?.toString();
    if (raw == null) return false;
    final date = DateTime.tryParse(raw);
    if (date == null) return false;
    final day = DateTime(date.year, date.month, date.day);
    final inRange = !day.isBefore(DateTime(_range.start.year, _range.start.month, _range.start.day)) &&
        !day.isAfter(DateTime(_range.end.year, _range.end.month, _range.end.day));
    return inRange && _filteredItems(sheet).isNotEmpty;
  }).toList()
    ..sort((a, b) => (b['serviceDate'] ?? '').toString().compareTo((a['serviceDate'] ?? '').toString()));

  List<Map<String, dynamic>> _filteredItems(Map<String, dynamic> sheet) {
    final items = (sheet['items'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item));
    return items.where((item) {
      final partyMatches = _selectedPartyId == null ||
          item['counterpartyId']?.toString() == _selectedPartyId;
      final vehicleMatches = _selectedVehicleId == null ||
          item['vehicleId']?.toString() == _selectedVehicleId;
      return partyMatches && vehicleMatches;
    }).toList();
  }

  int get _totalAmount => _filtered.fold<int>(
    0,
    (sum, dispatch) => sum + _filteredItems(dispatch).fold<int>(
      0, (itemSum, item) => itemSum + ((item['amount'] as num?)?.toInt() ?? 0),
    ),
  );

  int get _rowCount => _filtered.fold<int>(
    0, (sum, dispatch) => sum + _filteredItems(dispatch).length,
  );

  int _sheetAmount(Map<String, dynamic> dispatch) =>
      _filteredItems(dispatch).fold<int>(
        0, (sum, item) => sum + ((item['amount'] as num?)?.toInt() ?? 0),
      );

  String _date(dynamic value) {
    final parsed = DateTime.tryParse(value?.toString() ?? '');
    return AppFormatters.date(parsed);
  }

  String _money(num? value) => '${AppFormatters.rial((value ?? 0).toInt())} ریال';

  String _party(String? id) {
    final match = _parties.where((p) => p['id']?.toString() == id);
    return match.isEmpty ? 'طرف‌حساب نامشخص' : (match.first['displayName'] ?? 'بدون نام').toString();
  }

  String _vehicle(String? id) {
    if (id == null || id.isEmpty) return 'ثبت نشده';
    final match = _vehicles.where((v) => v['id']?.toString() == id);
    if (match.isEmpty) return 'خودروی نامشخص';
    return (match.first['plateNumber'] ?? 'بدون پلاک').toString();
  }

  Future<void> _chooseRange() async {
    final picked = await showPersianDateRangePicker(
      context: context,
      firstDate: Jalali(1300, 1, 1),
      lastDate: Jalali(1500, 12, 29),
      initialDate: Jalali.fromDateTime(_range.start),
      initialDateRange: JalaliRange(
        start: Jalali.fromDateTime(_range.start),
        end: Jalali.fromDateTime(_range.end),
      ),
    );
    final selectedStart = picked?.start;
    final selectedEnd = picked?.end;
    if (selectedStart != null && selectedEnd != null) {
      setState(() => _range = DateTimeRange(
        start: selectedStart.toDateTime(),
        end: selectedEnd.toDateTime(),
      ));
    }
  }

  Future<void> _exportExcel() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final excel = Excel.createExcel();
      final sheet = excel['گزارش خروج سرویس'];
      sheet.appendRow([
        TextCellValue('شماره لیست'),
        TextCellValue('تاریخ سرویس'),
        TextCellValue('راننده / طرف‌حساب'),
        TextCellValue('پلاک خودرو'),
        TextCellValue('شرح سرویس'),
        TextCellValue('شماره رسید'),
        TextCellValue('مبلغ (ریال)'),
      ]);
      for (final dispatch in _filtered) {
        for (final item in _filteredItems(dispatch)) {
          sheet.appendRow([
            TextCellValue((dispatch['sheetNumber'] ?? '').toString()),
            TextCellValue(_date(dispatch['serviceDate'])),
            TextCellValue(_party(item['counterpartyId']?.toString())),
            TextCellValue(_vehicle(item['vehicleId']?.toString())),
            TextCellValue((item['description'] ?? '').toString()),
            TextCellValue((item['receiptNumber'] ?? '').toString()),
            IntCellValue((item['amount'] as num?)?.toInt() ?? 0),
          ]);
        }
      }
      sheet.appendRow([TextCellValue('جمع کل'), TextCellValue(_money(_totalAmount))]);
      final bytes = excel.encode();
      if (bytes == null) throw StateError('ساخت فایل Excel ناموفق بود');
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/naftkesha_dispatch_report_${DateTime.now().millisecondsSinceEpoch}.xlsx');
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles([XFile(file.path)], text: 'گزارش خروج سرویس نفتکش‌ها');
    } catch (error) {
      if (mounted) _message('تهیه خروجی ناموفق بود: $error');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('گزارش‌ها و خروجی'),
        centerTitle: true,
        actions: [IconButton(onPressed: _load, tooltip: 'بروزرسانی', icon: const Icon(Icons.refresh))],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.error_outline, size: 42),
                    const SizedBox(height: 12),
                    Text('خواندن گزارش‌ها انجام نشد\\n$_error', textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: _load, child: const Text('تلاش دوباره')),
                  ]),
                ))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(children: [
                            const Icon(Icons.analytics_outlined, size: 38),
                            const SizedBox(height: 8),
                            Text('گزارش عملکرد سرویس‌ها', textAlign: TextAlign.center,
                                style: theme.textTheme.titleLarge),
                            const SizedBox(height: 6),
                            const Text('اطلاعات از لیست‌های خروج ذخیره‌شده روی همین دستگاه خوانده می‌شود.',
                                textAlign: TextAlign.center),
                            const SizedBox(height: 14),
                            OutlinedButton.icon(
                              onPressed: _chooseRange,
                              icon: const Icon(Icons.date_range),
                              label: Text('${_date(_range.start.toIso8601String())} تا ${_date(_range.end.toIso8601String())}'),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: _selectedPartyId,
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: 'فیلتر راننده / طرف‌حساب'),
                              items: [
                                const DropdownMenuItem<String>(value: null, child: Text('همه رانندگان')),
                                ..._parties.map((party) => DropdownMenuItem<String>(
                                  value: party['id'].toString(),
                                  child: Text((party['displayName'] ?? 'بدون نام').toString()),
                                )),
                              ],
                              onChanged: (value) => setState(() => _selectedPartyId = value),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: _selectedVehicleId,
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: 'فیلتر پلاک خودرو'),
                              items: [
                                const DropdownMenuItem<String>(value: null, child: Text('همه خودروها')),
                                ..._vehicles.map((vehicle) => DropdownMenuItem<String>(
                                  value: vehicle['id'].toString(),
                                  child: Text((vehicle['plateNumber'] ?? 'بدون پلاک').toString()),
                                )),
                              ],
                              onChanged: (value) => setState(() => _selectedVehicleId = value),
                            ),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(builder: (context, constraints) {
                        final wide = constraints.maxWidth > 600;
                        final cards = [
                          _MetricCard(label: 'تعداد لیست خروج', value: _filtered.length.toString(), icon: Icons.receipt_long),
                          _MetricCard(label: 'تعداد سرویس‌ها', value: _rowCount.toString(), icon: Icons.local_shipping_outlined),
                          _MetricCard(label: 'مجموع مبالغ', value: '${_money(_totalAmount)}', icon: Icons.account_balance_wallet_outlined),
                        ];
                        return GridView.count(
                          crossAxisCount: wide ? 3 : 1,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          childAspectRatio: wide ? 1.8 : 3.2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          children: cards,
                        );
                      }),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _filtered.isEmpty || _exporting ? null : _exportExcel,
                        icon: _exporting
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.file_download_outlined),
                        label: Text(_exporting ? 'در حال آماده‌سازی فایل...' : 'دریافت خروجی Excel'),
                      ),
                      const SizedBox(height: 12),
                      Text('جزئیات لیست‌های خروج', textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      if (_filtered.isEmpty)
                        const Card(child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text('در بازه انتخاب‌شده لیست خروجی ثبت نشده است.',
                              textAlign: TextAlign.center),
                        ))
                      else
                        for (final dispatch in _filtered)
                          Card(
                            child: ExpansionTile(
                              title: Text('لیست ${dispatch['sheetNumber'] ?? '—'}',
                                  textAlign: TextAlign.center),
                              subtitle: Text(
                                '${_date(dispatch['serviceDate'])}  •  ${_filteredItems(dispatch).length} سرویس  •  ${_money(_sheetAmount(dispatch))}',
                                textAlign: TextAlign.center,
                              ),
                              children: [
                                for (final item in _filteredItems(dispatch))
                                  Builder(builder: (context) {
                                    return ListTile(
                                      title: Text(_party(item['counterpartyId']?.toString()), textAlign: TextAlign.center),
                                      subtitle: Text(
                                        'پلاک: ${_vehicle(item['vehicleId']?.toString())}  •  رسید: ${item['receiptNumber'] ?? '—'}\\n${item['description'] ?? ''}',
                                        textAlign: TextAlign.center,
                                      ),
                                      trailing: Text(_money((item['amount'] as num?)?.toInt())),
                                    );
                                  }),
                              ],
                            ),
                          ),
                    ],
                  ),
                ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Flexible(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(label, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(value, textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        ])),
      ]),
    ),
  );
}

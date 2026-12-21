import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LedgerPreviewPage extends StatelessWidget {
  const LedgerPreviewPage({super.key});

  static const rows = <({String date, String description, int debit, int credit})>[
    (date: '۱۴۰۵/۰۱/۰۲', description: 'نمونه هزینه سرویس', debit: 2500000, credit: 0),
    (date: '۱۴۰۵/۰۱/۰۴', description: 'نمونه دریافت وجه', debit: 0, credit: 1800000),
    (date: '۱۴۰۵/۰۱/۰۶', description: 'نمونه هزینه تعمیرات', debit: 450000, credit: 0),
  ];

  String money(int value) => NumberFormat.decimalPattern('en_US')
      .format(value).replaceAll(',', '٬');

  @override
  Widget build(BuildContext context) {
    final debit = rows.fold<int>(0, (s, r) => s + r.debit);
    final credit = rows.fold<int>(0, (s, r) => s + r.credit);
    var balance = 0;

    return Scaffold(
      appBar: AppBar(title: const Text('پیش‌نمایش دفتر کل')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Text('دفتر کل', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  const Text('نفتکش‌های تدارکاتی اصفهان'),
                  const Divider(height: 28),
                  const Row(
                    children: [
                      Expanded(child: _Info(label: 'نام حساب', value: 'نمونه حساب راننده')),
                      Expanded(child: _Info(label: 'شماره صفحه', value: '۱')),
                    ],
                  ),
                  const Row(
                    children: [
                      Expanded(child: _Info(label: 'از تاریخ', value: '۱۴۰۵/۰۱/۰۱')),
                      Expanded(child: _Info(label: 'تا تاریخ', value: '۱۴۰۵/۰۱/۳۱')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        Theme.of(context).colorScheme.surfaceContainerHighest),
                      border: TableBorder.all(color: Theme.of(context).dividerColor, width: .6),
                      columns: const [
                        DataColumn(label: Text('تاریخ')),
                        DataColumn(label: Text('شرح')),
                        DataColumn(label: Text('بدهکار')),
                        DataColumn(label: Text('بستانکار')),
                        DataColumn(label: Text('مانده')),
                      ],
                      rows: [
                        const DataRow(cells: [
                          DataCell(Text('—')),
                          DataCell(Text('مانده ابتدای دوره')),
                          DataCell(Text('—')),
                          DataCell(Text('—')),
                          DataCell(Text('۰')),
                        ]),
                        ...rows.map((r) {
                          balance += r.debit - r.credit;
                          return DataRow(cells: [
                            DataCell(Text(r.date)),
                            DataCell(SizedBox(width: 160, child: Text(r.description))),
                            DataCell(Text(r.debit == 0 ? '—' : money(r.debit))),
                            DataCell(Text(r.credit == 0 ? '—' : money(r.credit))),
                            DataCell(Text(money(balance))),
                          ]);
                        }),
                      ],
                    ),
                  ),
                  const Divider(height: 28),
                  _Total(label: 'جمع بدهکار', value: money(debit)),
                  _Total(label: 'جمع بستانکار', value: money(credit)),
                  _Total(label: 'مانده نهایی', value: money(debit - credit), bold: true),
                  const SizedBox(height: 12),
                  const Text('واحد مبالغ: تومان · اطلاعات این صفحه صرفاً نمونه نمایشی است',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Colors.deepOrange)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('این پیش‌نمایش برای تأیید چیدمان است؛ اتصال به گردش‌های واقعی، فیلتر تاریخ، صفحه‌بندی چندصفحه‌ای و تولید PDF در مراحل بعدی انجام می‌شود.',
            style: TextStyle(height: 1.6)),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(6),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: Theme.of(context).textTheme.labelSmall),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
    ]),
  );
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, this.bold = false});
  final String label;
  final String value;
  final bool bold;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Expanded(child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal))),
      Text(value, style: TextStyle(fontWeight: FontWeight.bold,
        color: bold ? Theme.of(context).colorScheme.primary : null)),
    ]),
  );
}

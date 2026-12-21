import 'package:flutter/material.dart';
import '../../../core/storage/local_repository.dart';

class CounterpartiesPage extends StatefulWidget {
  const CounterpartiesPage({super.key});

  @override
  State<CounterpartiesPage> createState() => _CounterpartiesPageState();
}

class _CounterpartiesPageState extends State<CounterpartiesPage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _description = TextEditingController();
  late Future<List<Map<String, dynamic>>> _records;
  late final LocalRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository = LocalRepository.create().then((value) => value) as LocalRepository;
    _records = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final repository = await LocalRepository.create();
    return repository.listCounterparties();
  }

  Future<void> _add() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نام راننده یا طرف‌حساب را وارد کنید')),
      );
      return;
    }
    final repository = await LocalRepository.create();
    await repository.saveCounterparty({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'displayName': name,
      'phone': _phone.text.trim(),
      'description': _description.text.trim(),
      'isActive': true,
    });
    _name.clear();
    _phone.clear();
    _description.clear();
    setState(() => _records = repository.listCounterparties());
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('رانندگان و طرف‌حساب‌ها')),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _records,
      builder: (context, snapshot) {
        final records = snapshot.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'نام و نام خانوادگی / عنوان طرف‌حساب')),
            TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'شماره تماس (اختیاری)')),
            TextField(controller: _description, decoration: const InputDecoration(labelText: 'توضیحات')),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: _add, icon: const Icon(Icons.save), label: const Text('ثبت طرف‌حساب')),
            const Divider(height: 28),
            Text('فهرست ثبت‌شده‌ها: ${records.length}', style: Theme.of(context).textTheme.titleMedium),
            for (final item in records)
              Card(child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(item['displayName']?.toString() ?? ''),
                subtitle: Text(item['phone']?.toString() ?? ''),
              )),
          ],
        );
      },
    ),
  );
}

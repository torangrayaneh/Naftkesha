import 'package:flutter/material.dart';
import '../../../core/storage/local_repository.dart';

class VehiclesPage extends StatefulWidget {
  const VehiclesPage({super.key});

  @override
  State<VehiclesPage> createState() => _VehiclesPageState();
}

class _VehiclesPageState extends State<VehiclesPage> {
  final _plate = TextEditingController();
  final _type = TextEditingController();
  final _driver = TextEditingController();
  final _description = TextEditingController();
  late Future<List<Map<String, dynamic>>> _records;

  @override
  void initState() {
    super.initState();
    _records = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async =>
      (await LocalRepository.create()).listVehicles();

  Future<void> _add() async {
    if (_plate.text.trim().isEmpty || _type.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('شماره پلاک و نوع خودرو الزامی است')),
      );
      return;
    }
    final repository = await LocalRepository.create();
    await repository.saveVehicle({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'plateNumber': _plate.text.trim(),
      'vehicleType': _type.text.trim(),
      'counterpartyId': _driver.text.trim(),
      'description': _description.text.trim(),
      'isActive': true,
    });
    _plate.clear();
    _type.clear();
    _driver.clear();
    _description.clear();
    setState(() => _records = repository.listVehicles());
  }

  @override
  void dispose() {
    _plate.dispose();
    _type.dispose();
    _driver.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ناوگان و خودروها')),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _records,
      builder: (context, snapshot) {
        final records = snapshot.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(controller: _plate, decoration: const InputDecoration(labelText: 'شماره پلاک')),
            TextField(controller: _type, decoration: const InputDecoration(labelText: 'نوع خودرو؛ کامیون، نفتکش و ...')),
            TextField(controller: _driver, decoration: const InputDecoration(labelText: 'شناسه راننده (اختیاری)')),
            TextField(controller: _description, decoration: const InputDecoration(labelText: 'توضیحات')),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: _add, icon: const Icon(Icons.save), label: const Text('ثبت خودرو')),
            const Divider(height: 28),
            Text('خودروهای ثبت‌شده: ${records.length}', style: Theme.of(context).textTheme.titleMedium),
            for (final item in records)
              Card(child: ListTile(
                leading: const Icon(Icons.local_shipping_outlined),
                title: Text(item['plateNumber']?.toString() ?? ''),
                subtitle: Text(item['vehicleType']?.toString() ?? ''),
              )),
          ],
        );
      },
    ),
  );
}

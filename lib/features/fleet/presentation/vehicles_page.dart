import 'package:flutter/material.dart';
import '../../../core/storage/local_repository.dart';
import '../../../core/widgets/iranian_plate_field.dart';

class VehiclesPage extends StatefulWidget {
  const VehiclesPage({super.key});

  @override
  State<VehiclesPage> createState() => _VehiclesPageState();
}

class _VehiclesPageState extends State<VehiclesPage> {
  final _plate = TextEditingController();
  final _type = TextEditingController();
  final _description = TextEditingController();
  String? _driverId;
  late Future<List<Map<String, dynamic>>> _records;
  List<Map<String, dynamic>> _counterparties = [];
  bool _loadingParties = true;

  @override
  void initState() {
    super.initState();
    _records = _load();
    _loadParties();
  }

  Future<List<Map<String, dynamic>>> _load() async =>
      (await LocalRepository.create()).listVehicles();

  Future<void> _loadParties() async {
    final repository = await LocalRepository.create();
    final items = await repository.listCounterparties();
    if (!mounted) return;
    setState(() {
      _counterparties = items.where((item) => item['isActive'] != false).toList();
      _loadingParties = false;
    });
  }

  Future<void> _add() async {
    final plate = _plate.text.trim();
    final validPlate = RegExp(
      r'^[0-9۰-۹]{2}\\s.+\\s[0-9۰-۹]{3}\\sایران\\s[0-9۰-۹]{2}
    final repository = await LocalRepository.create();
    await repository.saveVehicle({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'plateNumber': _plate.text.trim(),
      'vehicleType': _type.text.trim(),
      'counterpartyId': _driverId,
      'description': _description.text.trim(),
      'isActive': true,
    });
    _plate.clear();
    _type.clear();
    _description.clear();
    setState(() {
      _driverId = null;
      _records = repository.listVehicles();
    });
  }

  String _driverName(String? id) {
    for (final item in _counterparties) {
      if (item['id'] == id) return item['displayName']?.toString() ?? '';
    }
    return 'راننده تعیین نشده';
  }

  @override
  void dispose() {
    _plate.dispose();
    _type.dispose();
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
            IranianPlateField(onChanged: (value) => _plate.text = value),
            const SizedBox(height: 12),
            TextField(controller: _type, decoration: const InputDecoration(labelText: 'نوع خودرو؛ کامیون، نفتکش و ...')),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _driverId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'راننده از فهرست طرف‌حساب‌ها'),
              items: _counterparties.map((item) {
                final id = item['id'].toString();
                final code = item['identificationCode']?.toString() ?? '';
                final label = item['displayName']?.toString() ?? id;
                return DropdownMenuItem(
                  value: id,
                  child: Text(code.isEmpty ? label : '$label · کد $code'),
                );
              }).toList(),
              onChanged: _loadingParties ? null : (value) => setState(() => _driverId = value),
            ),
            if (_loadingParties) const LinearProgressIndicator(),
            TextField(controller: _description, decoration: const InputDecoration(labelText: 'توضیحات')),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: _add, icon: const Icon(Icons.save), label: const Text('ثبت خودرو')),
            const Divider(height: 28),
            Text('خودروهای ثبت‌شده: ${records.length}', style: Theme.of(context).textTheme.titleMedium),
            for (final item in records)
              Card(child: ListTile(
                leading: const Icon(Icons.local_shipping_outlined),
                title: Text(item['plateNumber']?.toString() ?? ''),
                subtitle: Text('${item['vehicleType'] ?? ''} · راننده: ${_driverName(item['counterpartyId']?.toString())}'),
              )),
          ],
        );
      },
    ),
  );
}
,
    ).hasMatch(plate);
    if (!validPlate || _type.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('پلاک را کامل و مطابق قالب استاندارد وارد کنید و نوع خودرو را بنویسید')),
      );
      return;
    }
    final repository = await LocalRepository.create();
    await repository.saveVehicle({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'plateNumber': _plate.text.trim(),
      'vehicleType': _type.text.trim(),
      'counterpartyId': _driverId,
      'description': _description.text.trim(),
      'isActive': true,
    });
    _plate.clear();
    _type.clear();
    _description.clear();
    setState(() {
      _driverId = null;
      _records = repository.listVehicles();
    });
  }

  String _driverName(String? id) {
    for (final item in _counterparties) {
      if (item['id'] == id) return item['displayName']?.toString() ?? '';
    }
    return 'راننده تعیین نشده';
  }

  @override
  void dispose() {
    _plate.dispose();
    _type.dispose();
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
            IranianPlateField(onChanged: (value) => _plate.text = value),
            const SizedBox(height: 12),
            TextField(controller: _type, decoration: const InputDecoration(labelText: 'نوع خودرو؛ کامیون، نفتکش و ...')),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _driverId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'راننده از فهرست طرف‌حساب‌ها'),
              items: _counterparties.map((item) {
                final id = item['id'].toString();
                final code = item['identificationCode']?.toString() ?? '';
                final label = item['displayName']?.toString() ?? id;
                return DropdownMenuItem(
                  value: id,
                  child: Text(code.isEmpty ? label : '$label · کد $code'),
                );
              }).toList(),
              onChanged: _loadingParties ? null : (value) => setState(() => _driverId = value),
            ),
            if (_loadingParties) const LinearProgressIndicator(),
            TextField(controller: _description, decoration: const InputDecoration(labelText: 'توضیحات')),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: _add, icon: const Icon(Icons.save), label: const Text('ثبت خودرو')),
            const Divider(height: 28),
            Text('خودروهای ثبت‌شده: ${records.length}', style: Theme.of(context).textTheme.titleMedium),
            for (final item in records)
              Card(child: ListTile(
                leading: const Icon(Icons.local_shipping_outlined),
                title: Text(item['plateNumber']?.toString() ?? ''),
                subtitle: Text('${item['vehicleType'] ?? ''} · راننده: ${_driverName(item['counterpartyId']?.toString())}'),
              )),
          ],
        );
      },
    ),
  );
}

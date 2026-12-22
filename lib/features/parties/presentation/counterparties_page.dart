import 'package:flutter/material.dart';
import '../../../core/storage/local_repository.dart';
import '../../../core/widgets/iranian_plate_field.dart';

class _VehicleDraft {
  _VehicleDraft({this.id, this.plate = '', String type = '', String note = ''})
      : type = TextEditingController(text: type),
        note = TextEditingController(text: note);
  final String? id;
  String plate;
  final TextEditingController type;
  final TextEditingController note;
  void dispose() { type.dispose(); note.dispose(); }
}

class CounterpartiesPage extends StatefulWidget {
  const CounterpartiesPage({super.key});
  @override
  State<CounterpartiesPage> createState() => _CounterpartiesPageState();
}

class _CounterpartiesPageState extends State<CounterpartiesPage> {
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _phone = TextEditingController();
  final _description = TextEditingController();
  late Future<List<Map<String, dynamic>>> _records;
  List<Map<String, dynamic>> _vehicles = [];
  final List<_VehicleDraft> _drafts = [];
  String? _editingId;
  bool _saving = false;

  @override
  void initState() { super.initState(); _records = _load(); }

  Future<List<Map<String, dynamic>>> _load() async {
    final repo = await LocalRepository.create();
    final values = await Future.wait([repo.listCounterparties(), repo.listVehicles()]);
    _vehicles = values[1];
    return values[0];
  }

  void _msg(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  void _clearDrafts() { for (final v in _drafts) { v.dispose(); } _drafts.clear(); }

  void _edit(Map<String, dynamic> party) {
    _clearDrafts();
    final id = party['id'].toString();
    for (final v in _vehicles.where((v) => v['counterpartyId']?.toString() == id && v['isActive'] != false)) {
      _drafts.add(_VehicleDraft(id: v['id']?.toString(), plate: (v['plateNumber'] ?? '').toString(), type: (v['vehicleType'] ?? '').toString(), note: (v['description'] ?? '').toString()));
    }
    setState(() {
      _editingId = id;
      _name.text = (party['displayName'] ?? '').toString();
      _code.text = (party['identificationCode'] ?? '').toString();
      _phone.text = (party['phone'] ?? '').toString();
      _description.text = (party['description'] ?? '').toString();
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _name.text.trim();
    final code = _code.text.trim();
    if (name.isEmpty) { _msg('نام طرف‌حساب را وارد کنید.'); return; }
    if (code.isNotEmpty && !RegExp(r'^[0-9۰-۹]{5,20}$').hasMatch(code)) { _msg('کد شناسایی باید ۵ تا ۲۰ رقم باشد.'); return; }
    for (final v in _drafts) {
      if (!RegExp(r'^[0-9۰-۹]{2}\s[^\s]+\s[0-9۰-۹]{3}\sایران\s[0-9۰-۹]{2}$').hasMatch(v.plate.trim()) || v.type.text.trim().isEmpty) {
        _msg('پلاک و نوع تمام خودروها را کامل کنید.'); return;
      }
    }
    setState(() => _saving = true);
    try {
      final repo = await LocalRepository.create();
      final parties = await repo.listCounterparties();
      if (code.isNotEmpty && parties.any((p) => p['identificationCode']?.toString() == code && p['id']?.toString() != _editingId)) {
        _msg('این کد شناسایی قبلاً ثبت شده است.'); return;
      }
      final existing = await repo.listVehicles();
      final owned = existing.where((v) => v['counterpartyId']?.toString() == _editingId).toList();
      final ids = _drafts.map((v) => v.id).whereType<String>().toSet();
      final plates = <String>{};
      for (final v in _drafts) {
        final plate = v.plate.trim();
        if (!plates.add(plate) || existing.any((old) => old['plateNumber']?.toString() == plate && old['id']?.toString() != v.id && old['isActive'] != false)) {
          _msg('پلاک تکراری است: ' + plate); return;
        }
      }
      final partyId = _editingId ?? DateTime.now().microsecondsSinceEpoch.toString();
      await repo.saveCounterparty({'id': partyId, 'displayName': name, 'identificationCode': code, 'phone': _phone.text.trim(), 'description': _description.text.trim(), 'isActive': true});
      for (final old in owned.where((v) => !ids.contains(v['id'].toString()))) {
        await repo.saveVehicle({...old, 'isActive': false});
      }
      for (var i = 0; i < _drafts.length; i++) {
        final v = _drafts[i];
        await repo.saveVehicle({'id': v.id ?? (DateTime.now().microsecondsSinceEpoch.toString() + '-' + i.toString()), 'plateNumber': v.plate.trim(), 'vehicleType': v.type.text.trim(), 'counterpartyId': partyId, 'description': v.note.text.trim(), 'isActive': true});
      }
      _reset();
      final refreshed = await _load();
      if (!mounted) return;
      setState(() => _records = Future.value(refreshed));
      _msg('اطلاعات طرف‌حساب و خودروها ذخیره شد.');
    } catch (e) { _msg('خطا در ذخیره اطلاعات: ' + e.toString()); }
    finally { if (mounted) setState(() => _saving = false); }
  }

  void _reset() {
    _name.clear(); _code.clear(); _phone.clear(); _description.clear();
    _clearDrafts(); _editingId = null;
  }

  String _vehicleText(String id) {
    final list = _vehicles.where((v) => v['counterpartyId']?.toString() == id && v['isActive'] != false);
    return list.isEmpty ? 'خودرویی ثبت نشده' : list.map((v) => (v['plateNumber'] ?? '').toString() + ' · ' + (v['vehicleType'] ?? '').toString()).join('، ');
  }

  @override
  void dispose() {
    _name.dispose(); _code.dispose(); _phone.dispose(); _description.dispose(); _clearDrafts(); super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('رانندگان و طرف‌حساب‌ها')),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _records,
      builder: (context, snapshot) {
        final records = snapshot.data ?? [];
        return ListView(padding: const EdgeInsets.all(16), children: [
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(_editingId == null ? 'ثبت طرف‌حساب جدید' : 'ویرایش طرف‌حساب', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'نام و نام خانوادگی / عنوان طرف‌حساب')),
            const SizedBox(height: 8),
            TextField(controller: _code, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'کد شناسایی راننده (اختیاری)')),
            const SizedBox(height: 8),
            TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'شماره تماس')),
            const SizedBox(height: 8),
            TextField(controller: _description, decoration: const InputDecoration(labelText: 'توضیحات طرف‌حساب')),
            const Divider(height: 28),
            Row(children: [
              Expanded(child: Text('خودروهای متعلق به این طرف‌حساب', style: Theme.of(context).textTheme.titleMedium)),
              IconButton(tooltip: 'افزودن خودرو', onPressed: () => setState(() => _drafts.add(_VehicleDraft())), icon: const Icon(Icons.add_circle_outline)),
            ]),
            if (_drafts.isEmpty) const Text('برای افزودن خودرو، دکمه + را بزنید.', textAlign: TextAlign.center),
            for (var i = 0; i < _drafts.length; i++) _vehicleEditor(i),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: _saving ? null : _save, icon: const Icon(Icons.save_outlined), label: Text(_saving ? 'در حال ذخیره...' : _editingId == null ? 'ثبت طرف‌حساب' : 'ذخیره تغییرات')),
            if (_editingId != null) TextButton(onPressed: () => setState(_reset), child: const Text('لغو ویرایش')),
          ]))),
          const SizedBox(height: 18),
          Text('فهرست طرف‌حساب‌ها: ' + records.length.toString(), style: Theme.of(context).textTheme.titleMedium),
          if (snapshot.connectionState == ConnectionState.waiting) const Center(child: CircularProgressIndicator()),
          if (snapshot.hasError) Text('خطا در خواندن اطلاعات: ' + snapshot.error.toString()),
          for (final p in records) Card(child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text((p['displayName'] ?? '').toString()),
            subtitle: Text('کد: ' + (p['identificationCode'] ?? '-').toString() + ' · تماس: ' + (p['phone'] ?? '-').toString() + '\nخودروها: ' + _vehicleText(p['id'].toString())),
            isThreeLine: true,
            onTap: () => _edit(p),
            trailing: IconButton(tooltip: 'ویرایش', onPressed: () => _edit(p), icon: const Icon(Icons.edit_outlined)),
          )),
        ]);
      },
    ),
  );

  Widget _vehicleEditor(int index) {
    final v = _drafts[index];
    return Card(margin: const EdgeInsets.symmetric(vertical: 6), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [Expanded(child: Text('خودرو ' + (index + 1).toString())), IconButton(tooltip: 'حذف خودرو از این پرونده', onPressed: () => setState(() => _drafts.removeAt(index).dispose()), icon: const Icon(Icons.delete_outline))]),
      IranianPlateField(key: ValueKey((_editingId ?? 'new') + '-' + index.toString() + '-' + (v.id ?? 'new')), initialValue: v.plate, onChanged: (value) => v.plate = value),
      const SizedBox(height: 8),
      TextField(controller: v.type, textAlign: TextAlign.center, decoration: const InputDecoration(labelText: 'نوع خودرو؛ کامیون، نفتکش و ...')),
      const SizedBox(height: 8),
      TextField(controller: v.note, textAlign: TextAlign.center, decoration: const InputDecoration(labelText: 'مشخصات تکمیلی خودرو (اختیاری)')),
    ])));
  }
}

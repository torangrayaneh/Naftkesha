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
  String? _editingId;
  late Future<List<Map<String, dynamic>>> _records;
  List<Map<String, dynamic>> _counterparties = [];
  bool _loadingParties = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _records = _load();
    _loadParties();
  }

  Future<List<Map<String, dynamic>>> _load() async =>
      (await LocalRepository.create()).listVehicles();

  Future<void> _refresh() async {
    final repository = await LocalRepository.create();
    final values = await Future.wait([
      repository.listVehicles(),
      repository.listCounterparties(),
    ]);
    if (!mounted) return;
    setState(() {
      _records = Future.value(values[0]);
      _counterparties = values[1]
          .where((item) => item['isActive'] != false)
          .toList();
      _loadingParties = false;
    });
  }

  Future<void> _loadParties() async {
    try {
      final repository = await LocalRepository.create();
      final items = await repository.listCounterparties();
      if (!mounted) return;
      setState(() {
        _counterparties = items
            .where((item) => item['isActive'] != false)
            .toList();
        _loadingParties = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadingParties = false);
      _message('خواندن فهرست رانندگان ناموفق بود: $error');
    }
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> _chooseDriver() async {
    if (_loadingParties) return;
    final search = TextEditingController();
    String query = '';
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final normalized = query.trim().toLowerCase();
          final matches = _counterparties.where((item) {
            final name = (item['displayName'] ?? '').toString().toLowerCase();
            final code =
                (item['identificationCode'] ?? '').toString().toLowerCase();
            final phone = (item['phone'] ?? '').toString().toLowerCase();
            return normalized.isEmpty ||
                name.contains(normalized) ||
                code.contains(normalized) ||
                phone.contains(normalized);
          }).toList();
          return AlertDialog(
            title: const Text('انتخاب راننده', textAlign: TextAlign.center),
            content: SizedBox(
              width: 440,
              height: 420,
              child: Column(
                children: [
                  TextField(
                    controller: search,
                    autofocus: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      labelText: 'جست‌وجو با نام، کد شناسایی یا تماس',
                    ),
                    onChanged: (value) =>
                        setDialogState(() => query = value),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: matches.isEmpty
                        ? const Center(child: Text('راننده‌ای پیدا نشد'))
                        : ListView.builder(
                            itemCount: matches.length,
                            itemBuilder: (context, index) {
                              final item = matches[index];
                              final id = item['id'].toString();
                              final code =
                                  (item['identificationCode'] ?? '').toString();
                              return ListTile(
                                leading: const Icon(Icons.person_outline),
                                title: Text(
                                  (item['displayName'] ?? 'بدون نام')
                                      .toString(),
                                  textAlign: TextAlign.center,
                                ),
                                subtitle: Text(
                                  'کد شناسایی: ${code.isEmpty ? 'ثبت نشده' : code} · تماس: ${item['phone'] ?? '—'}',
                                  textAlign: TextAlign.center,
                                ),
                                selected: id == _driverId,
                                onTap: () => Navigator.pop(dialogContext, id),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('انصراف'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, ''),
                child: const Text('بدون راننده'),
              ),
            ],
          );
        },
      ),
    );
    search.dispose();
    if (selected != null && mounted) {
      setState(() => _driverId = selected.isEmpty ? null : selected);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final plate = _plate.text.trim();
    final validPlate = RegExp(
      r'^[0-9۰-۹]{2}\s[^\s]+\s[0-9۰-۹]{3}\sایران\s[0-9۰-۹]{2}$',
    ).hasMatch(plate);
    if (!validPlate || _type.text.trim().isEmpty) {
      _message('پلاک را کامل و مطابق قالب استاندارد وارد کنید و نوع خودرو را بنویسید.');
      return;
    }

    setState(() => _saving = true);
    try {
      final repository = await LocalRepository.create();
      final existing = await repository.listVehicles();
      final duplicate = existing.any((item) =>
          item['plateNumber']?.toString() == plate &&
          item['id']?.toString() != _editingId);
      if (duplicate) {
        _message('این شماره پلاک قبلاً ثبت شده است.');
        return;
      }
      final id = _editingId ??
          DateTime.now().microsecondsSinceEpoch.toString();
      await repository.saveVehicle({
        'id': id,
        'plateNumber': plate,
        'vehicleType': _type.text.trim(),
        'counterpartyId': _driverId,
        'description': _description.text.trim(),
        'isActive': true,
      });
      _resetForm();
      await _refresh();
      _message(_editingId == null ? 'خودرو ثبت شد.' : 'اطلاعات خودرو ویرایش شد.');
    } catch (error) {
      _message('ذخیره خودرو ناموفق بود: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _edit(Map<String, dynamic> item) {
    setState(() {
      _editingId = item['id']?.toString();
      _plate.text = (item['plateNumber'] ?? '').toString();
      _driverId = item['counterpartyId']?.toString();
      _type.text = (item['vehicleType'] ?? '').toString();
      _description.text = (item['description'] ?? '').toString();
    });
    _message('برای ویرایش پلاک، مقدار آن را دوباره در فیلد پلاک وارد کنید.');
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('غیرفعال‌سازی خودرو', textAlign: TextAlign.center),
        content: Text(
          'خودرو با پلاک ${item['plateNumber']} غیرفعال شود؟ سوابق قبلی حفظ خواهند شد.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('انصراف'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('غیرفعال‌سازی'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final repository = await LocalRepository.create();
      final records = await repository.listVehicles();
      final index = records.indexWhere((record) => record['id'] == item['id']);
      if (index >= 0) {
        records[index] = {...records[index], 'isActive': false};
        await repository.saveVehicle(records[index]);
      }
      if (_editingId == item['id']) _resetForm();
      await _refresh();
      _message('خودرو غیرفعال شد و سوابق آن حفظ شد.');
    } catch (error) {
      _message('حذف خودرو ناموفق بود: $error');
    }
  }

  String _driverName(String? id) {
    for (final item in _counterparties) {
      if (item['id']?.toString() == id) {
        return (item['displayName'] ?? '').toString();
      }
    }
    return 'راننده تعیین نشده';
  }

  void _resetForm() {
    _plate.clear();
    _type.clear();
    _description.clear();
    _driverId = null;
    _editingId = null;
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
        appBar: AppBar(
          title: const Text('ناوگان و خودروها'),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'بروزرسانی',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: _records,
          builder: (context, snapshot) {
            final records = snapshot.data ?? [];
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _editingId == null ? 'ثبت خودروی جدید' : 'ویرایش خودرو',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 14),
                          IranianPlateField(
                            key: ValueKey(_editingId ?? 'new-vehicle'),
                            initialValue: _editingId == null
                                ? ''
                                : (records.firstWhere(
                                      (item) => item['id'] == _editingId,
                                      orElse: () => <String, dynamic>{},
                                    )['plateNumber'] ?? '')
                                    .toString(),
                            onChanged: (value) => _plate.text = value,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _type,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              labelText: 'نوع خودرو؛ کامیون، نفتکش و ...',
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: _loadingParties ? null : _chooseDriver,
                            icon: const Icon(Icons.person_search_outlined),
                            label: Text(
                              _driverId == null
                                  ? 'انتخاب راننده از طرف‌حساب‌ها'
                                  : _driverName(_driverId),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          if (_loadingParties)
                            const LinearProgressIndicator(),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _description,
                            textAlign: TextAlign.center,
                            decoration:
                                const InputDecoration(labelText: 'توضیحات'),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: _saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.save_outlined),
                            label: Text(
                              _saving
                                  ? 'در حال ذخیره...'
                                  : _editingId == null
                                      ? 'ثبت خودرو'
                                      : 'ذخیره تغییرات',
                            ),
                          ),
                          if (_editingId != null)
                            TextButton(
                              onPressed: () => setState(_resetForm),
                              child: const Text('لغو ویرایش'),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'خودروهای ثبت‌شده: ${records.length}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Center(child: CircularProgressIndicator())
                  else if (snapshot.hasError)
                    Center(child: Text('خطا در خواندن خودروها: ${snapshot.error}'))
                  else if (records.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'هنوز خودرویی ثبت نشده است.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    for (final item in records)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.local_shipping_outlined),
                          title: Text(
                            '${item['plateNumber'] ?? ''}${item['isActive'] == false ? ' · غیرفعال' : ''}',
                            textAlign: TextAlign.center,
                          ),
                          subtitle: Text(
                            '${item['vehicleType'] ?? ''} · راننده: ${_driverName(item['counterpartyId']?.toString())}',
                            textAlign: TextAlign.center,
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') _edit(item);
                              if (value == 'delete') _delete(item);
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('ویرایش'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('حذف'),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            );
          },
        ),
      );
}

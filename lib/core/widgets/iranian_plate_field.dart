import 'package:flutter/material.dart';

/// استاندارد ورود پلاک ملی خودروهای ایران؛ مقدار نهایی به‌صورت متن ذخیره می‌شود.
class IranianPlateField extends StatefulWidget {
  const IranianPlateField({
    super.key,
    required this.onChanged,
    this.initialValue = '',
    this.label = 'شماره پلاک',
  });

  final ValueChanged<String> onChanged;
  final String initialValue;
  final String label;

  @override
  State<IranianPlateField> createState() => _IranianPlateFieldState();
}

class _IranianPlateFieldState extends State<IranianPlateField> {
  static const _letters = <String>[
    'الف', 'ب', 'پ', 'ت', 'ث', 'ج', 'چ', 'ح', 'خ', 'د', 'ذ', 'ر',
    'ز', 'ژ', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ع', 'غ', 'ف', 'ق',
    'ک', 'گ', 'ل', 'م', 'ن', 'و', 'ه', 'ی',
  ];

  final _right = TextEditingController();
  final _middle = TextEditingController();
  final _iran = TextEditingController();
  String _letter = 'ب';

  @override
  void initState() {
    super.initState();
    final match = RegExp(
      r'^([0-9۰-۹]{2})\\s+([^\\s]+)\\s+([0-9۰-۹]{3})\\s+ایران\\s+([0-9۰-۹]{2})
  }

  void _emit() {
    final value = '${_right.text} $_letter ${_middle.text} ایران ${_iran.text}';
    widget.onChanged(value.trim());
  }

  @override
  void dispose() {
    _right.dispose();
    _middle.dispose();
    _iran.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(widget.label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _iran,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 2,
                decoration: const InputDecoration(
                  counterText: '',
                  labelText: 'ایران',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _emit(),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: TextField(
                controller: _middle,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 3,
                decoration: const InputDecoration(
                  counterText: '',
                  labelText: 'سه رقم',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _emit(),
              ),
            ),
            const SizedBox(width: 5),
            DropdownButton<String>(
              value: _letter,
              underline: const SizedBox.shrink(),
              items: _letters.map((letter) => DropdownMenuItem(
                value: letter,
                child: Text(letter),
              )).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _letter = value);
                _emit();
              },
            ),
            const SizedBox(width: 5),
            Expanded(
              child: TextField(
                controller: _right,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 2,
                decoration: const InputDecoration(
                  counterText: '',
                  labelText: 'دو رقم',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _emit(),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
,
    ).firstMatch(widget.initialValue.trim());
    if (match != null) {
      _right.text = match.group(1)!;
      if (_letters.contains(match.group(2))) _letter = match.group(2)!;
      _middle.text = match.group(3)!;
      _iran.text = match.group(4)!;
    } else {
      final digits = widget.initialValue.replaceAll(RegExp(r'[^0-9۰-۹]'), '');
      if (digits.length >= 2) _right.text = digits.substring(0, 2);
      if (digits.length >= 5) _middle.text = digits.substring(2, 5);
      if (digits.length >= 7) _iran.text = digits.substring(5, 7);
    }
  }

  void _emit() {
    final value = '${_right.text} $_letter ${_middle.text} ایران ${_iran.text}';
    widget.onChanged(value.trim());
  }

  @override
  void dispose() {
    _right.dispose();
    _middle.dispose();
    _iran.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(widget.label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _iran,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 2,
                decoration: const InputDecoration(
                  counterText: '',
                  labelText: 'ایران',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _emit(),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: TextField(
                controller: _middle,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 3,
                decoration: const InputDecoration(
                  counterText: '',
                  labelText: 'سه رقم',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _emit(),
              ),
            ),
            const SizedBox(width: 5),
            DropdownButton<String>(
              value: _letter,
              underline: const SizedBox.shrink(),
              items: _letters.map((letter) => DropdownMenuItem(
                value: letter,
                child: Text(letter),
              )).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _letter = value);
                _emit();
              },
            ),
            const SizedBox(width: 5),
            Expanded(
              child: TextField(
                controller: _right,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 2,
                decoration: const InputDecoration(
                  counterText: '',
                  labelText: 'دو رقم',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _emit(),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

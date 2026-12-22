import 'package:flutter/material.dart';

import '../../fleet/presentation/vehicles_page.dart';
import 'counterparties_page.dart';

class PartiesFleetPage extends StatelessWidget {
  const PartiesFleetPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('رانندگان، طرف‌حساب‌ها و ناوگان'),
          centerTitle: true,
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'مدیریت یکپارچه اشخاص، رانندگان و خودروها',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'راننده ابتدا در فهرست طرف‌حساب‌ها ثبت می‌شود و سپس از همان فهرست به خودرو متصل خواهد شد؛ بنابراین اطلاعات تکراری ایجاد نمی‌شود.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 22),
                _SectionTile(
                  icon: Icons.people_alt_outlined,
                  title: 'رانندگان و طرف‌حساب‌ها',
                  subtitle: 'ثبت اشخاص و شرکت‌ها، کد شناسایی، شماره تماس و اطلاعات حساب',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CounterpartiesPage(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _SectionTile(
                  icon: Icons.local_shipping_outlined,
                  title: 'خودروها و ناوگان',
                  subtitle: 'ثبت پلاک ایرانی، نوع خودرو، اتصال راننده و نگهداری سوابق',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const VehiclesPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    size: 28,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_left),
              ],
            ),
          ),
        ),
      );
}

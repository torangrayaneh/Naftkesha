import 'package:flutter/material.dart';
import 'features/accounting/presentation/ledger_preview_page.dart';
import 'features/accounting/presentation/driver_accounting_page.dart';
import 'features/parties/presentation/counterparties_page.dart';
import 'features/fleet/presentation/vehicles_page.dart';
import 'features/dispatch/presentation/dispatch_sheets_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NaftkeshaApp());
}

class NaftkeshaApp extends StatelessWidget {
  const NaftkeshaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0F766E);
    return MaterialApp(
      title: 'نفتکش‌های تدارکاتی اصفهان',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
          surface: const Color(0xFF111827),
        ),
        scaffoldBackgroundColor: const Color(0xFF0B1220),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF111827),
          centerTitle: false,
        ),
        cardTheme: const CardThemeData(
          color: Color(0xFF172235),
          elevation: 0,
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: DashboardPage(),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = [
      ('رانندگان و طرف‌حساب‌ها', Icons.people_alt_outlined, 'ثبت و جست‌وجوی رانندگان'),
      ('خودروها و ناوگان', Icons.local_shipping_outlined, 'ثبت و جست‌وجوی خودروها'),
      ('لیست خروج سرویس', Icons.fact_check_outlined, 'ایجاد لیست و ثبت ردیف‌های خروج'),
      ('دریافت و پرداخت', Icons.account_balance_wallet_outlined, 'ثبت گردش مالی و شماره فیش'),
      ('دفتر حساب طرف‌حساب', Icons.menu_book_outlined, 'مشاهده گردش و مانده حساب'),
      ('تحویل به حسابداری', Icons.assignment_turned_in_outlined, 'ثبت تحویل هر صفحه و رسید'),
      ('گزارش‌ها و خروجی', Icons.summarize_outlined, 'گزارش بازه‌ای و چاپ'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('نفتکش‌های تدارکاتی اصفهان'),
        actions: [
          IconButton(
            tooltip: 'درباره ما',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const AboutPage(),
              ));
            },
            icon: const Icon(Icons.info_outline),
          ),
          IconButton(
            tooltip: 'تنظیمات',
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('داشبورد مدیریت سرویس و حسابداری',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('نسخه پایه محصول · آماده توسعه مرحله‌ای',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 760 ? 3 : 1;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: entries.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: columns == 1 ? 3.0 : 1.65,
                    ),
                    itemBuilder: (context, index) {
                      final item = entries[index];
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            if (index == 0) {
                              Navigator.of(context).push(MaterialPageRoute<void>(
                                builder: (_) => const CounterpartiesPage(),
                              ));
                            } else if (index == 1) {
                              Navigator.of(context).push(MaterialPageRoute<void>(
                                builder: (_) => const VehiclesPage(),
                              ));
                            } else if (index == 2) {
                              Navigator.of(context).push(MaterialPageRoute<void>(
                                builder: (_) => const DispatchSheetsPage(),
                              ));
                            } else if (index == 3 || index == 4) {
                              Navigator.of(context).push(MaterialPageRoute<void>(
                                builder: (_) => DriverAccountingPage(
                                  initialTab: index == 3 ? 0 : 1,
                                ),
                              ));
                            } else if (index == 5) {
                              Navigator.of(context).push(MaterialPageRoute<void>(
                                builder: (_) => const LedgerPreviewPage(),
                              ));
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(
                                  'بخش «${item.$1}» در نقشه توسعه قرار دارد.')),
                              );
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(item.$2, size: 32,
                                    color: Theme.of(context).colorScheme.primary),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.$1,
                                          style: Theme.of(context).textTheme.titleMedium),
                                      const SizedBox(height: 5),
                                      Text(item.$3,
                                          style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_left),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('درباره ما')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(Icons.local_shipping_outlined, size: 54, color: color),
                      const SizedBox(height: 16),
                      Text('نفتکش‌های تدارکاتی اصفهان',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 12),
                      Text('طراحی و توسعه',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text('شرکت ترنج رایانه اسپادانا',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 24),
                      const ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.email_outlined),
                        title: Text('ایمیل'),
                        subtitle: SelectableText('torangrayaneh@gmail.com'),
                      ),
                      const ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.phone_outlined),
                        title: Text('شماره تماس'),
                        subtitle: SelectableText('۰۹۲۰۲۲۰۹۱۹۰'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('تمام حقوق این نرم‌افزار متعلق به شرکت ترنج رایانه اسپادانا است.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

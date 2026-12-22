import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/licensing/trial_access_service.dart';
import 'features/accounting/presentation/ledger_preview_page.dart';
import 'features/accounting/presentation/driver_accounting_page.dart';
import 'features/dispatch/presentation/dispatch_sheets_page.dart';
import 'features/fleet/presentation/vehicles_page.dart';
import 'features/parties/presentation/counterparties_page.dart';
import 'features/reports/presentation/reports_page.dart';

class TrialAccessState {
  const TrialAccessState({required this.isExpired, required this.clockRollbackDetected});
  final bool isExpired;
  final bool clockRollbackDetected;
}

class TrialAccessService {
  static const _duration = Duration(days: 60);
  static const _startKey = 'naftkesha.license.trial_started_at.v1';
  static const _lastSeenKey = 'naftkesha.license.last_seen_at.v1';

  Future<TrialAccessState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toUtc();
    final started = prefs.getInt(_startKey);
    if (started == null) {
      final stamp = now.millisecondsSinceEpoch;
      await prefs.setInt(_startKey, stamp);
      await prefs.setInt(_lastSeenKey, stamp);
      return const TrialAccessState(isExpired: false, clockRollbackDetected: false);
    }
    final lastSeen = prefs.getInt(_lastSeenKey) ?? started;
    final rollback = now.isBefore(
      DateTime.fromMillisecondsSinceEpoch(lastSeen, isUtc: true).subtract(const Duration(minutes: 5)),
    );
    if (!rollback && now.millisecondsSinceEpoch > lastSeen) {
      await prefs.setInt(_lastSeenKey, now.millisecondsSinceEpoch);
    }
    return TrialAccessState(
      isExpired: now.millisecondsSinceEpoch - started >= _duration.inMilliseconds,
      clockRollbackDetected: rollback,
    );
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NaftkeshaApp());
}

class NaftkeshaApp extends StatelessWidget {
  const NaftkeshaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF0A1422);
    const surface = Color(0xFF142638);
    const accent = Color(0xFF38B9A8);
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
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
          surface: surface,
        ),
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          centerTitle: true,
          elevation: 0,
          titleTextStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
        ),
        cardTheme: CardThemeData(
          color: surface.withValues(alpha: .82),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.white.withValues(alpha: .10)),
          ),
          margin: EdgeInsets.zero,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withValues(alpha: .045),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: .13)),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: AccessGate(),
      ),
    );
  }
}

class AccessGate extends StatefulWidget {
  const AccessGate({super.key});

  @override
  State<AccessGate> createState() => _AccessGateState();
}

class _AccessGateState extends State<AccessGate> {
  late final Future<TrialAccessState> _trial = TrialAccessService().load();

  @override
  Widget build(BuildContext context) => FutureBuilder<TrialAccessState>(
        future: _trial,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return const LicenseRequiredPage(
              reason: 'امکان بررسی مجوز وجود ندارد. لطفاً برای فعال‌سازی با پشتیبانی تماس بگیرید.',
            );
          }
          final state = snapshot.data!;
          if (state.isExpired || state.clockRollbackDetected) {
            return LicenseRequiredPage(
              reason: state.clockRollbackDetected
                  ? 'اعتبار زمانی دستگاه قابل تأیید نیست.'
                  : 'مهلت استفاده رایگان به پایان رسیده است.',
            );
          }
          // The trial is intentionally invisible: the complete app UI and all
          // existing features remain available without banners or countdowns.
          return const DashboardPage();
        },
      );
}

class LicenseRequiredPage extends StatelessWidget {
  const LicenseRequiredPage({super.key, required this.reason});
  final String reason;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('درخواست لایسنس'), centerTitle: true),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 60),
                      const SizedBox(height: 18),
                      Text('برای ادامه استفاده، لایسنس نرم‌افزار لازم است',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Text(reason, textAlign: TextAlign.center),
                      const SizedBox(height: 20),
                      const Text('جهت دریافت لایسنس با شرکت ترنج رایانه اسپادانا تماس بگیرید.',
                          textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      const SelectableText('torangrayaneh@gmail.com'),
                      const SelectableText('۰۹۲۰۲۲۰۹۱۹۰'),
                      const SizedBox(height: 20),
                      const Text('اطلاعات و سوابق ثبت‌شده شما حذف نمی‌شوند.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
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
      ('گزارش‌ها و خروجی', Icons.summarize_outlined, 'گزارش بازه‌ای و خروجی Excel'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('نفتکش‌های تدارکاتی اصفهان'),
        actions: [
          IconButton(
            tooltip: 'درباره ما',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutPage()),
            ),
            icon: const Icon(Icons.info_outline),
          ),
          IconButton(tooltip: 'تنظیمات', onPressed: () {}, icon: const Icon(Icons.settings_outlined)),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 8),
              Text('داشبورد مدیریت سرویس و حسابداری',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('سامانه یکپارچه ناوگان، خروج سرویس و امور مالی',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 760 ? 3 : 1;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: entries.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: columns == 1 ? 3.15 : 1.65,
                    ),
                    itemBuilder: (context, index) {
                      final item = entries[index];
                      return _GlassMenuTile(
                        icon: item.$2,
                        title: item.$1,
                        subtitle: item.$3,
                        onTap: () {
                          Widget? page;
                          if (index == 0) page = const CounterpartiesPage();
                          if (index == 1) page = const VehiclesPage();
                          if (index == 2) page = const DispatchSheetsPage();
                          if (index == 3 || index == 4) {
                            page = DriverAccountingPage(initialTab: index == 3 ? 0 : 1);
                          }
                          if (index == 5) page = const LedgerPreviewPage();
                          if (index == 6) page = const ReportsPage();
                          if (page != null) {
                            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page!));
                          }
                        },
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              Text('نسخه مشترک اندروید و ویندوز · ذخیره‌سازی محلی',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white54)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassMenuTile extends StatelessWidget {
  const _GlassMenuTile({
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
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: Material(
        color: Colors.white.withValues(alpha: .055),
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: .14)),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Colors.white.withValues(alpha: .095),
                  const Color(0xFF38B9A8).withValues(alpha: .045),
                ],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF38B9A8).withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 27, color: const Color(0xFF64D8C8)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(title, textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 5),
                      Text(subtitle, textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_left, color: Colors.white54),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('درباره ما'), centerTitle: true),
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
                      Text('طراحی و توسعه', textAlign: TextAlign.center,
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
              const Text('تمام حقوق این نرم‌افزار متعلق به شرکت ترنج رایانه اسپادانا است.',
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

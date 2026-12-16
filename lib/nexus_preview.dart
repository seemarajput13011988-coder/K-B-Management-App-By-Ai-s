import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const NexusPreviewApp());

abstract final class NexusPalette {
  static const ink = Color(0xFF25243D);
  static const muted = Color(0xFF88879D);
  static const violet = Color(0xFF7057EA);
  static const violetDeep = Color(0xFF382C83);
  static const cyan = Color(0xFF48C5D8);
  static const coral = Color(0xFFFF806E);
  static const lime = Color(0xFFB7DB66);
  static const canvas = Color(0xFFF5F4FA);
  static const lilac = Color(0xFFEDE9FF);
  static const mint = Color(0xFFE2F6F1);
  static const peach = Color(0xFFFFEAE3);
  static const butter = Color(0xFFFFF3D9);
  static const darkCanvas = Color(0xFF11111E);
  static const darkSurface = Color(0xFF1D1C2D);
}

class NexusPreviewApp extends StatefulWidget {
  const NexusPreviewApp({super.key});

  @override
  State<NexusPreviewApp> createState() => _NexusPreviewAppState();
}

class _NexusPreviewAppState extends State<NexusPreviewApp> {
  ThemeMode _mode = ThemeMode.light;

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: NexusPalette.violet,
      brightness: brightness,
    ).copyWith(
      primary: NexusPalette.violet,
      secondary: NexusPalette.cyan,
      surface: dark ? NexusPalette.darkSurface : Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          dark ? NexusPalette.darkCanvas : NexusPalette.canvas,
      dividerColor: dark ? Colors.white12 : const Color(0xFFECEAF2),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor:
            dark ? NexusPalette.darkCanvas : NexusPalette.canvas,
        foregroundColor: dark ? Colors.white : NexusPalette.ink,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: dark ? NexusPalette.darkSurface : Colors.white,
        indicatorColor: dark
            ? NexusPalette.violet.withValues(alpha: .25)
            : NexusPalette.lilac,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 10,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            letterSpacing: .1,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF29283B) : Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: NexusPalette.muted, fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: NexusPalette.violet, width: 1.4),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'K&B Management Nexus',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _mode,
      home: NexusWorkspace(
        isDark: _mode == ThemeMode.dark,
        onToggleTheme: () => setState(() {
          _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
        }),
      ),
    );
  }
}

class NexusWorkspace extends StatefulWidget {
  const NexusWorkspace({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<NexusWorkspace> createState() => _NexusWorkspaceState();
}

class _NexusWorkspaceState extends State<NexusWorkspace> {
  int _tab = 0;
  bool _admin = true;

  void _openAssistant() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AssistantSheet(),
    );
  }

  Widget _page() {
    switch (_tab) {
      case 1:
        return const CustomersPage(key: ValueKey('customers'));
      case 2:
        return TeamPage(key: const ValueKey('team'), admin: _admin);
      case 3:
        return const OperationsPage(key: ValueKey('operations'));
      case 4:
        return const FinancePage(key: ValueKey('finance'));
      default:
        return DashboardPage(
          key: const ValueKey('dashboard'),
          admin: _admin,
          onNavigate: (index) => setState(() => _tab = index),
          onAssistant: _openAssistant,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _WorkspaceHeader(
              admin: _admin,
              dark: dark,
              onSearch: () => setState(() => _tab = 1),
              onRoleChanged: (value) => setState(() => _admin = value),
              onTheme: widget.onToggleTheme,
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 340),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final slide = Tween<Offset>(
                    begin: const Offset(.035, .012),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ));
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: _page(),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'nexus-assistant-fab',
        onPressed: _openAssistant,
        backgroundColor: NexusPalette.violet,
        foregroundColor: Colors.white,
        elevation: 5,
        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
        label: const Text(
          'Nexus AI',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(
            key: ValueKey('nav-home'),
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard_rounded),
            label: 'Overview',
          ),
          NavigationDestination(
            key: ValueKey('nav-customers'),
            icon: Icon(Icons.people_alt_outlined),
            selectedIcon: Icon(Icons.people_alt_rounded),
            label: 'Customers',
          ),
          NavigationDestination(
            key: ValueKey('nav-team'),
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Team',
          ),
          NavigationDestination(
            key: ValueKey('nav-operations'),
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route_rounded),
            label: 'Activity',
          ),
          NavigationDestination(
            key: ValueKey('nav-finance'),
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Finance',
          ),
        ],
      ),
    );
  }
}

class _WorkspaceHeader extends StatelessWidget {
  const _WorkspaceHeader({
    required this.admin,
    required this.dark,
    required this.onSearch,
    required this.onRoleChanged,
    required this.onTheme,
  });

  final bool admin;
  final bool dark;
  final VoidCallback onSearch;
  final ValueChanged<bool> onRoleChanged;
  final VoidCallback onTheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 11, 16, 10),
      child: Row(
        children: [
          const _BrandMark(),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'K&B NEXUS',
                  style: TextStyle(
                    color: dark ? Colors.white : NexusPalette.ink,
                    fontSize: 14,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .7,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'NET SERVICE  •  MANAGEMENT',
                  style: TextStyle(
                    color: NexusPalette.muted,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .8,
                  ),
                ),
              ],
            ),
          ),
          _HeaderIcon(
            icon: Icons.search_rounded,
            tooltip: 'Search customers',
            onTap: onSearch,
          ),
          const SizedBox(width: 5),
          _HeaderIcon(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications preview',
            onTap: () => _showMessage(context, 'Notifications preview'),
          ),
          const SizedBox(width: 7),
          PopupMenuButton<String>(
            tooltip: 'Workspace settings',
            onSelected: (value) {
              if (value == 'role') onRoleChanged(!admin);
              if (value == 'theme') onTheme();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'role',
                child: Text(admin ? 'Preview staff workspace' : 'Preview admin workspace'),
              ),
              PopupMenuItem(
                value: 'theme',
                child: Text(dark ? 'Switch to light appearance' : 'Switch to dark appearance'),
              ),
            ],
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: admin
                    ? NexusPalette.lilac
                    : NexusPalette.mint,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                admin ? 'BR' : 'ST',
                style: const TextStyle(
                  color: NexusPalette.violetDeep,
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 43,
      height: 43,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [NexusPalette.violet, Color(0xFF9A78FA), NexusPalette.cyan],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: NexusPalette.violet.withValues(alpha: .24),
            blurRadius: 13,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -.55,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white.withValues(alpha: .8), width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const Text(
            '&',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 18,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, size: 21),
      style: IconButton.styleFrom(
        foregroundColor: dark ? Colors.white : NexusPalette.ink,
        backgroundColor: dark ? Colors.white.withValues(alpha: .06) : Colors.white,
        fixedSize: const Size(38, 38),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.admin,
    required this.onNavigate,
    required this.onAssistant,
  });

  final bool admin;
  final ValueChanged<int> onNavigate;
  final VoidCallback onAssistant;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final dateText = _weekday(now.weekday) +
        '  •  ' +
        now.day.toString() +
        ' ' +
        _month(now.month).toUpperCase();

    return ListView(
      key: const PageStorageKey('dashboard-scroll'),
      padding: const EdgeInsets.fromLTRB(20, 9, 20, 112),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateText,
                    style: const TextStyle(
                      color: NexusPalette.muted,
                      fontSize: 9,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    greeting + (admin ? ', Brajraj' : ', team'),
                    style: TextStyle(
                      color: _ink(context),
                      fontWeight: FontWeight.w900,
                      fontSize: 25,
                      letterSpacing: -.9,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    admin
                        ? 'Your service operations, in one clear view.'
                        : 'A fresh look at your workday.',
                    style: const TextStyle(
                      color: NexusPalette.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const _PreviewSeal(),
          ],
        ),
        const SizedBox(height: 18),
        _BusinessPulseCard(admin: admin),
        const SizedBox(height: 24),
        _SectionTitle(
          eyebrow: 'THE BIG PICTURE',
          title: 'Service pulse',
          trailing: 'TODAY',
        ),
        const SizedBox(height: 11),
        const _PulseMetrics(),
        const SizedBox(height: 25),
        _SectionTitle(
          eyebrow: 'YOUR SHORTCUTS',
          title: 'Make a move',
          trailing: '4 TOOLS',
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            _QuickAction(
              label: 'Add customer',
              icon: Icons.person_add_alt_1_rounded,
              color: NexusPalette.violet,
              onTap: () => onNavigate(1),
            ),
            _QuickAction(
              label: 'Collect payment',
              icon: Icons.currency_rupee_rounded,
              color: const Color(0xFF169C83),
              onTap: () => onNavigate(4),
            ),
            _QuickAction(
              label: 'Team status',
              icon: Icons.groups_rounded,
              color: NexusPalette.coral,
              onTap: () => onNavigate(2),
            ),
            _QuickAction(
              label: 'Ask Nexus',
              icon: Icons.auto_awesome_rounded,
              color: const Color(0xFF478DC7),
              onTap: onAssistant,
            ),
          ],
        ),
        const SizedBox(height: 25),
        _SectionTitle(
          eyebrow: 'NEEDS A HUMAN',
          title: 'Attention queue',
          trailing: '3 ITEMS',
        ),
        const SizedBox(height: 11),
        const _AttentionQueue(),
        const SizedBox(height: 24),
        _SectionTitle(
          eyebrow: 'THE LATEST',
          title: 'Activity stream',
          trailing: 'SAMPLE',
        ),
        const SizedBox(height: 10),
        const _ActivityStream(),
        const SizedBox(height: 16),
        const _SampleDataNote(),
      ],
    );
  }
}

class _PreviewSeal extends StatelessWidget {
  const _PreviewSeal();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: NexusPalette.lilac,
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Row(
        children: [
          Icon(Icons.auto_awesome_rounded, size: 11, color: NexusPalette.violet),
          SizedBox(width: 5),
          Text(
            'PREVIEW',
            style: TextStyle(
              color: NexusPalette.violetDeep,
              fontWeight: FontWeight.w900,
              fontSize: 8,
              letterSpacing: .7,
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessPulseCard extends StatefulWidget {
  const _BusinessPulseCard({required this.admin});

  final bool admin;

  @override
  State<_BusinessPulseCard> createState() => _BusinessPulseCardState();
}

class _BusinessPulseCardState extends State<_BusinessPulseCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 211,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF282052),
            Color(0xFF5342B4),
            Color(0xFF8065EF),
          ],
        ),
        borderRadius: BorderRadius.circular(27),
        boxShadow: [
          BoxShadow(
            color: NexusPalette.violet.withValues(alpha: .25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) => CustomPaint(
                painter: _OrbitPainter(_controller.value),
              ),
            ),
          ),
          Positioned(
            right: -31,
            top: 27,
            child: Container(
              width: 145,
              height: 145,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: .09), width: 1),
              ),
            ),
          ),
          Positioned(
            right: 19,
            top: 78,
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: NexusPalette.lime,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: NexusPalette.lime, blurRadius: 14)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: .13)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.bolt_rounded, color: NexusPalette.lime, size: 13),
                          SizedBox(width: 5),
                          Text(
                            'BUSINESS PULSE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      widget.admin ? 'ADMIN VIEW' : 'STAFF VIEW',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 8,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  widget.admin ? '₹ 24,850' : '08:42 AM',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.3,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.admin ? 'Collected today  ·  sample figure' : 'Shift overview  ·  sample time',
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const _HeroFootprint(
                      icon: Icons.trending_up_rounded,
                      value: '+12.8%',
                      label: 'THIS WEEK',
                      tint: NexusPalette.lime,
                    ),
                    const SizedBox(width: 18),
                    Container(width: 1, height: 27, color: Colors.white24),
                    const SizedBox(width: 18),
                    _HeroFootprint(
                      icon: Icons.wifi_rounded,
                      value: widget.admin ? '1,284' : '04',
                      label: widget.admin ? 'CONNECTIONS' : 'TASKS TODAY',
                      tint: const Color(0xFF83E8F2),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 79,
                      height: 29,
                      child: CustomPaint(painter: _SparklinePainter()),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .88, size.height * .29);
    final glow = Paint()..color = Colors.white.withValues(alpha: .055);
    canvas.drawCircle(center, 41 + math.sin(progress * math.pi * 2) * 4, glow);
    final ring = Paint()
      ..color = Colors.white.withValues(alpha: .16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, 59, ring);
    canvas.drawCircle(center, 76, ring);
    final angle = progress * math.pi * 2;
    final dot = Offset(
      center.dx + math.cos(angle) * 76,
      center.dy + math.sin(angle) * 76,
    );
    canvas.drawCircle(dot, 3.5, Paint()..color = NexusPalette.cyan);
    final path = Path()
      ..moveTo(size.width * .48, size.height * .85)
      ..cubicTo(
        size.width * .66,
        size.height * .70,
        size.width * .75,
        size.height * 1.02,
        size.width * 1.04,
        size.height * .74,
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: .12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _SparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const values = [17.0, 12.0, 15.0, 8.0, 13.0, 5.0, 9.0, 2.0, 6.0, 1.0];
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final point = Offset(
        size.width * i / (values.length - 1),
        values[i] / 20 * size.height,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = NexusPalette.lime
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => false;
}

class _HeroFootprint extends StatelessWidget {
  const _HeroFootprint({
    required this.icon,
    required this.value,
    required this.label,
    required this.tint,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: tint, size: 15),
        const SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 7,
                fontWeight: FontWeight.w900,
                letterSpacing: .7,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.eyebrow,
    required this.title,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: const TextStyle(
                  color: NexusPalette.muted,
                  fontSize: 8,
                  letterSpacing: 1.35,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                style: TextStyle(
                  color: _ink(context),
                  fontSize: 17,
                  height: 1,
                  letterSpacing: -.35,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: const TextStyle(
              color: NexusPalette.muted,
              fontSize: 8,
              letterSpacing: .8,
              fontWeight: FontWeight.w900,
            ),
          ),
      ],
    );
  }
}

class _PulseMetrics extends StatelessWidget {
  const _PulseMetrics();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: dark ? Colors.white10 : const Color(0xFFECEAF2),
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            child: _MetricColumn(
              value: '1,206',
              label: 'ACTIVE',
              icon: Icons.wifi_rounded,
              tint: NexusPalette.violet,
            ),
          ),
          _MetricDivider(),
          Expanded(
            child: _MetricColumn(
              value: '08',
              label: 'COMPLAINTS',
              icon: Icons.headset_mic_rounded,
              tint: NexusPalette.coral,
            ),
          ),
          _MetricDivider(),
          Expanded(
            child: _MetricColumn(
              value: '12 / 14',
              label: 'PRESENT',
              icon: Icons.groups_rounded,
              tint: Color(0xFF159B82),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.value,
    required this.label,
    required this.icon,
    required this.tint,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: tint, size: 17),
        const SizedBox(height: 9),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              color: _ink(context),
              fontSize: 18,
              letterSpacing: -.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            color: NexusPalette.muted,
            fontSize: 7,
            letterSpacing: .8,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 48,
        margin: const EdgeInsets.symmetric(horizontal: 9),
        color: Theme.of(context).dividerColor,
      );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .11),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(icon, color: color, size: 21),
                ),
                const SizedBox(height: 7),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _ink(context),
                    fontSize: 8,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AttentionQueue extends StatelessWidget {
  const _AttentionQueue();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 5, 14, 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          _AttentionRow(
            icon: Icons.currency_rupee_rounded,
            color: NexusPalette.coral,
            background: NexusPalette.peach,
            title: 'Payment follow-up',
            detail: '3 accounts need a review',
            action: '₹ 4,650',
          ),
          Divider(height: 1, color: Theme.of(context).dividerColor),
          _AttentionRow(
            icon: Icons.support_agent_rounded,
            color: const Color(0xFFC18A21),
            background: NexusPalette.butter,
            title: 'Unassigned complaints',
            detail: '2 service requests waiting',
            action: 'OPEN',
          ),
          Divider(height: 1, color: Theme.of(context).dividerColor),
          _AttentionRow(
            icon: Icons.verified_user_rounded,
            color: NexusPalette.violet,
            background: NexusPalette.lilac,
            title: 'Staff approval',
            detail: '1 profile change for review',
            action: 'REVIEW',
          ),
        ],
      ),
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.detail,
    required this.action,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String detail;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _ink(context),
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    color: NexusPalette.muted,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text(
            action,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityStream extends StatelessWidget {
  const _ActivityStream();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _ActivityItem(
          icon: Icons.check_rounded,
          tint: Color(0xFF159B82),
          background: NexusPalette.mint,
          title: 'Payment recorded',
          detail: 'Ravi Patel  ·  Plan renewal',
          time: '12 min',
          isLast: false,
        ),
        _ActivityItem(
          icon: Icons.headset_mic_rounded,
          tint: NexusPalette.coral,
          background: NexusPalette.peach,
          title: 'New service request',
          detail: 'Internet speed  ·  Customer KB2048',
          time: '38 min',
          isLast: false,
        ),
        _ActivityItem(
          icon: Icons.home_repair_service_rounded,
          tint: NexusPalette.violet,
          background: NexusPalette.lilac,
          title: 'Field visit completed',
          detail: 'Installation  ·  Naroda zone',
          time: '1 hr',
          isLast: true,
        ),
      ],
    );
  }
}

class _ActivityItem extends StatelessWidget {
  const _ActivityItem({
    required this.icon,
    required this.tint,
    required this.background,
    required this.title,
    required this.detail,
    required this.time,
    required this.isLast,
  });

  final IconData icon;
  final Color tint;
  final Color background;
  final String title;
  final String detail;
  final String time;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: 39,
            child: Column(
              children: [
                Container(
                  width: 31,
                  height: 31,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: tint, size: 16),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 15, top: 1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: _ink(context),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: NexusPalette.muted,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text(
            time,
            style: const TextStyle(color: NexusPalette.muted, fontSize: 8),
          ),
        ],
      ),
    );
  }
}

class _SampleDataNote extends StatelessWidget {
  const _SampleDataNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.info_outline_rounded, color: NexusPalette.muted, size: 13),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'Illustrative preview data only. No customer or staff records are changed.',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: .55),
              fontSize: 8,
            ),
          ),
        ),
      ],
    );
  }
}

class CustomerRecord {
  const CustomerRecord({
    required this.name,
    required this.id,
    required this.plan,
    required this.status,
    required this.initials,
    required this.color,
  });

  final String name;
  final String id;
  final String plan;
  final String status;
  final String initials;
  final Color color;
}

const _customerRecords = [
  CustomerRecord(name: 'Ravi Patel', id: 'KB2048', plan: '30 Mbps  ·  Broadband', status: 'Active', initials: 'RP', color: NexusPalette.violet),
  CustomerRecord(name: 'Nisha Shah', id: 'KB2041', plan: '50 Mbps  ·  Internet + IPTV', status: 'Active', initials: 'NS', color: Color(0xFF168F7A)),
  CustomerRecord(name: 'Amit Prajapati', id: 'KB2037', plan: '30 Mbps  ·  Broadband', status: 'Due', initials: 'AP', color: NexusPalette.coral),
  CustomerRecord(name: 'Mehul Parmar', id: 'KB2029', plan: '100 Mbps  ·  Broadband', status: 'Complaint', initials: 'MP', color: Color(0xFF4B8DC5)),
  CustomerRecord(name: 'Kavita Joshi', id: 'KB2018', plan: '75 Mbps  ·  Internet + OTT', status: 'Active', initials: 'KJ', color: Color(0xFFBA8A36)),
  CustomerRecord(name: 'Harsh Solanki', id: 'KB2012', plan: '30 Mbps  ·  Broadband', status: 'Active', initials: 'HS', color: Color(0xFFAE6CC9)),
];

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final TextEditingController _search = TextEditingController();
  String _filter = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final records = _customerRecords.where((customer) {
      final matchesQuery = customer.name.toLowerCase().contains(query) ||
          customer.id.toLowerCase().contains(query) ||
          customer.plan.toLowerCase().contains(query);
      final matchesFilter = _filter == 'All' ||
          (_filter == 'Active' && customer.status == 'Active') ||
          (_filter == 'Due' && customer.status == 'Due') ||
          (_filter == 'Issues' && customer.status == 'Complaint');
      return matchesQuery && matchesFilter;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        const _PageHeading(
          eyebrow: 'CUSTOMER DIRECTORY',
          title: 'People first.',
          subtitle: 'Find a connection, understand its plan, see what needs care.',
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded, color: NexusPalette.violet),
            hintText: 'Search name, ID or plan',
            suffixIcon: Icon(Icons.tune_rounded, color: NexusPalette.muted),
          ),
        ),
        const SizedBox(height: 13),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: ['All', 'Active', 'Due', 'Issues'].map((filter) {
            final selected = _filter == filter;
            return ChoiceChip(
              label: Text(filter),
              selected: selected,
              onSelected: (_) => setState(() => _filter = filter),
              labelStyle: TextStyle(
                color: selected ? Colors.white : _ink(context),
                fontWeight: FontWeight.w800,
                fontSize: 10,
              ),
              selectedColor: NexusPalette.violet,
              backgroundColor: Theme.of(context).colorScheme.surface,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Text(
              'MATCHING CUSTOMERS',
              style: TextStyle(
                color: _ink(context),
                fontSize: 9,
                letterSpacing: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            Text(
              records.length.toString().padLeft(2, '0') + ' SHOWN',
              style: const TextStyle(
                color: NexusPalette.muted,
                fontSize: 8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (records.isEmpty)
          const _EmptyState(
            icon: Icons.person_search_rounded,
            title: 'No matching connection',
            message: 'Try another name, customer ID or status filter.',
          )
        else
          ...records.map(
            (record) => _CustomerListTile(
              record: record,
              onTap: () => _showCustomerDetails(context, record),
            ),
          ),
        const SizedBox(height: 8),
        const _SampleDataNote(),
      ],
    );
  }

  void _showCustomerDetails(BuildContext context, CustomerRecord record) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(record.name, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text(record.id + '  ·  ' + record.plan, style: const TextStyle(color: NexusPalette.muted, fontSize: 12)),
            const SizedBox(height: 16),
            const Text('Customer detail preview', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            const Text('This is sample information. Customer editing and account actions are not connected in this design-only build.', style: TextStyle(color: NexusPalette.muted, fontSize: 12, height: 1.5)),
          ],
        ),
      ),
    );
  }
}

class _CustomerListTile extends StatelessWidget {
  const _CustomerListTile({required this.record, required this.onTap});

  final CustomerRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = record.status == 'Active'
        ? const Color(0xFF168F7A)
        : record.status == 'Due'
            ? NexusPalette.coral
            : const Color(0xFFC18A21);
    final statusBackground = record.status == 'Active'
        ? NexusPalette.mint
        : record.status == 'Due'
            ? NexusPalette.peach
            : NexusPalette.butter;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: record.color.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(15),
                ),
                alignment: Alignment.center,
                child: Text(
                  record.initials,
                  style: TextStyle(color: record.color, fontWeight: FontWeight.w900, fontSize: 11),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.name, style: TextStyle(color: _ink(context), fontWeight: FontWeight.w900, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(record.id + '  ·  ' + record.plan, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: NexusPalette.muted, fontSize: 9)),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(color: statusBackground, borderRadius: BorderRadius.circular(30)),
                child: Text(record.status.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .4)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TeamPage extends StatelessWidget {
  const TeamPage({super.key, required this.admin});

  final bool admin;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        _PageHeading(
          eyebrow: admin ? 'PEOPLE & RESPONSIBILITIES' : 'YOUR WORKSPACE',
          title: admin ? 'The team behind it.' : 'Your day, clearly.',
          subtitle: admin
              ? 'A calm view of availability, assignments and field activity.'
              : 'Your shift, tasks and team updates in one place.',
        ),
        const SizedBox(height: 18),
        _TeamCapacityCard(admin: admin),
        const SizedBox(height: 23),
        const _SectionTitle(eyebrow: 'THE PEOPLE', title: 'Team directory', trailing: '4 PREVIEW PROFILES'),
        const SizedBox(height: 11),
        const _TeamMemberTile(
          name: 'Brajraj Rajput',
          role: 'Super Admin',
          status: 'Online',
          initials: 'BR',
          tint: NexusPalette.violet,
          statusColor: Color(0xFF168F7A),
        ),
        const _TeamMemberTile(
          name: 'Kunal Patel',
          role: 'Field Technician',
          status: 'On field',
          initials: 'KP',
          tint: Color(0xFF168F7A),
          statusColor: NexusPalette.violet,
        ),
        const _TeamMemberTile(
          name: 'Dhruv Shah',
          role: 'Support Executive',
          status: 'Available',
          initials: 'DS',
          tint: NexusPalette.coral,
          statusColor: Color(0xFF168F7A),
        ),
        const _TeamMemberTile(
          name: 'Rohit Parmar',
          role: 'Installation Team',
          status: 'On field',
          initials: 'RP',
          tint: Color(0xFF478DC7),
          statusColor: NexusPalette.violet,
        ),
        const SizedBox(height: 22),
        const _SectionTitle(eyebrow: 'IN MOTION', title: 'Work assignments', trailing: 'TODAY'),
        const SizedBox(height: 11),
        const _TaskLine(icon: Icons.router_rounded, title: 'Router replacement', subtitle: 'Kunal  ·  Naroda zone', time: '10:30 AM', color: NexusPalette.violet),
        const _TaskLine(icon: Icons.wifi_rounded, title: 'Connection inspection', subtitle: 'Dhruv  ·  Nikol zone', time: '12:15 PM', color: Color(0xFF168F7A)),
        const _TaskLine(icon: Icons.home_repair_service_rounded, title: 'New installation', subtitle: 'Waiting for assignment', time: 'TODAY', color: NexusPalette.coral),
        const SizedBox(height: 12),
        const _SampleDataNote(),
      ],
    );
  }
}

class _TeamCapacityCard extends StatelessWidget {
  const _TeamCapacityCard({required this.admin});

  final bool admin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: const Color(0xFF24203F),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TEAM CAPACITY', style: TextStyle(color: Colors.white60, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
                const SizedBox(height: 9),
                Text(
                  admin ? '12 of 14 on duty' : '4 tasks in your queue',
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -.5),
                ),
                const SizedBox(height: 5),
                const Text('Sample shift overview  ·  no live tracking', style: TextStyle(color: Colors.white60, fontSize: 9)),
                const SizedBox(height: 15),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: const LinearProgressIndicator(
                    value: .85,
                    minHeight: 6,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation(NexusPalette.cyan),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 15),
          SizedBox(
            width: 67,
            height: 67,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const CircularProgressIndicator(
                  value: .85,
                  strokeWidth: 6,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation(NexusPalette.lime),
                ),
                Text(
                  admin ? '85%' : '04',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamMemberTile extends StatelessWidget {
  const _TeamMemberTile({
    required this.name,
    required this.role,
    required this.status,
    required this.initials,
    required this.tint,
    required this.statusColor,
  });

  final String name;
  final String role;
  final String status;
  final String initials;
  final Color tint;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(color: tint.withValues(alpha: .13), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(initials, style: TextStyle(color: tint, fontSize: 11, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(color: _ink(context), fontSize: 12, fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text(role, style: const TextStyle(color: NexusPalette.muted, fontSize: 9)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor == const Color(0xFF168F7A) ? NexusPalette.mint : NexusPalette.lilac,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Text(status, style: TextStyle(color: statusColor, fontSize: 8, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _TaskLine extends StatelessWidget {
  const _TaskLine({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: _ink(context), fontSize: 11, fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(color: NexusPalette.muted, fontSize: 9)),
              ],
            ),
          ),
          Text(time, style: const TextStyle(color: NexusPalette.muted, fontSize: 8, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class OperationsPage extends StatelessWidget {
  const OperationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        const _PageHeading(
          eyebrow: 'SHIFT & SERVICE ACTIVITY',
          title: 'The day in motion.',
          subtitle: 'Attendance, field visits and service work at a glance.',
        ),
        const SizedBox(height: 18),
        const _ShiftOverview(),
        const SizedBox(height: 23),
        const _SectionTitle(eyebrow: 'TODAY AT A GLANCE', title: 'Attendance mix', trailing: 'SAMPLE'),
        const SizedBox(height: 11),
        const _AttendanceLegend(),
        const SizedBox(height: 23),
        const _SectionTitle(eyebrow: 'FOLLOW THE FLOW', title: 'Shift timeline', trailing: '16 DEC'),
        const SizedBox(height: 12),
        const _ShiftTimeline(),
        const SizedBox(height: 19),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: NexusPalette.lilac.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? .15 : .8),
            borderRadius: BorderRadius.circular(17),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.privacy_tip_outlined, color: NexusPalette.violet, size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Location is not accessed in this preview. In the real app, shift location must be transparent, consent-based and limited to the active shift.',
                  style: TextStyle(color: NexusPalette.muted, fontSize: 10, height: 1.45),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _SampleDataNote(),
      ],
    );
  }
}

class _ShiftOverview extends StatelessWidget {
  const _ShiftOverview();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF167D78), Color(0xFF28B5A0)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_rounded, color: Colors.white70, size: 15),
              const SizedBox(width: 7),
              Text(
                _weekday(DateTime.now().weekday).toUpperCase() + '  ·  ' + DateTime.now().day.toString() + ' ' + _month(DateTime.now().month).toUpperCase(),
                style: const TextStyle(color: Colors.white70, fontSize: 8, letterSpacing: 1, fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              const Icon(Icons.more_horiz_rounded, color: Colors.white),
            ],
          ),
          const SizedBox(height: 15),
          const Text('12 team members present', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.5)),
          const SizedBox(height: 4),
          const Text('2 on field  ·  2 awaiting check-in', style: TextStyle(color: Colors.white70, fontSize: 10)),
          const SizedBox(height: 18),
          Row(
            children: List.generate(
              14,
              (index) => Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(right: index == 13 ? 0 : 4),
                  decoration: BoxDecoration(
                    color: index < 12 ? NexusPalette.lime : Colors.white.withValues(alpha: .25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceLegend extends StatelessWidget {
  const _AttendanceLegend();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: _AttendanceCount(label: 'PRESENT', count: '12', color: Color(0xFF168F7A), background: NexusPalette.mint)),
        SizedBox(width: 8),
        Expanded(child: _AttendanceCount(label: 'ON FIELD', count: '02', color: NexusPalette.violet, background: NexusPalette.lilac)),
        SizedBox(width: 8),
        Expanded(child: _AttendanceCount(label: 'PENDING', count: '02', color: Color(0xFFC18A21), background: NexusPalette.butter)),
      ],
    );
  }
}

class _AttendanceCount extends StatelessWidget {
  const _AttendanceCount({
    required this.label,
    required this.count,
    required this.color,
    required this.background,
  });

  final String label;
  final String count;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 12, 8, 12),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(count, style: TextStyle(color: color, fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(label, style: TextStyle(color: color, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .5)),
          ),
        ],
      ),
    );
  }
}

class _ShiftTimeline extends StatelessWidget {
  const _ShiftTimeline();

  @override
  Widget build(BuildContext context) {
    const events = [
      ('Kunal Patel', 'Checked in  ·  Naroda zone', '08:04 AM', 'PRESENT', Color(0xFF168F7A), NexusPalette.mint),
      ('Dhruv Shah', 'Checked in  ·  Office', '08:16 AM', 'PRESENT', Color(0xFF168F7A), NexusPalette.mint),
      ('Rohit Parmar', 'Field visit started', '09:02 AM', 'ON FIELD', NexusPalette.violet, NexusPalette.lilac),
      ('Amit Desai', 'Awaiting check-in', '—', 'PENDING', Color(0xFFC18A21), NexusPalette.butter),
    ];
    return Column(
      children: events.asMap().entries.map((entry) {
        final event = entry.value;
        final last = entry.key == events.length - 1;
        return IntrinsicHeight(
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Column(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: event.$5, shape: BoxShape.circle),
                    ),
                    if (!last)
                      Expanded(
                        child: Container(
                          width: 1,
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(event.$1, style: TextStyle(color: _ink(context), fontSize: 11, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 3),
                            Text(event.$2, style: const TextStyle(color: NexusPalette.muted, fontSize: 9)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(event.$3, style: TextStyle(color: _ink(context), fontSize: 9, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                            decoration: BoxDecoration(color: event.$6, borderRadius: BorderRadius.circular(20)),
                            child: Text(event.$4, style: TextStyle(color: event.$5, fontSize: 6, fontWeight: FontWeight.w900)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class FinancePage extends StatelessWidget {
  const FinancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        const _PageHeading(
          eyebrow: 'MONEY & RECORDS',
          title: 'Keep it flowing.',
          subtitle: 'Collections, outstanding balances and recent payments.',
        ),
        const SizedBox(height: 18),
        const _FinanceHero(),
        const SizedBox(height: 14),
        const Row(
          children: [
            Expanded(child: _FinanceMiniMetric(label: 'RECEIVED', value: '₹ 3.2L', color: Color(0xFF168F7A), background: NexusPalette.mint)),
            SizedBox(width: 9),
            Expanded(child: _FinanceMiniMetric(label: 'OUTSTANDING', value: '₹ 62.4K', color: NexusPalette.coral, background: NexusPalette.peach)),
          ],
        ),
        const SizedBox(height: 24),
        const _SectionTitle(eyebrow: 'RECENT MOVEMENT', title: 'Transactions', trailing: 'THIS WEEK'),
        const SizedBox(height: 10),
        const _TransactionRow(name: 'Ravi Patel', detail: 'Monthly broadband plan  ·  Today, 11:42', amount: '₹ 649', paid: true, initials: 'RP'),
        const _TransactionRow(name: 'Nisha Shah', detail: 'Internet + IPTV  ·  Today, 10:18', amount: '₹ 899', paid: true, initials: 'NS'),
        const _TransactionRow(name: 'Amit Prajapati', detail: 'Monthly renewal  ·  Yesterday', amount: '₹ 549', paid: false, initials: 'AP'),
        const _TransactionRow(name: 'Mehul Parmar', detail: 'Installation charge  ·  Yesterday', amount: '₹ 1,200', paid: true, initials: 'MP'),
        const SizedBox(height: 22),
        const _SectionTitle(eyebrow: 'PAPERWORK', title: 'Finance tools', trailing: 'PREVIEW'),
        const SizedBox(height: 12),
        Row(
          children: [
            _FinanceTool(icon: Icons.receipt_long_rounded, label: 'New invoice', onTap: () => _showMessage(context, 'Invoice tool preview')),
            _FinanceTool(icon: Icons.add_card_rounded, label: 'Record payment', onTap: () => _showMessage(context, 'Payment entry preview')),
            _FinanceTool(icon: Icons.bar_chart_rounded, label: 'Reports', onTap: () => _showMessage(context, 'Reports preview')),
            _FinanceTool(icon: Icons.ios_share_rounded, label: 'Export', onTap: () => _showMessage(context, 'Export preview')),
          ],
        ),
        const SizedBox(height: 14),
        const _SampleDataNote(),
      ],
    );
  }
}

class _FinanceHero extends StatelessWidget {
  const _FinanceHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF282052), Color(0xFF5747B8)],
        ),
        borderRadius: BorderRadius.circular(23),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded, color: NexusPalette.lime, size: 16),
              SizedBox(width: 7),
              Text('COLLECTIONS THIS MONTH', style: TextStyle(color: Colors.white70, fontSize: 8, letterSpacing: 1.1, fontWeight: FontWeight.w900)),
              Spacer(),
              Icon(Icons.more_horiz_rounded, color: Colors.white70),
            ],
          ),
          const SizedBox(height: 13),
          const Text('₹ 3,84,650', style: TextStyle(color: Colors.white, fontSize: 31, letterSpacing: -1, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(Icons.trending_up_rounded, size: 14, color: NexusPalette.lime),
              const SizedBox(width: 5),
              const Text('8.6% compared with last month', style: TextStyle(color: NexusPalette.lime, fontSize: 9, fontWeight: FontWeight.w800)),
              const Spacer(),
              SizedBox(width: 65, height: 26, child: CustomPaint(painter: _SparklinePainter())),
            ],
          ),
        ],
      ),
    );
  }
}

class _FinanceMiniMetric extends StatelessWidget {
  const _FinanceMiniMetric({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
  });

  final String label;
  final String value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(17)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: color, fontSize: 7, letterSpacing: .8, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -.5)),
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.name,
    required this.detail,
    required this.amount,
    required this.paid,
    required this.initials,
  });

  final String name;
  final String detail;
  final String amount;
  final bool paid;
  final String initials;

  @override
  Widget build(BuildContext context) {
    final tint = paid ? const Color(0xFF168F7A) : NexusPalette.coral;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(color: NexusPalette.lilac, borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.center,
            child: Text(initials, style: const TextStyle(color: NexusPalette.violetDeep, fontWeight: FontWeight.w900, fontSize: 10)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(color: _ink(context), fontSize: 11, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: NexusPalette.muted, fontSize: 8)),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount, style: TextStyle(color: _ink(context), fontSize: 11, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(paid ? 'RECEIVED' : 'PENDING', style: TextStyle(color: tint, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .4)),
            ],
          ),
        ],
      ),
    );
  }
}

class _FinanceTool extends StatelessWidget {
  const _FinanceTool({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(color: NexusPalette.lilac, borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: NexusPalette.violet, size: 19),
              ),
              const SizedBox(height: 7),
              Text(label, textAlign: TextAlign.center, style: TextStyle(color: _ink(context), fontSize: 8, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow, style: const TextStyle(color: NexusPalette.muted, fontSize: 8, letterSpacing: 1.3, fontWeight: FontWeight.w900)),
        const SizedBox(height: 7),
        Text(title, style: TextStyle(color: _ink(context), fontSize: 25, letterSpacing: -.8, fontWeight: FontWeight.w900, height: 1.08)),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(color: NexusPalette.muted, fontSize: 10, height: 1.4)),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: NexusPalette.violet, size: 32),
          const SizedBox(height: 10),
          Text(title, style: TextStyle(color: _ink(context), fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: NexusPalette.muted, fontSize: 10)),
        ],
      ),
    );
  }
}

class _AssistantSheet extends StatefulWidget {
  const _AssistantSheet();

  @override
  State<_AssistantSheet> createState() => _AssistantSheetState();
}

class _AssistantSheetState extends State<_AssistantSheet> {
  final TextEditingController _controller = TextEditingController();
  final List<_ChatLine> _messages = [
    const _ChatLine(
      text: 'Hello! I’m the Nexus assistant preview. Ask about a management workflow or choose a starter prompt below.',
      fromAssistant: true,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send([String? preset]) {
    final value = (preset ?? _controller.text).trim();
    if (value.isEmpty) return;
    setState(() {
      _messages.add(_ChatLine(text: value, fromAssistant: false));
      _messages.add(_ChatLine(
        text: 'This preview can demonstrate the interface, but its AI service is not connected yet. In the finished app, this is where Nexus will guide admins through customers, attendance, collections and team operations.',
        fromAssistant: true,
      ));
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        height: MediaQuery.sizeOf(context).height * .78,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 17, 18, 13),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [NexusPalette.violet, NexusPalette.cyan]),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Nexus AI desk', style: TextStyle(color: _ink(context), fontSize: 15, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 3),
                        const Text('CONCEPT PREVIEW  ·  NOT CONNECTED', style: TextStyle(color: NexusPalette.muted, fontSize: 7, letterSpacing: .8, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
                ],
              ),
            ),
            Divider(height: 1, color: Theme.of(context).dividerColor),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(17),
                children: [
                  ..._messages.map((message) => _ChatBubble(message: message)),
                  const SizedBox(height: 12),
                  const Text('TRY ASKING', style: TextStyle(color: NexusPalette.muted, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      'Show pending payments',
                      'Explain attendance rules',
                      'Summarise open complaints',
                    ].map((prompt) => ActionChip(
                      label: Text(prompt, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700)),
                      onPressed: () => _send(prompt),
                      backgroundColor: NexusPalette.lilac,
                      side: BorderSide.none,
                    )).toList(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onSubmitted: (_) => _send(),
                      textInputAction: TextInputAction.send,
                      decoration: const InputDecoration(hintText: 'Ask about your workspace…'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    style: IconButton.styleFrom(backgroundColor: NexusPalette.violet, foregroundColor: Colors.white),
                    icon: const Icon(Icons.arrow_upward_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatLine {
  const _ChatLine({required this.text, required this.fromAssistant});

  final String text;
  final bool fromAssistant;
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final _ChatLine message;

  @override
  Widget build(BuildContext context) {
    final assistant = message.fromAssistant;
    return Align(
      alignment: assistant ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .78),
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: assistant
              ? (Theme.of(context).brightness == Brightness.dark ? const Color(0xFF29283B) : NexusPalette.lilac)
              : NexusPalette.violet,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(17),
            topRight: const Radius.circular(17),
            bottomLeft: Radius.circular(assistant ? 5 : 17),
            bottomRight: Radius.circular(assistant ? 17 : 5),
          ),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: assistant ? _ink(context) : Colors.white,
            fontSize: 10,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}

Color _ink(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? Colors.white : NexusPalette.ink;

String _weekday(int day) => const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ][day - 1];

String _month(int month) => const [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ][month - 1];

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
}

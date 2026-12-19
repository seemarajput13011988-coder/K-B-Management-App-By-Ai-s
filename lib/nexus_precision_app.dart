import 'package:flutter/material.dart';

import 'nexus_app.dart' show NexusFeature, NexusModulePage, nexusFeatures;

/// A new native visual system. This branch is a local design preview only.
abstract final class PrecisionPalette {
  static const ink = Color(0xFF17212B);
  static const graphite = Color(0xFF111A23);
  static const muted = Color(0xFF71808D);
  static const cobalt = Color(0xFF2457F4);
  static const aqua = Color(0xFF35C9C5);
  static const citrus = Color(0xFFD8F56B);
  static const coral = Color(0xFFFF704F);
  static const paper = Color(0xFFF4F5F1);
  static const line = Color(0xFFE1E5E1);
  static const paleBlue = Color(0xFFE7EEFF);
}

class NexusPrecisionApp extends StatefulWidget {
  const NexusPrecisionApp({super.key});
  @override
  State<NexusPrecisionApp> createState() => _NexusPrecisionAppState();
}

class _NexusPrecisionAppState extends State<NexusPrecisionApp> {
  ThemeMode _mode = ThemeMode.light;
  bool _entered = false;
  String _entryName = 'Brajraj';
  String _entryRole = 'admin';

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final surface = dark ? const Color(0xFF1A2732) : Colors.white;
    final foreground = dark ? const Color(0xFFF4F6F2) : PrecisionPalette.ink;
    final scheme = ColorScheme.fromSeed(
      seedColor: PrecisionPalette.cobalt,
      brightness: brightness,
    ).copyWith(
      primary: dark ? const Color(0xFF9CB2FF) : PrecisionPalette.cobalt,
      secondary: PrecisionPalette.aqua,
      tertiary: PrecisionPalette.coral,
      surface: surface,
      onSurface: foreground,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? const Color(0xFF101922) : PrecisionPalette.paper,
      dividerColor: dark ? const Color(0xFF31414D) : PrecisionPalette.line,
      splashFactory: InkSparkle.splashFactory,
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
        bodyColor: foreground,
        displayColor: foreground,
        fontFamily: 'sans-serif',
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: BorderSide(color: dark ? const Color(0xFF31414D) : PrecisionPalette.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF202F3B) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        hintStyle: const TextStyle(color: PrecisionPalette.muted, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: dark ? const Color(0xFF31414D) : PrecisionPalette.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: dark ? const Color(0xFF31414D) : PrecisionPalette.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: PrecisionPalette.cobalt, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PrecisionPalette.cobalt,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: .1),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'K&B Management Nexus',
    debugShowCheckedModeBanner: false,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    themeMode: _mode,
    home: _entered
        ? NexusPrecisionWorkspace(
            name: _entryName,
            role: _entryRole,
            onTheme: () => setState(() => _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark),
            onSignOut: () => setState(() => _entered = false),
          )
        : NexusPrecisionSignIn(
            onEnter: (name, role) => setState(() {
              _entryName = name;
              _entryRole = role;
              _entered = true;
            }),
          ),
  );
}

class NexusPrecisionSignIn extends StatefulWidget {
  const NexusPrecisionSignIn({super.key, required this.onEnter});
  final void Function(String name, String role) onEnter;
  @override
  State<NexusPrecisionSignIn> createState() => _NexusPrecisionSignInState();
}

class _NexusPrecisionSignInState extends State<NexusPrecisionSignIn> {
  final _account = TextEditingController(text: 'Brajraj');
  final _password = TextEditingController();
  String _role = 'admin';
  bool _showPassword = false;
  bool _remember = true;

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    super.dispose();
  }

  void _enter() {
    final name = _account.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your account name to preview the workspace.')),
      );
      return;
    }
    widget.onEnter(name, _role);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? Colors.white : PrecisionPalette.ink;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, bounds) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 15, 22, 25),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: bounds.maxHeight - 40),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _PrecisionBrand(),
                      const SizedBox(height: 27),
                      const _WelcomeSignal(),
                      const SizedBox(height: 25),
                      Text('Make work', style: TextStyle(
                        color: ink, fontSize: 39, height: .98,
                        letterSpacing: -2.1, fontWeight: FontWeight.w900,
                      )),
                      const Text('move.', style: TextStyle(
                        color: PrecisionPalette.cobalt, fontSize: 43,
                        height: 1.02, letterSpacing: -2.4, fontWeight: FontWeight.w900,
                      )),
                      const SizedBox(height: 8),
                      const Text(
                        'A clearer command space for K&B NET SERVICE.',
                        style: TextStyle(color: PrecisionPalette.muted, fontSize: 12.5),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 17, 16, 15),
                        decoration: BoxDecoration(
                          color: dark ? const Color(0xFF1A2732) : Colors.white,
                          borderRadius: BorderRadius.circular(19),
                          border: Border.all(color: dark ? const Color(0xFF31414D) : PrecisionPalette.line),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: dark ? .13 : .045),
                              blurRadius: 26, offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _MicroLabel('WORKSPACE ACCESS'),
                            const SizedBox(height: 10),
                            Row(children: [
                              Expanded(child: _RoleSegment(
                                title: 'Administrator', detail: 'Full workspace',
                                icon: Icons.admin_panel_settings_rounded,
                                selected: _role == 'admin',
                                onTap: () => setState(() => _role = 'admin'),
                              )),
                              const SizedBox(width: 9),
                              Expanded(child: _RoleSegment(
                                title: 'Staff member', detail: 'Daily operations',
                                icon: Icons.badge_outlined,
                                selected: _role == 'staff',
                                onTap: () => setState(() => _role = 'staff'),
                              )),
                            ]),
                            const SizedBox(height: 16),
                            const _MicroLabel('ACCOUNT NAME'),
                            const SizedBox(height: 7),
                            TextField(
                              controller: _account,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.person_outline_rounded),
                                hintText: 'Your K&B account name',
                              ),
                            ),
                            const SizedBox(height: 12),
                            const _MicroLabel('PASSWORD'),
                            const SizedBox(height: 7),
                            TextField(
                              controller: _password,
                              obscureText: !_showPassword,
                              onSubmitted: (_) => _enter(),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.lock_outline_rounded),
                                hintText: 'Preview only — no password required',
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _showPassword = !_showPassword),
                                  icon: Icon(_showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                                ),
                              ),
                            ),
                            Row(children: [
                              Checkbox(
                                value: _remember,
                                activeColor: PrecisionPalette.cobalt,
                                visualDensity: VisualDensity.compact,
                                onChanged: (value) => setState(() => _remember = value ?? false),
                              ),
                              const Expanded(child: Text(
                                'Remember this device',
                                style: TextStyle(color: PrecisionPalette.muted, fontSize: 10),
                              )),
                              const Text('DESIGN PREVIEW', style: TextStyle(
                                color: PrecisionPalette.muted, fontSize: 8,
                                fontWeight: FontWeight.w900, letterSpacing: .7,
                              )),
                            ]),
                            const SizedBox(height: 7),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: _enter,
                                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                                label: const Text('Enter workspace'),
                              ),
                            ),
                            const SizedBox(height: 11),
                            const Text(
                              'Local visual preview only. This screen does not authenticate a live K&B account or access business data.',
                              style: TextStyle(color: PrecisionPalette.muted, fontSize: 9, height: 1.45),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 17),
                      const Center(child: Text(
                        'K&B NET SERVICE  ·  © 2026',
                        style: TextStyle(
                          color: PrecisionPalette.muted, fontSize: 8,
                          fontWeight: FontWeight.w800, letterSpacing: 1.1,
                        ),
                      )),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NexusPrecisionWorkspace extends StatefulWidget {
  const NexusPrecisionWorkspace({
    super.key, required this.name, required this.role,
    required this.onTheme, required this.onSignOut,
  });
  final String name;
  final String role;
  final VoidCallback onTheme;
  final VoidCallback onSignOut;

  @override
  State<NexusPrecisionWorkspace> createState() => _NexusPrecisionWorkspaceState();
}

class _NexusPrecisionWorkspaceState extends State<NexusPrecisionWorkspace> {
  String _page = 'home';
  bool get _admin => widget.role == 'admin';

  List<_PrecisionNavItem> get _navItems => _admin
      ? const [
          _PrecisionNavItem('Home', Icons.dashboard_outlined, 'home'),
          _PrecisionNavItem('Customers', Icons.people_alt_outlined, 'customers'),
          _PrecisionNavItem('Team', Icons.groups_outlined, 'staff'),
          _PrecisionNavItem('Finance', Icons.account_balance_wallet_outlined, 'payments'),
          _PrecisionNavItem('More', Icons.grid_view_rounded, 'more'),
        ]
      : const [
          _PrecisionNavItem('Home', Icons.dashboard_outlined, 'home'),
          _PrecisionNavItem('My work', Icons.task_alt_outlined, 'tasks'),
          _PrecisionNavItem('Attendance', Icons.calendar_month_outlined, 'attendance'),
          _PrecisionNavItem('Messages', Icons.forum_outlined, 'messages'),
          _PrecisionNavItem('More', Icons.grid_view_rounded, 'more'),
        ];

  void _go(String id) => setState(() => _page = id);

  void _openSearch() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _PrecisionSearchSheet(
        role: widget.role,
        onChoose: (id) {
          Navigator.pop(sheetContext);
          _go(id);
        },
      ),
    );
  }

  Widget _currentPage() {
    if (_page == 'home') {
      return NexusPrecisionDashboard(
        key: const ValueKey('precision-dashboard'),
        name: widget.name,
        onNavigate: _go,
      );
    }
    if (_page == 'more') {
      return NexusPrecisionFeatureIndex(
        key: const ValueKey('precision-feature-index'),
        role: widget.role,
        name: widget.name,
        onSelect: _go,
        onTheme: widget.onTheme,
        onSignOut: widget.onSignOut,
      );
    }
    return NexusModulePage(
      key: ValueKey(_page),
      page: _page,
      role: widget.role,
      onMenu: () => _go('more'),
      onNavigate: _go,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(children: [
        _PrecisionTopBar(
          name: widget.name, role: widget.role,
          onSearch: _openSearch,
          onNotifications: () => _go('notifications'),
          onTheme: widget.onTheme,
        ),
        Expanded(child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 290),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(.018, .012), end: Offset.zero).animate(animation),
              child: child,
            ),
          ),
          child: _currentPage(),
        )),
      ]),
    ),
    bottomNavigationBar: _PrecisionBottomNav(
      items: _navItems,
      selected: _navItems.any((item) => item.destination == _page) ? _page : 'more',
      onSelect: _go,
    ),
  );
}

class NexusPrecisionDashboard extends StatelessWidget {
  const NexusPrecisionDashboard({super.key, required this.name, required this.onNavigate});
  final String name;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final firstName = name.trim().split(RegExp(r'\s+')).first;
    final greeting = now.hour < 12 ? 'Good morning' : now.hour < 17 ? 'Good afternoon' : 'Good evening';
    const weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    final date = weekdays[now.weekday - 1] + '  /  ' + now.day.toString() + ' ' +
        months[now.month - 1] + ' ' + now.year.toString();

    return ListView(
      key: const PageStorageKey('precision-home'),
      padding: const EdgeInsets.fromLTRB(19, 15, 19, 28),
      children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(date, style: const TextStyle(
              color: PrecisionPalette.muted, fontSize: 8,
              fontWeight: FontWeight.w900, letterSpacing: 1.1,
            )),
            const SizedBox(height: 7),
            Text('$greeting, $firstName', style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 25, height: 1.05, fontWeight: FontWeight.w900,
              letterSpacing: -1.05,
            )),
            const SizedBox(height: 4),
            const Text('Your business, clearly in view.',
              style: TextStyle(color: PrecisionPalette.muted, fontSize: 11)),
          ])),
          Container(
            width: 43, height: 43,
            decoration: BoxDecoration(
              color: PrecisionPalette.cobalt,
              borderRadius: BorderRadius.circular(13),
              boxShadow: const [BoxShadow(
                color: Color(0x242457F4), blurRadius: 14, offset: Offset(0, 6),
              )],
            ),
            alignment: Alignment.center,
            child: Text(_initials(firstName), style: const TextStyle(
              color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900,
            )),
          ),
        ]),
        const SizedBox(height: 18),
        const _NetworkCommandPanel(),
        const SizedBox(height: 22),
        const _PrecisionSectionTitle(title: 'Business at a glance', eyebrow: 'TODAY / SNAPSHOT'),
        const SizedBox(height: 10),
        const _PrecisionMetricStrip(),
        const SizedBox(height: 22),
        Row(children: [
          const Expanded(child: _PrecisionSectionTitle(title: 'Quick commands', eyebrow: 'COMMON ACTIONS')),
          TextButton(
            onPressed: () => onNavigate('more'),
            child: const Text('ALL TOOLS  ↗', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .5)),
          ),
        ]),
        const SizedBox(height: 3),
        _PrecisionActionRail(
          onCustomers: () => onNavigate('customers'),
          onTasks: () => onNavigate('tasks'),
          onPayments: () => onNavigate('payments'),
        ),
        const SizedBox(height: 23),
        Row(children: [
          const Expanded(child: _PrecisionSectionTitle(title: 'Needs your attention', eyebrow: 'PRIORITY QUEUE')),
          TextButton(
            onPressed: () => onNavigate('complaints'),
            child: const Text('OPEN QUEUE  ↗', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .5)),
          ),
        ]),
        const SizedBox(height: 5),
        _PrecisionAttentionRow(
          index: '01', title: 'Renewals awaiting follow-up',
          detail: 'Payment reminders · customer accounts', count: '12',
          tone: PrecisionPalette.coral, onTap: () => onNavigate('subscriptions'),
        ),
        _PrecisionAttentionRow(
          index: '02', title: 'Service issue needs review',
          detail: 'Open complaint · priority follow-up', count: '01',
          tone: PrecisionPalette.cobalt, onTap: () => onNavigate('complaints'),
        ),
        _PrecisionAttentionRow(
          index: '03', title: 'Attendance review pending',
          detail: 'A check-in is awaiting administrator review', count: '01',
          tone: PrecisionPalette.aqua, onTap: () => onNavigate('attendance'),
        ),
        const SizedBox(height: 22),
        const _PrecisionCollectionPanel(),
        const SizedBox(height: 20),
        const _PrecisionSectionTitle(title: 'Team on the move', eyebrow: 'PEOPLE / FIELD STATUS'),
        const SizedBox(height: 10),
        _PrecisionTeamPanel(onTap: () => onNavigate('staff')),
        const SizedBox(height: 18),
        _PrecisionAiPanel(onTap: () => onNavigate('assistant')),
        const SizedBox(height: 22),
        const Center(child: Text('K&B NET SERVICE  ·  © 2026', style: TextStyle(
          color: PrecisionPalette.muted, fontSize: 8,
          fontWeight: FontWeight.w800, letterSpacing: 1,
        ))),
      ],
    );
  }
}

class _NetworkCommandPanel extends StatelessWidget {
  const _NetworkCommandPanel();

  @override
  Widget build(BuildContext context) => Container(
    height: 220,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: PrecisionPalette.graphite,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFF293744)),
      boxShadow: const [BoxShadow(
        color: Color(0x1B111A23), blurRadius: 22, offset: Offset(0, 11),
      )],
    ),
    child: Stack(children: [
      const Positioned.fill(child: CustomPaint(painter: _SignalArchitecturePainter())),
      Positioned(left: 17, top: 16, child: Row(children: [
        Container(width: 7, height: 7, decoration: const BoxDecoration(
          color: PrecisionPalette.citrus, shape: BoxShape.circle,
        )),
        const SizedBox(width: 7),
        const Text('NEXUS  /  NETWORK STATUS', style: TextStyle(
          color: Colors.white70, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1.25,
        )),
      ])),
      const Positioned(left: 17, top: 47, child: Text('1,172', style: TextStyle(
        color: Colors.white, fontSize: 43, height: .98,
        fontWeight: FontWeight.w900, letterSpacing: -2.4,
      ))),
      const Positioned(left: 19, top: 94, child: Text('ACTIVE CONNECTIONS', style: TextStyle(
        color: PrecisionPalette.citrus, fontSize: 7,
        fontWeight: FontWeight.w900, letterSpacing: 1.05,
      ))),
      Positioned(right: 17, top: 54, child: Container(
        width: 90,
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 11),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .075),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: .13)),
        ),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('93.2%', style: TextStyle(
            color: PrecisionPalette.citrus, fontSize: 22, height: 1,
            fontWeight: FontWeight.w900, letterSpacing: -1,
          )),
          SizedBox(height: 5),
          Text('SERVICE HEALTH', style: TextStyle(
            color: Colors.white70, fontSize: 6,
            fontWeight: FontWeight.w900, letterSpacing: .55,
          )),
          SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(4)),
            child: LinearProgressIndicator(
              value: .932, minHeight: 4,
              backgroundColor: Color(0xFF3A4650),
              valueColor: AlwaysStoppedAnimation(PrecisionPalette.citrus),
            ),
          ),
        ]),
      )),
      Positioned(left: 17, right: 17, bottom: 15, child: Row(children: [
        const Icon(Icons.wifi_tethering_rounded, color: PrecisionPalette.aqua, size: 14),
        const SizedBox(width: 6),
        const Expanded(child: Text(
          'Service stable  ·  6 team members on duty',
          maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700),
        )),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(color: PrecisionPalette.citrus, borderRadius: BorderRadius.circular(7)),
          child: const Text('VIEW', style: TextStyle(
            color: PrecisionPalette.graphite, fontSize: 7,
            fontWeight: FontWeight.w900, letterSpacing: .6,
          )),
        ),
      ])),
    ]),
  );
}

class _SignalArchitecturePainter extends CustomPainter {
  const _SignalArchitecturePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFF8FA7BE).withValues(alpha: .20)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final cyan = Paint()..color = PrecisionPalette.aqua.withValues(alpha: .72);
    final lime = Paint()..color = PrecisionPalette.citrus;
    final path = Path()
      ..moveTo(size.width * .53, 0)
      ..lineTo(size.width * .68, size.height * .20)
      ..lineTo(size.width * .93, size.height * .09)
      ..moveTo(size.width * .61, size.height * .12)
      ..lineTo(size.width * .77, size.height * .38)
      ..lineTo(size.width, size.height * .29)
      ..moveTo(size.width * .68, size.height * .20)
      ..lineTo(size.width * .55, size.height * .47)
      ..lineTo(size.width * .82, size.height * .62)
      ..lineTo(size.width, size.height * .55)
      ..moveTo(size.width * .55, size.height * .47)
      ..lineTo(size.width * .36, size.height * .64)
      ..lineTo(size.width * .68, size.height * .82)
      ..lineTo(size.width, size.height * .77)
      ..moveTo(size.width * .36, size.height * .64)
      ..lineTo(size.width * .51, size.height);
    canvas.drawPath(path, line);
    for (final point in <Offset>[
      Offset(size.width * .68, size.height * .20),
      Offset(size.width * .77, size.height * .38),
      Offset(size.width * .55, size.height * .47),
      Offset(size.width * .82, size.height * .62),
      Offset(size.width * .36, size.height * .64),
      Offset(size.width * .68, size.height * .82),
    ]) {
      canvas.drawCircle(point, 3.1, cyan);
    }
    canvas.drawCircle(Offset(size.width * .82, size.height * .62), 5, lime);
    final edge = Paint()..color = Colors.white.withValues(alpha: .07)..strokeWidth = 1;
    canvas.drawLine(Offset(size.width * .55, 0), Offset(size.width, size.height * .42), edge);
  }

  @override
  bool shouldRepaint(covariant _SignalArchitecturePainter oldDelegate) => false;
}

class _PrecisionMetricStrip extends StatelessWidget {
  const _PrecisionMetricStrip();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Theme.of(context).dividerColor),
    ),
    child: Row(children: [
      const Expanded(child: _PrecisionMetric(value: '1,284', label: 'CUSTOMERS', note: '+18 this month')),
      Container(width: 1, height: 43, color: Theme.of(context).dividerColor),
      const Expanded(child: _PrecisionMetric(value: '₹18.4k', label: 'COLLECTED', note: 'Today · sample')),
      Container(width: 1, height: 43, color: Theme.of(context).dividerColor),
      const Expanded(child: _PrecisionMetric(value: '06', label: 'ON DUTY', note: '1 review pending')),
    ]),
  );
}

class _PrecisionMetric extends StatelessWidget {
  const _PrecisionMetric({required this.value, required this.label, required this.note});
  final String value, label, note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(value, style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: -.9,
        )),
      ),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(
        color: PrecisionPalette.muted, fontSize: 6.5,
        fontWeight: FontWeight.w900, letterSpacing: .8,
      )),
      const SizedBox(height: 3),
      Text(note, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: PrecisionPalette.muted, fontSize: 6.5)),
    ]),
  );
}

class _PrecisionSectionTitle extends StatelessWidget {
  const _PrecisionSectionTitle({required this.title, required this.eyebrow});
  final String title, eyebrow;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(eyebrow, style: const TextStyle(
        color: PrecisionPalette.muted, fontSize: 7,
        fontWeight: FontWeight.w900, letterSpacing: 1.1,
      )),
      const SizedBox(height: 4),
      Text(title, style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: -.45,
      )),
    ],
  );
}

class _PrecisionActionRail extends StatelessWidget {
  const _PrecisionActionRail({required this.onCustomers, required this.onTasks, required this.onPayments});
  final VoidCallback onCustomers, onTasks, onPayments;

  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: _PrecisionAction(icon: Icons.person_add_alt_1_rounded, label: 'New customer', onTap: onCustomers)),
    const SizedBox(width: 7),
    Expanded(child: _PrecisionAction(icon: Icons.assignment_add, label: 'Assign work', onTap: onTasks)),
    const SizedBox(width: 7),
    Expanded(child: _PrecisionAction(icon: Icons.receipt_long_rounded, label: 'New invoice', onTap: onPayments)),
  ]);
}

class _PrecisionAction extends StatelessWidget {
  const _PrecisionAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 71,
        padding: const EdgeInsets.fromLTRB(9, 10, 6, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: PrecisionPalette.cobalt, size: 19),
          const Spacer(),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 8, fontWeight: FontWeight.w800,
          )),
        ]),
      ),
    ),
  );
}

class _PrecisionAttentionRow extends StatelessWidget {
  const _PrecisionAttentionRow({
    required this.index, required this.title, required this.detail,
    required this.count, required this.tone, required this.onTap,
  });
  final String index, title, detail, count;
  final Color tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
        ),
        child: Row(children: [
          SizedBox(width: 29, child: Text(index, style: const TextStyle(
            color: PrecisionPalette.muted, fontSize: 8,
            fontWeight: FontWeight.w900, letterSpacing: .5,
          ))),
          Container(width: 3, height: 34, decoration: BoxDecoration(
            color: tone, borderRadius: BorderRadius.circular(4),
          )),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 10, fontWeight: FontWeight.w900,
            )),
            const SizedBox(height: 3),
            Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: PrecisionPalette.muted, fontSize: 7.5)),
          ])),
          const SizedBox(width: 7),
          Text(count, style: TextStyle(
            color: tone, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: -.5,
          )),
          const SizedBox(width: 5),
          const Icon(Icons.arrow_forward_ios_rounded, size: 11, color: PrecisionPalette.muted),
        ]),
      ),
    ),
  );
}

class _PrecisionCollectionPanel extends StatelessWidget {
  const _PrecisionCollectionPanel();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(15, 15, 15, 13),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: Theme.of(context).dividerColor),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(child: _PrecisionSectionTitle(
          title: 'Collections movement', eyebrow: 'FINANCE / LAST 6 MONTHS',
        )),
        const Text('₹1.24L', style: TextStyle(
          color: PrecisionPalette.cobalt, fontSize: 19,
          fontWeight: FontWeight.w900, letterSpacing: -.9,
        )),
      ]),
      const SizedBox(height: 12),
      const SizedBox(height: 98, width: double.infinity,
        child: CustomPaint(painter: _CollectionBarsPainter())),
      const SizedBox(height: 6),
      const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _ChartMonth('JUL'), _ChartMonth('AUG'), _ChartMonth('SEP'),
        _ChartMonth('OCT'), _ChartMonth('NOV'), _ChartMonth('DEC'),
      ]),
    ]),
  );
}

class _ChartMonth extends StatelessWidget {
  const _ChartMonth(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Text(value, style: const TextStyle(
    color: PrecisionPalette.muted, fontSize: 6.5,
    fontWeight: FontWeight.w900, letterSpacing: .5,
  ));
}

class _CollectionBarsPainter extends CustomPainter {
  const _CollectionBarsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const values = [0.43, 0.58, 0.48, 0.73, 0.66, 0.92];
    const previous = [0.32, 0.41, 0.38, 0.52, 0.46, 0.62];
    final baseY = size.height - 5;
    final gap = size.width / 6;
    final grid = Paint()..color = const Color(0xFFB9C2C4).withValues(alpha: .35)..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = 12.0 + i * 34;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final oldPaint = Paint()..color = const Color(0xFFB9C6D1).withValues(alpha: .6);
    final nowPaint = Paint()..color = PrecisionPalette.cobalt;
    for (var i = 0; i < values.length; i++) {
      final x = gap * i + gap * .20;
      final oldHeight = (baseY - 12) * previous[i];
      final newHeight = (baseY - 12) * values[i];
      canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(x, baseY - oldHeight, gap * .20, oldHeight),
        const Radius.circular(3),
      ), oldPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(x + gap * .23, baseY - newHeight, gap * .34, newHeight),
        const Radius.circular(3),
      ), nowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CollectionBarsPainter oldDelegate) => false;
}

class _PrecisionTeamPanel extends StatelessWidget {
  const _PrecisionTeamPanel({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.fromLTRB(13, 13, 12, 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(children: [
          const _TeamInitials(initials: 'KP', tone: PrecisionPalette.cobalt),
          const SizedBox(width: 6),
          const _TeamInitials(initials: 'DS', tone: PrecisionPalette.aqua),
          const SizedBox(width: 6),
          const _TeamInitials(initials: 'RP', tone: PrecisionPalette.coral),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('6 members on duty', style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 10, fontWeight: FontWeight.w900,
            )),
            const SizedBox(height: 3),
            const Text('3 in field  ·  2 in office  ·  1 review',
              style: TextStyle(color: PrecisionPalette.muted, fontSize: 7.5)),
          ])),
          const Icon(Icons.arrow_forward_ios_rounded, color: PrecisionPalette.muted, size: 12),
        ]),
      ),
    ),
  );
}

class _TeamInitials extends StatelessWidget {
  const _TeamInitials({required this.initials, required this.tone});
  final String initials;
  final Color tone;
  @override
  Widget build(BuildContext context) => Container(
    width: 34, height: 34,
    decoration: BoxDecoration(
      color: tone.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: tone.withValues(alpha: .32)),
    ),
    alignment: Alignment.center,
    child: Text(initials, style: TextStyle(color: tone, fontSize: 9, fontWeight: FontWeight.w900)),
  );
}

class _PrecisionAiPanel extends StatelessWidget {
  const _PrecisionAiPanel({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: PrecisionPalette.citrus,
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 14, 13, 14),
        child: Row(children: [
          Container(
            width: 37, height: 37,
            decoration: BoxDecoration(color: PrecisionPalette.graphite, borderRadius: BorderRadius.circular(11)),
            child: const Icon(Icons.auto_awesome_rounded, color: PrecisionPalette.citrus, size: 19),
          ),
          const SizedBox(width: 11),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('NEXUS INTELLIGENCE', style: TextStyle(
              color: PrecisionPalette.graphite, fontSize: 6.5,
              fontWeight: FontWeight.w900, letterSpacing: 1,
            )),
            SizedBox(height: 4),
            Text('Make the next move clearer.', style: TextStyle(
              color: PrecisionPalette.graphite, fontSize: 12,
              fontWeight: FontWeight.w900, letterSpacing: -.25,
            )),
            SizedBox(height: 3),
            Text('Operational guidance, one conversation away.',
              style: TextStyle(color: Color(0xFF59633B), fontSize: 7.5)),
          ])),
          const Icon(Icons.arrow_outward_rounded, color: PrecisionPalette.graphite, size: 18),
        ]),
      ),
    ),
  );
}

class NexusPrecisionFeatureIndex extends StatefulWidget {
  const NexusPrecisionFeatureIndex({
    super.key, required this.role, required this.name,
    required this.onSelect, required this.onTheme, required this.onSignOut,
  });
  final String role, name;
  final ValueChanged<String> onSelect;
  final VoidCallback onTheme, onSignOut;

  @override
  State<NexusPrecisionFeatureIndex> createState() => _NexusPrecisionFeatureIndexState();
}

class _NexusPrecisionFeatureIndexState extends State<NexusPrecisionFeatureIndex> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final features = nexusFeatures
        .where((item) => widget.role == 'admin' || !item.adminOnly)
        .where((item) => (item.title + ' ' + item.group).toLowerCase().contains(_query.toLowerCase()))
        .toList();
    final groups = features.map((item) => item.group).toSet().toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(19, 15, 19, 25),
      children: [
        const _PrecisionSectionTitle(title: 'Everything, connected.', eyebrow: 'NEXUS / TOOL DIRECTORY'),
        const SizedBox(height: 6),
        const Text('A clean route to every part of your workspace.',
          style: TextStyle(color: PrecisionPalette.muted, fontSize: 10)),
        const SizedBox(height: 15),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded),
            hintText: 'Find a feature or workflow…',
          ),
        ),
        const SizedBox(height: 17),
        for (final group in groups) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6, top: 5),
            child: Text(group, style: const TextStyle(
              color: PrecisionPalette.muted, fontSize: 7,
              fontWeight: FontWeight.w900, letterSpacing: 1.1,
            )),
          ),
          for (final feature in features.where((item) => item.group == group))
            _PrecisionFeatureRow(feature: feature, onTap: () => widget.onSelect(feature.id)),
          const SizedBox(height: 13),
        ],
        const SizedBox(height: 5),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.palette_outlined, color: PrecisionPalette.cobalt),
          title: const Text('Appearance', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
          subtitle: const Text('Switch light or dark workspace', style: TextStyle(fontSize: 8, color: PrecisionPalette.muted)),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12),
          onTap: widget.onTheme,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.logout_rounded, color: PrecisionPalette.coral),
          title: const Text('Sign out', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
          subtitle: Text(widget.name, style: const TextStyle(fontSize: 8, color: PrecisionPalette.muted)),
          onTap: widget.onSignOut,
        ),
        const SizedBox(height: 8),
        const Center(child: Text('K&B NET SERVICE  ·  © 2026', style: TextStyle(
          color: PrecisionPalette.muted, fontSize: 8,
          fontWeight: FontWeight.w800, letterSpacing: 1,
        ))),
      ],
    );
  }
}

class _PrecisionFeatureRow extends StatelessWidget {
  const _PrecisionFeatureRow({required this.feature, required this.onTap});
  final NexusFeature feature;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
        ),
        child: Row(children: [
          Container(
            width: 31, height: 31,
            decoration: BoxDecoration(color: PrecisionPalette.paleBlue, borderRadius: BorderRadius.circular(9)),
            child: Icon(feature.icon, color: PrecisionPalette.cobalt, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(feature.title, style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 10, fontWeight: FontWeight.w800,
          ))),
          const Icon(Icons.arrow_forward_ios_rounded, color: PrecisionPalette.muted, size: 11),
        ]),
      ),
    ),
  );
}

class _PrecisionSearchSheet extends StatefulWidget {
  const _PrecisionSearchSheet({required this.role, required this.onChoose});
  final String role;
  final ValueChanged<String> onChoose;
  @override
  State<_PrecisionSearchSheet> createState() => _PrecisionSearchSheetState();
}

class _PrecisionSearchSheetState extends State<_PrecisionSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final matches = nexusFeatures
        .where((item) => widget.role == 'admin' || !item.adminOnly)
        .where((item) => item.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return Container(
      height: MediaQuery.sizeOf(context).height * .78,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(children: [
        Container(
          width: 38, height: 4,
          margin: const EdgeInsets.only(top: 9, bottom: 14),
          decoration: BoxDecoration(
            color: dark ? Colors.white24 : const Color(0xFFD5DAD8),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
          child: Row(children: [
            const Expanded(child: Text('Search Nexus', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 17),
          child: TextField(
            autofocus: true,
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Customers, payments, attendance…',
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
          itemCount: matches.length,
          itemBuilder: (context, index) => _PrecisionFeatureRow(
            feature: matches[index],
            onTap: () => widget.onChoose(matches[index].id),
          ),
        )),
      ]),
    );
  }
}

class _PrecisionTopBar extends StatelessWidget {
  const _PrecisionTopBar({
    required this.name, required this.role, required this.onSearch,
    required this.onNotifications, required this.onTheme,
  });
  final String name, role;
  final VoidCallback onSearch, onNotifications, onTheme;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 8, 13, 9),
      child: Row(children: [
        const _PrecisionMark(size: 38),
        const SizedBox(width: 9),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('K&B  /  NEXUS', style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .8,
          )),
          const SizedBox(height: 2),
          Row(children: [
            Container(width: 5, height: 5, decoration: const BoxDecoration(
              color: PrecisionPalette.aqua, shape: BoxShape.circle,
            )),
            const SizedBox(width: 5),
            Text(role == 'admin' ? 'MANAGEMENT OFFICE' : 'FIELD WORKSPACE',
              style: const TextStyle(
                color: PrecisionPalette.muted, fontSize: 6.5,
                fontWeight: FontWeight.w900, letterSpacing: .8,
              )),
          ]),
        ])),
        _TopCommandButton(icon: Icons.search_rounded, onTap: onSearch),
        const SizedBox(width: 5),
        _TopCommandButton(
          icon: dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          onTap: onTheme,
        ),
        const SizedBox(width: 5),
        _TopCommandButton(icon: Icons.notifications_none_rounded, onTap: onNotifications),
      ]),
    );
  }
}

class _TopCommandButton extends StatelessWidget {
  const _TopCommandButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 34, height: 34,
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Icon(icon, size: 16, color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
    ),
  );
}

class _PrecisionBrand extends StatelessWidget {
  const _PrecisionBrand();
  @override
  Widget build(BuildContext context) => Row(children: [
    const _PrecisionMark(size: 43),
    const SizedBox(width: 10),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('K&B  /  NEXUS', style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface, fontSize: 13,
        fontWeight: FontWeight.w900, letterSpacing: .8,
      )),
      const SizedBox(height: 3),
      const Text('MANAGEMENT SYSTEM', style: TextStyle(
        color: PrecisionPalette.muted, fontSize: 7,
        fontWeight: FontWeight.w900, letterSpacing: 1.15,
      )),
    ]),
  ]);
}

class _PrecisionMark extends StatelessWidget {
  const _PrecisionMark({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      color: PrecisionPalette.graphite,
      borderRadius: BorderRadius.circular(size * .27),
      border: Border.all(color: const Color(0xFF34424C)),
      boxShadow: const [BoxShadow(
        color: Color(0x1A111A23), blurRadius: 10, offset: Offset(0, 4),
      )],
    ),
    child: CustomPaint(painter: _PrecisionMarkPainter()),
  );
}

class _PrecisionMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .085
      ..strokeCap = StrokeCap.square;
    final path = Path()
      ..moveTo(size.width * .24, size.height * .72)
      ..lineTo(size.width * .24, size.height * .29)
      ..lineTo(size.width * .48, size.height * .50)
      ..lineTo(size.width * .76, size.height * .23);
    canvas.drawPath(path, stroke);
    final cross = Paint()
      ..color = PrecisionPalette.aqua
      ..strokeWidth = size.width * .075
      ..strokeCap = StrokeCap.square;
    canvas.drawLine(
      Offset(size.width * .50, size.height * .76),
      Offset(size.width * .76, size.height * .76),
      cross,
    );
    canvas.drawCircle(
      Offset(size.width * .76, size.height * .23),
      size.width * .06,
      Paint()..color = PrecisionPalette.citrus,
    );
  }

  @override
  bool shouldRepaint(covariant _PrecisionMarkPainter oldDelegate) => false;
}

class _WelcomeSignal extends StatelessWidget {
  const _WelcomeSignal();
  @override
  Widget build(BuildContext context) => Container(
    height: 125,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: PrecisionPalette.graphite,
      borderRadius: BorderRadius.circular(19),
    ),
    child: Stack(children: [
      const Positioned.fill(child: CustomPaint(painter: _WelcomeSignalPainter())),
      const Positioned(left: 16, top: 17, child: Text('CONNECTED OPERATIONS', style: TextStyle(
        color: PrecisionPalette.citrus, fontSize: 7,
        fontWeight: FontWeight.w900, letterSpacing: 1.5,
      ))),
      const Positioned(left: 16, top: 42, child: Text('One system.\nEvery connection.', style: TextStyle(
        color: Colors.white, fontSize: 21, height: 1.03,
        fontWeight: FontWeight.w900, letterSpacing: -.7,
      ))),
      Positioned(
        right: 19, bottom: 17,
        child: Icon(Icons.hub_rounded, color: PrecisionPalette.aqua.withValues(alpha: .9), size: 28),
      ),
    ]),
  );
}

class _WelcomeSignalPainter extends CustomPainter {
  const _WelcomeSignalPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      final path = Path()
        ..moveTo(size.width * (.57 + i * .06), -8)
        ..lineTo(size.width * (.77 + i * .045), size.height * .44)
        ..lineTo(size.width * (.59 + i * .08), size.height + 8);
      canvas.drawPath(path, paint);
    }
    canvas.drawCircle(
      Offset(size.width * .77, size.height * .44),
      3.4,
      Paint()..color = PrecisionPalette.citrus,
    );
  }

  @override
  bool shouldRepaint(covariant _WelcomeSignalPainter oldDelegate) => false;
}

class _RoleSegment extends StatelessWidget {
  const _RoleSegment({
    required this.title, required this.detail, required this.icon,
    required this.selected, required this.onTap,
  });
  final String title, detail;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? PrecisionPalette.cobalt.withValues(alpha: .08) : Theme.of(context).scaffoldBackgroundColor,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? PrecisionPalette.cobalt : Theme.of(context).dividerColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          Icon(icon, color: selected ? PrecisionPalette.cobalt : PrecisionPalette.muted, size: 19),
          const SizedBox(width: 7),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 8, fontWeight: FontWeight.w900,
            )),
            const SizedBox(height: 3),
            Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: PrecisionPalette.muted, fontSize: 6.5)),
          ])),
        ]),
      ),
    ),
  );
}

class _MicroLabel extends StatelessWidget {
  const _MicroLabel(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Text(value, style: const TextStyle(
    color: PrecisionPalette.muted, fontSize: 7,
    fontWeight: FontWeight.w900, letterSpacing: .95,
  ));
}

class _PrecisionNavItem {
  const _PrecisionNavItem(this.label, this.icon, this.destination);
  final String label, destination;
  final IconData icon;
}

class _PrecisionBottomNav extends StatelessWidget {
  const _PrecisionBottomNav({required this.items, required this.selected, required this.onSelect});
  final List<_PrecisionNavItem> items;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(7, 7, 7, 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(children: [
        for (final item in items)
          Expanded(child: _PrecisionNavButton(
            item: item,
            selected: selected == item.destination,
            onTap: () => onSelect(item.destination),
          )),
      ]),
    ),
  );
}

class _PrecisionNavButton extends StatelessWidget {
  const _PrecisionNavButton({required this.item, required this.selected, required this.onTap});
  final _PrecisionNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(11),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 1),
      decoration: BoxDecoration(
        color: selected ? PrecisionPalette.graphite : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(item.icon, size: 18, color: selected ? PrecisionPalette.citrus : PrecisionPalette.muted),
        const SizedBox(height: 3),
        Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(
          color: selected ? Colors.white : PrecisionPalette.muted,
          fontSize: 7, fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
        )),
      ]),
    ),
  );
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
  if (parts.isEmpty) return 'KB';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
}

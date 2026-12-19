import 'package:flutter/material.dart';

abstract final class NexusStyle {
  // Precision luxury: graphite, electric cobalt, citrus, aqua and warm porcelain.
  // "violet" remains as a legacy token name for existing widgets, but is now cobalt.
  static const ink = Color(0xFF17212B);
  static const muted = Color(0xFF71808D);
  static const violet = Color(0xFF2457F4);
  static const blue = Color(0xFF3D7BFF);
  static const coral = Color(0xFFFF704F);
  static const lime = Color(0xFFD8F56B);
  static const teal = Color(0xFF35C9C5);
  static const canvas = Color(0xFFF4F5F1);
  static const navy = Color(0xFF111A23);
  static const night = Color(0xFF101922);
  static const nightSurface = Color(0xFF1A2732);
  static const lavender = Color(0xFFE7EEFF);
  static const mint = Color(0xFFDDF4ED);
  static const peach = Color(0xFFFFE8E0);
  static const sky = Color(0xFFE8F1FF);
}

class NexusApp extends StatefulWidget {
  const NexusApp({super.key});
  @override
  State<NexusApp> createState() => _NexusAppState();
}

class _NexusAppState extends State<NexusApp> {
  ThemeMode mode = ThemeMode.light;

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final surface = dark ? NexusStyle.nightSurface : Colors.white;
    final scheme = ColorScheme.fromSeed(seedColor: NexusStyle.violet, brightness: brightness)
        .copyWith(primary: NexusStyle.violet, onPrimary: Colors.white, secondary: NexusStyle.teal, tertiary: NexusStyle.coral, surface: surface, onSurface: dark ? const Color(0xFFF4F6F2) : NexusStyle.ink);
    final line = dark ? const Color(0xFF31414D) : const Color(0xFFE1E5E1);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? NexusStyle.night : NexusStyle.canvas,
      dividerColor: line,
      splashFactory: InkSparkle.splashFactory,
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
        bodyColor: dark ? const Color(0xFFF4F6F2) : NexusStyle.ink,
        displayColor: dark ? const Color(0xFFF4F6F2) : NexusStyle.ink,
        fontFamily: 'sans-serif',
      ),
      cardTheme: CardThemeData(color: surface, elevation: 0, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: line))),
      navigationBarTheme: NavigationBarThemeData(
        height: 70, backgroundColor: surface,
        indicatorColor: dark ? NexusStyle.violet.withValues(alpha: .25) : NexusStyle.lavender,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(fontSize: 10, fontWeight: states.contains(WidgetState.selected) ? FontWeight.w900 : FontWeight.w600)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF202F3B) : const Color(0xFFFAFBF8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: const TextStyle(color: NexusStyle.muted, fontSize: 12),
        prefixIconColor: NexusStyle.violet,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: NexusStyle.violet, width: 1.6)),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: NexusStyle.violet, foregroundColor: Colors.white, minimumSize: const Size(48, 50), elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
      )),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF34314D) : NexusStyle.ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }



  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'K&B Management Nexus',
    debugShowCheckedModeBanner: false,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    themeMode: mode,
    home: NexusRoot(onTheme: () => setState(() => mode = mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark)),
  );
}

class NexusRoot extends StatefulWidget {
  const NexusRoot({super.key, required this.onTheme});
  final VoidCallback onTheme;
  @override
  State<NexusRoot> createState() => _NexusRootState();
}

class _NexusRootState extends State<NexusRoot> {
  bool entered = false;
  String accountName = 'Brajraj';
  String role = 'admin';

  void _enter(String name, String selectedRole) => setState(() {
    accountName = name;
    role = selectedRole;
    entered = true;
  });

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 360),
    switchInCurve: Curves.easeOutCubic,
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, .025), end: Offset.zero).animate(animation),
        child: child,
      ),
    ),
    child: entered
      ? NexusWorkspace(
          key: const ValueKey('nexus-workspace'),
          name: accountName,
          role: role,
          onTheme: widget.onTheme,
          onSignOut: () => setState(() => entered = false),
        )
      : NexusSignIn(key: const ValueKey('nexus-sign-in'), onEnter: _enter),
  );
}

class NexusSignIn extends StatefulWidget {
  const NexusSignIn({super.key, required this.onEnter});
  final void Function(String, String) onEnter;
  @override
  State<NexusSignIn> createState() => _NexusSignInState();
}

class _NexusSignInState extends State<NexusSignIn> {
  final user = TextEditingController(text: 'Brajraj');
  final password = TextEditingController();
  String role = 'admin';
  bool visible = false;
  bool remember = true;

  @override
  void dispose() { user.dispose(); password.dispose(); super.dispose(); }

  void _enter() {
    final name = user.text.trim();
    if (name.isEmpty) { _toast(context, 'Enter your preview account name.'); return; }
    widget.onEnter(name, role);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = _ink(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(21, 15, 21, 22),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 37),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const NexusMark(size: 46),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('K&B MANAGEMENT NEXUS', style: TextStyle(color: foreground, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: .55)),
                  const SizedBox(height: 3),
                  const Text('ONE WORKSPACE · EVERY CONNECTION', style: TextStyle(color: NexusStyle.muted, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(color: dark ? const Color(0xFF302A4D) : NexusStyle.lavender, borderRadius: BorderRadius.circular(30)),
                  child: const Row(children: [
                    Icon(Icons.circle, color: NexusStyle.teal, size: 7),
                    SizedBox(width: 5),
                    Text('DESIGN LAB', style: TextStyle(color: NexusStyle.violet, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .5)),
                  ]),
                ),
              ]),
              const SizedBox(height: 22),
              const _LoginVisual(),
              const SizedBox(height: 23),
              Text('Your operation,', style: TextStyle(color: foreground, fontSize: 31, height: 1.0, letterSpacing: -1.6, fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              const Text('in sync.', style: TextStyle(color: NexusStyle.violet, fontSize: 34, height: 1.0, letterSpacing: -1.7, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('A smarter command space for K&B NET SERVICE.', style: TextStyle(color: NexusStyle.muted, fontSize: 11.5)),
              const SizedBox(height: 19),
              Container(
                padding: const EdgeInsets.fromLTRB(15, 16, 15, 13),
                decoration: BoxDecoration(
                  color: dark ? NexusStyle.nightSurface : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: dark ? const Color(0xFF31414D) : const Color(0xFFE1E5E1)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? .12 : .045), blurRadius: 24, offset: const Offset(0, 10))],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const _FieldCaption('CHOOSE YOUR WORKSPACE ROLE'),
                  const SizedBox(height: 9),
                  Row(children: [
                    _RoleChoice(title: 'Administrator', detail: 'Full workspace', icon: Icons.shield_rounded, selected: role == 'admin', onTap: () => setState(() => role = 'admin')),
                    const SizedBox(width: 9),
                    _RoleChoice(title: 'Staff member', detail: 'Daily operations', icon: Icons.badge_rounded, selected: role == 'staff', onTap: () => setState(() => role = 'staff')),
                  ]),
                  const SizedBox(height: 16),
                  const _FieldCaption('ACCOUNT NAME'),
                  const SizedBox(height: 7),
                  TextField(controller: user, textInputAction: TextInputAction.next, decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline_rounded), hintText: 'Your K&B account name')),
                  const SizedBox(height: 13),
                  const _FieldCaption('PASSWORD'),
                  const SizedBox(height: 7),
                  TextField(
                    controller: password,
                    obscureText: !visible,
                    onSubmitted: (_) => _enter(),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      hintText: 'Preview only — no password required',
                      suffixIcon: IconButton(onPressed: () => setState(() => visible = !visible), icon: Icon(visible ? Icons.visibility_off_rounded : Icons.visibility_rounded)),
                    ),
                  ),
                  Row(children: [
                    Checkbox(value: remember, activeColor: NexusStyle.violet, visualDensity: VisualDensity.compact, onChanged: (value) => setState(() => remember = value ?? false)),
                    const Expanded(child: Text('Remember this device', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: NexusStyle.muted, fontSize: 9))),
                    TextButton(
                      style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 3)),
                      onPressed: () => _toast(context, 'Account recovery will be connected after design approval.'),
                      child: const Text('Account help', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800)),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  SizedBox(width: double.infinity, height: 53, child: FilledButton(
                    key: const ValueKey('enter-workspace'),
                    onPressed: _enter,
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('Enter workspace', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                      SizedBox(width: 9),
                      Icon(Icons.arrow_forward_rounded, size: 17),
                    ]),
                  )),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: dark ? const Color(0xFF2B2940) : const Color(0xFFF2F0FF), borderRadius: BorderRadius.circular(14)),
                    child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.info_outline_rounded, color: NexusStyle.violet, size: 15),
                      SizedBox(width: 8),
                      Expanded(child: Text('DESIGN PREVIEW ONLY · Sample records are used. This screen does not authenticate a real account or connect to live services.', style: TextStyle(color: NexusStyle.muted, fontSize: 8, height: 1.45, fontWeight: FontWeight.w700))),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              const Center(child: Text('K&B NET SERVICE  ·  © 2026', style: TextStyle(color: NexusStyle.muted, fontSize: 8, letterSpacing: 1.1, fontWeight: FontWeight.w800))),
            ]),
          ),
        )),
      ),
    );
  }
}

class _LoginVisual extends StatelessWidget {
  const _LoginVisual();
  @override
  Widget build(BuildContext context) => Container(
    height: 164,
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(25),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF211A42), Color(0xFF5944C8), Color(0xFFDB617D)]),
      boxShadow: [BoxShadow(color: NexusStyle.violet.withValues(alpha: .22), blurRadius: 25, offset: const Offset(0, 12))],
    ),
    child: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _OrbitPainter())),
      const Positioned(left: 18, top: 17, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('K&B / OPERATIONS NETWORK', style: TextStyle(color: Color(0xFFFFD78F), fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1.35)),
        SizedBox(height: 9),
        Text('People. Plans.\nPossibilities.', style: TextStyle(color: Colors.white, fontSize: 24, height: 1.0, letterSpacing: -1.1, fontWeight: FontWeight.w900)),
        SizedBox(height: 8),
        Text('ONE CONNECTED BUSINESS, BEAUTIFULLY ORGANISED.', style: TextStyle(color: Colors.white70, fontSize: 6.2, letterSpacing: .6, fontWeight: FontWeight.w800)),
      ])),
      Positioned(right: 15, bottom: 14, child: Container(
        width: 66, height: 66,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .10), border: Border.all(color: Colors.white.withValues(alpha: .35), width: 1.2)),
        child: const Center(child: NexusMark(size: 38)),
      )),
      Positioned(right: 16, top: 14, child: Text('N° 01  /  K&B', style: TextStyle(color: Colors.white.withValues(alpha: .65), fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .8))),
    ]),
  );
}

class _OrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()..color = Colors.white.withValues(alpha: .16)..style = PaintingStyle.stroke;
    for (var i = 0; i < 4; i++) {
      canvas.drawOval(Rect.fromCenter(center: Offset(size.width * .78, size.height * .52), width: 95.0 + i * 28, height: 45.0 + i * 21), stroke);
    }
    for (final p in [Offset(size.width * .68, size.height * .29), Offset(size.width * .88, size.height * .73), Offset(size.width * .96, size.height * .35)]) {
      canvas.drawCircle(p, 3.2, Paint()..color = NexusStyle.lime);
    }
  }
  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) => false;
}

class _FieldCaption extends StatelessWidget {
  const _FieldCaption(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Text(value, style: const TextStyle(color: NexusStyle.muted, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.35));
}

class _RoleChoice extends StatelessWidget {
  const _RoleChoice({required this.title, required this.detail, required this.icon, required this.selected, required this.onTap});
  final String title, detail;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: selected ? NexusStyle.violet.withValues(alpha: .09) : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: selected ? NexusStyle.violet : Theme.of(context).dividerColor, width: selected ? 1.5 : 1)),
          child: Row(children: [
            Icon(icon, color: selected ? NexusStyle.violet : NexusStyle.muted, size: 18),
            const SizedBox(width: 7),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: selected ? NexusStyle.violet : _ink(context), fontSize: 8.5, fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: NexusStyle.muted, fontSize: 6.5)),
            ])),
            if (selected) const Icon(Icons.check_circle_rounded, color: NexusStyle.violet, size: 14),
          ]),
        ),
      ),
    ),
  );
}

class NexusMark extends StatelessWidget {
  const NexusMark({super.key, this.size = 42});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF33246E), NexusStyle.violet, NexusStyle.coral]),
      borderRadius: BorderRadius.circular(size * .31),
      border: Border.all(color: Colors.white.withValues(alpha: .42), width: 1),
      boxShadow: [BoxShadow(color: NexusStyle.violet.withValues(alpha: .24), blurRadius: size * .30, offset: Offset(0, size * .10))],
    ),
    child: CustomPaint(painter: _MarkPainter()),
  );
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = size.width * .065..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width * .23, size.height * .33)
      ..cubicTo(size.width * .32, size.height * .17, size.width * .66, size.height * .18, size.width * .76, size.height * .35)
      ..cubicTo(size.width * .85, size.height * .54, size.width * .57, size.height * .58, size.width * .36, size.height * .75)
      ..cubicTo(size.width * .25, size.height * .84, size.width * .18, size.height * .73, size.width * .29, size.height * .61)
      ..cubicTo(size.width * .4, size.height * .49, size.width * .64, size.height * .52, size.width * .77, size.height * .69);
    canvas.drawPath(path, p);
    canvas.drawCircle(Offset(size.width * .77, size.height * .69), size.width * .055, Paint()..color = NexusStyle.lime);
  }
  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) => false;
}

class NexusFeature {
  const NexusFeature(this.id, this.title, this.group, this.icon, {this.adminOnly = false});
  final String id, title, group;
  final IconData icon;
  final bool adminOnly;
}

const nexusFeatures = <NexusFeature>[
  NexusFeature('customers', 'Customers', 'CUSTOMER & SERVICE', Icons.people_alt_rounded),
  NexusFeature('complaints', 'Complaints', 'CUSTOMER & SERVICE', Icons.support_agent_rounded),
  NexusFeature('installations', 'Installations', 'CUSTOMER & SERVICE', Icons.home_repair_service_rounded),
  NexusFeature('visits', 'Field visits', 'CUSTOMER & SERVICE', Icons.route_rounded),
  NexusFeature('staff', 'Staff & admins', 'PEOPLE & WORK', Icons.groups_rounded, adminOnly: true),
  NexusFeature('attendance', 'Attendance & shifts', 'PEOPLE & WORK', Icons.calendar_month_rounded),
  NexusFeature('portal', 'Customer Portal Control', 'CUSTOMER PORTAL', Icons.web_rounded, adminOnly: true),
  NexusFeature('requests', 'Connection requests', 'CUSTOMER PORTAL', Icons.swap_horiz_rounded, adminOnly: true),
  NexusFeature('bookings', 'Bookings', 'CUSTOMER PORTAL', Icons.event_available_rounded, adminOnly: true),
  NexusFeature('appointments', 'Appointments', 'CUSTOMER PORTAL', Icons.event_note_rounded, adminOnly: true),
  NexusFeature('reviews', 'Customer reviews', 'CUSTOMER PORTAL', Icons.star_rounded, adminOnly: true),
  NexusFeature('offers', 'Offers & portal content', 'CUSTOMER PORTAL', Icons.campaign_rounded, adminOnly: true),
  NexusFeature('support', 'Support centre & FAQs', 'CUSTOMER PORTAL', Icons.help_center_rounded),
  NexusFeature('tasks', 'Tasks & assignments', 'PEOPLE & WORK', Icons.task_alt_rounded),
  NexusFeature('messages', 'Messages & groups', 'PEOPLE & WORK', Icons.forum_rounded),
  NexusFeature('plans', 'Plans & pricing', 'BUSINESS & FINANCE', Icons.wifi_rounded, adminOnly: true),
  NexusFeature('payments', 'Payments & collections', 'BUSINESS & FINANCE', Icons.currency_rupee_rounded),
  NexusFeature('subscriptions', 'Subscriptions', 'BUSINESS & FINANCE', Icons.autorenew_rounded),
  NexusFeature('invoices', 'Invoices', 'BUSINESS & FINANCE', Icons.receipt_long_rounded, adminOnly: true),
  NexusFeature('expenses', 'Expenses & reports', 'BUSINESS & FINANCE', Icons.query_stats_rounded, adminOnly: true),
  NexusFeature('inventory', 'Inventory', 'OPERATIONS', Icons.inventory_2_rounded, adminOnly: true),
  NexusFeature('calendar', 'Calendar', 'OPERATIONS', Icons.event_note_rounded),
  NexusFeature('announcements', 'Announcements', 'OPERATIONS', Icons.campaign_rounded),
  NexusFeature('notifications', 'Notifications', 'SYSTEM', Icons.notifications_rounded),
  NexusFeature('audit', 'Activity & audit', 'SYSTEM', Icons.history_rounded, adminOnly: true),
  NexusFeature('data', 'Data centre', 'SYSTEM', Icons.account_tree_rounded, adminOnly: true),
  NexusFeature('assistant', 'Nexus AI assistant', 'SMART TOOLS', Icons.auto_awesome_rounded),
  NexusFeature('settings', 'Settings', 'SMART TOOLS', Icons.settings_rounded),
];

class NexusWorkspace extends StatefulWidget {
  const NexusWorkspace({super.key, required this.name, required this.role, required this.onTheme, required this.onSignOut});
  final String name, role;
  final VoidCallback onTheme, onSignOut;
  @override
  State<NexusWorkspace> createState() => _NexusWorkspaceState();
}

class _NexusWorkspaceState extends State<NexusWorkspace> {
  String page = 'home';
  bool get admin => widget.role == 'admin';

  void _select(String id) => setState(() => page = id);

  void _openMenu() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _FeatureMenu(
      role: widget.role, name: widget.name, selected: page,
      onSelect: (id) { Navigator.pop(sheetContext); _select(id); },
      onSignOut: () { Navigator.pop(sheetContext); widget.onSignOut(); },
    ),
  );

  void _openSearch() => showModalBottomSheet<void>(
    context: context, isScrollControlled: true, useSafeArea: true, backgroundColor: Colors.transparent,
    builder: (sheetContext) => _GlobalSearch(role: widget.role, onSelect: (id) { Navigator.pop(sheetContext); _select(id); }),
  );

  @override
  Widget build(BuildContext context) {
    const navItems = ['home', 'customers', 'tasks', 'payments'];
    final navIndex = navItems.indexOf(page);
    return Scaffold(
      body: SafeArea(bottom: false, child: Column(children: [
        _NexusTopBar(name: widget.name, role: widget.role, onSearch: _openSearch, onNotifications: () => _select('notifications'), onTheme: widget.onTheme),
        Expanded(child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(position: Tween<Offset>(begin: const Offset(.025, .012), end: Offset.zero).animate(animation), child: child),
          ),
          child: page == 'home'
            ? NexusDashboard(key: const ValueKey('home'), name: widget.name, onNavigate: _select, onMenu: _openMenu, onAssistant: () => _select('assistant'))
            : NexusModulePage(key: ValueKey(page), page: page, role: widget.role, onMenu: _openMenu, onNavigate: _select),
        )),
      ])),
      bottomNavigationBar: _NexusBottomNavigation(
        selected: page,
        onTap: (index) { if (index == 4) { _openMenu(); } else { _select(navItems[index]); } },
        activeIndex: navIndex < 0 ? 4 : navIndex,
      ),
    );
  }
}

class _NexusTopBar extends StatelessWidget {
  const _NexusTopBar({required this.name, required this.role, required this.onSearch, required this.onNotifications, required this.onTheme});
  final String name, role;
  final VoidCallback onSearch, onNotifications, onTheme;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 8, 15, 9),
      child: Row(children: [
        const NexusMark(size: 39),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('K&B NEXUS', style: TextStyle(color: _ink(context), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .9)),
          const SizedBox(height: 2),
          Row(children: [
            Container(width: 6, height: 6, decoration: const BoxDecoration(color: NexusStyle.teal, shape: BoxShape.circle)),
            const SizedBox(width: 5),
            Text(role == 'admin' ? 'MANAGEMENT OFFICE' : 'FIELD WORKSPACE', style: const TextStyle(color: NexusStyle.muted, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .75)),
          ]),
        ])),
        _TopAction(icon: Icons.search_rounded, tooltip: 'Search records', onTap: onSearch),
        const SizedBox(width: 5),
        _TopAction(icon: dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, tooltip: 'Switch appearance', onTap: onTheme),
        const SizedBox(width: 5),
        _TopAction(icon: Icons.notifications_none_rounded, tooltip: 'Notifications', onTap: onNotifications),
      ]),
    );
  }
}

class _TopAction extends StatelessWidget {
  const _TopAction({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
    width: 35, height: 35,
    decoration: BoxDecoration(
      color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF202F3B) : Colors.white,
      borderRadius: BorderRadius.circular(13), border: Border.all(color: Theme.of(context).dividerColor),
    ),
    child: IconButton(tooltip: tooltip, onPressed: onTap, padding: EdgeInsets.zero, icon: Icon(icon, size: 17, color: _ink(context))),
  );
}

class _NexusBottomNavigation extends StatelessWidget {
  const _NexusBottomNavigation({required this.selected, required this.onTap, required this.activeIndex});
  final String selected;
  final ValueChanged<int> onTap;
  final int activeIndex;
  static const items = <({String label, IconData icon, IconData active})>[
    (label: 'Home', icon: Icons.home_outlined, active: Icons.home_rounded),
    (label: 'Customers', icon: Icons.people_alt_outlined, active: Icons.people_alt_rounded),
    (label: 'Work', icon: Icons.checklist_rounded, active: Icons.task_alt_rounded),
    (label: 'Finance', icon: Icons.account_balance_wallet_outlined, active: Icons.account_balance_wallet_rounded),
    (label: 'More', icon: Icons.apps_outlined, active: Icons.apps_rounded),
  ];
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(top: false, child: Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 9),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF242139) : const Color(0xFF211D3B),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: .10)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? .28 : .13), blurRadius: 22, offset: const Offset(0, 8))],
      ),
      child: Row(children: [
        for (var i = 0; i < items.length; i++)
          Expanded(child: _BottomNavItem(label: items[i].label, icon: activeIndex == i ? items[i].active : items[i].icon, selected: activeIndex == i, onTap: () => onTap(i))),
      ]),
    ));
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({required this.label, required this.icon, required this.selected, required this.onTap});
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(18), onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
      decoration: BoxDecoration(color: selected ? Colors.white.withValues(alpha: .13) : Colors.transparent, borderRadius: BorderRadius.circular(17)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          width: 32, height: 29,
          decoration: BoxDecoration(gradient: selected ? const LinearGradient(colors: [NexusStyle.violet, Color(0xFFAD73FF)]) : null, borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, color: selected ? Colors.white : Colors.white70, size: 17),
        ),
        const SizedBox(height: 3),
        Text(label, maxLines: 1, style: TextStyle(color: selected ? Colors.white : Colors.white60, fontSize: 7.2, fontWeight: selected ? FontWeight.w900 : FontWeight.w600)),
      ]),
    ),
  );
}

class NexusDashboard extends StatelessWidget {
  const NexusDashboard({super.key, required this.name, required this.onNavigate, required this.onMenu, required this.onAssistant});
  final String name;
  final ValueChanged<String> onNavigate;
  final VoidCallback onMenu, onAssistant;
  @override
  Widget build(BuildContext context) {
    final firstName = name.trim().split(RegExp(r'\s+')).first;
    final now = DateTime.now();
    final greeting = now.hour < 12 ? 'Good morning' : now.hour < 17 ? 'Good afternoon' : 'Good evening';
    final day = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'][now.weekday - 1];
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    return ListView(
      key: const PageStorageKey('nexus-dashboard'),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$day, ${now.day} ${months[now.month - 1]}  /  AHMEDABAD', style: const TextStyle(color: NexusStyle.muted, fontSize: 7.4, fontWeight: FontWeight.w900, letterSpacing: .9)),
            const SizedBox(height: 7),
            Text('$greeting, $firstName', style: TextStyle(color: _ink(context), fontSize: 22, height: 1.05, fontWeight: FontWeight.w900, letterSpacing: -.8)),
            const SizedBox(height: 4),
            const Text('Here is your business at a glance.', style: TextStyle(color: NexusStyle.muted, fontSize: 10)),
          ])),
          InkWell(
            key: const ValueKey('dashboard-profile'), onTap: onMenu, borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 47, height: 47,
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [NexusStyle.violet, NexusStyle.coral]),
                borderRadius: BorderRadius.circular(17),
                boxShadow: [BoxShadow(color: NexusStyle.violet.withValues(alpha: .22), blurRadius: 14, offset: const Offset(0, 6))],
              ),
              alignment: Alignment.center,
              child: Text(_initials(firstName), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
            ),
          ),
        ]),
        const SizedBox(height: 18),
        _PulseHero(onTap: () => onNavigate('data')),
        const SizedBox(height: 20),
        const _PulseSectionHeading(title: 'Business pulse', detail: 'TODAY'),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _PulseStat(value: '1,284', label: 'Customers', trend: '+18 this month', icon: Icons.people_alt_rounded, tone: NexusStyle.violet)),
          const SizedBox(width: 9),
          Expanded(child: _PulseStat(value: '₹18.4k', label: 'Collected', trend: 'Today · demo', icon: Icons.currency_rupee_rounded, tone: NexusStyle.coral)),
          const SizedBox(width: 9),
          Expanded(child: _PulseStat(value: '06', label: 'On duty', trend: '1 review pending', icon: Icons.groups_rounded, tone: NexusStyle.teal)),
        ]),
        const SizedBox(height: 22),
        Row(children: [
          const Expanded(child: _PulseSectionHeading(title: 'Quick actions', detail: 'SHORTCUTS')),
          TextButton(onPressed: onMenu, child: const Text('All tools  ›', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900))),
        ]),
        const SizedBox(height: 7),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            _PulseQuickAction(title: 'Customer', subtitle: 'Add / search', icon: Icons.person_add_alt_1_rounded, tone: NexusStyle.violet, onTap: () => onNavigate('customers')),
            _PulseQuickAction(title: 'Team', subtitle: 'Staff & shifts', icon: Icons.groups_rounded, tone: NexusStyle.teal, onTap: () => onNavigate('staff')),
            _PulseQuickAction(title: 'Invoice', subtitle: 'Billing', icon: Icons.receipt_long_rounded, tone: NexusStyle.coral, onTap: () => onNavigate('invoices')),
            _PulseQuickAction(title: 'AI assistant', subtitle: 'Get help', icon: Icons.auto_awesome_rounded, tone: const Color(0xFFCB75D8), onTap: onAssistant),
            _PulseQuickAction(title: 'Complaints', subtitle: 'Service desk', icon: Icons.support_agent_rounded, tone: NexusStyle.blue, onTap: () => onNavigate('complaints')),
          ]),
        ),
        const SizedBox(height: 22),
        Row(children: [
          const Expanded(child: _PulseSectionHeading(title: 'Needs attention', detail: 'ACTION QUEUE')),
          TextButton(onPressed: () => onNavigate('tasks'), child: const Text('Open queue  ›', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900))),
        ]),
        const SizedBox(height: 8),
        _PulseAttentionTile(number: '01', label: 'PAYMENT FOLLOW-UP', title: 'Amit Prajapati', detail: 'KB-2037  ·  Renewal overdue', value: '₹549', tone: NexusStyle.coral, onTap: () => onNavigate('payments')),
        const SizedBox(height: 8),
        _PulseAttentionTile(number: '02', label: 'OPEN SERVICE TICKET', title: 'Mehul Parmar', detail: 'KB-2029  ·  Speed fluctuation', value: 'HIGH', tone: NexusStyle.violet, onTap: () => onNavigate('complaints')),
        const SizedBox(height: 8),
        _PulseAttentionTile(number: '03', label: 'UPCOMING VISIT', title: 'Harsh Solanki', detail: 'Installation  ·  Odhav', value: '10:00', tone: NexusStyle.teal, onTap: () => onNavigate('installations')),
        const SizedBox(height: 21),
        const _PulseSectionHeading(title: 'Team in motion', detail: 'FIELD & OFFICE'),
        const SizedBox(height: 9),
        _PulseTeamPanel(onTap: () => onNavigate('attendance')),
        const SizedBox(height: 21),
        const _PulseSectionHeading(title: 'Collection rhythm', detail: 'THIS WEEK'),
        const SizedBox(height: 9),
        _PulseRevenuePanel(onTap: () => onNavigate('payments')),
        const SizedBox(height: 20),
        _PulseAssistantBanner(onTap: onAssistant),
        const SizedBox(height: 14),
        const _PreviewDisclaimer(),
        const SizedBox(height: 8),
        Center(child: Text('K&B NET SERVICE  /  © 2026', style: TextStyle(color: NexusStyle.muted.withValues(alpha: .8), fontSize: 7, fontWeight: FontWeight.w800, letterSpacing: 1))),
      ],
    );
  }
}

class _PulseSectionHeading extends StatelessWidget {
  const _PulseSectionHeading({required this.title, required this.detail});
  final String title, detail;
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
    Expanded(child: Text(title, style: TextStyle(color: _ink(context), fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: -.35))),
    Text(detail, style: const TextStyle(color: NexusStyle.muted, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .9)),
  ]);
}

class _PulseHero extends StatelessWidget {
  const _PulseHero({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap, borderRadius: BorderRadius.circular(27),
    child: Container(
      height: 205, clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF211A43), Color(0xFF5843C4), Color(0xFF8D55B9)]),
        boxShadow: [BoxShadow(color: NexusStyle.violet.withValues(alpha: .24), blurRadius: 24, offset: const Offset(0, 12))],
      ),
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _PulseHeroPainter())),
        Positioned(left: 17, top: 17, child: Row(children: [
          Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFF8EF0E7), shape: BoxShape.circle)),
          const SizedBox(width: 6),
          const Text('NETWORK OVERVIEW', style: TextStyle(color: Colors.white70, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1.25)),
        ])),
        const Positioned(left: 17, top: 48, child: Text('1,172', style: TextStyle(color: Colors.white, fontSize: 43, height: 1, letterSpacing: -2.1, fontWeight: FontWeight.w900))),
        const Positioned(left: 19, top: 96, child: Text('ACTIVE CONNECTIONS', style: TextStyle(color: Color(0xFFFFD28B), fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1))),
        Positioned(left: 18, right: 18, bottom: 16, child: Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .13), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white.withValues(alpha: .18))),
            child: const Row(children: [
              Icon(Icons.wifi_rounded, color: Color(0xFF8EF0E7), size: 12),
              SizedBox(width: 5),
              Text('Service stable', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800)),
            ]),
          ),
          const Spacer(),
          const Text('VIEW NETWORK', style: TextStyle(color: Colors.white70, fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: .7)),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_outward_rounded, color: Colors.white, size: 13),
        ])),
        Positioned(right: 16, top: 41, child: SizedBox(
          width: 92, height: 92,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: .913), duration: const Duration(milliseconds: 1200), curve: Curves.easeOutCubic,
            builder: (context, progress, child) => Stack(alignment: Alignment.center, children: [
              SizedBox.expand(child: CircularProgressIndicator(value: progress, strokeWidth: 7, strokeCap: StrokeCap.round, backgroundColor: Colors.white.withValues(alpha: .16), valueColor: const AlwaysStoppedAnimation(Color(0xFFFFD28B)))),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${(progress * 100).round()}%', style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: -.8)),
                const Text('ONLINE', style: TextStyle(color: Colors.white70, fontSize: 6, fontWeight: FontWeight.w900, letterSpacing: .8)),
              ]),
            ]),
          ),
        )),
      ]),
    ),
  );
}

class _PulseHeroPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final faint = Paint()..color = Colors.white.withValues(alpha: .10)..style = PaintingStyle.stroke..strokeWidth = 1;
    for (var i = 0; i < 4; i++) { canvas.drawCircle(Offset(size.width * .86, size.height * .46), 45.0 + i * 19, faint); }
    final path = Path()..moveTo(size.width * .40, size.height * .52)..cubicTo(size.width * .58, size.height * .10, size.width * .67, size.height * .86, size.width * .94, size.height * .22);
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFC66D).withValues(alpha: .65)..style = PaintingStyle.stroke..strokeWidth = 1.4);
    for (final point in [Offset(size.width * .61, size.height * .25), Offset(size.width * .83, size.height * .69), Offset(size.width * .94, size.height * .22)]) {
      canvas.drawCircle(point, 3.2, Paint()..color = const Color(0xFFFFD28B));
    }
  }
  @override
  bool shouldRepaint(covariant _PulseHeroPainter oldDelegate) => false;
}

class _PulseStat extends StatelessWidget {
  const _PulseStat({required this.value, required this.label, required this.trend, required this.icon, required this.tone});
  final String value, label, trend;
  final IconData icon;
  final Color tone;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 11, 9, 11),
      decoration: BoxDecoration(
        color: dark ? NexusStyle.nightSurface : Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? .05 : .025), blurRadius: 14, offset: const Offset(0, 5))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 29, height: 29, decoration: BoxDecoration(color: tone.withValues(alpha: .12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: tone, size: 15)),
        const SizedBox(height: 10),
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: TextStyle(color: _ink(context), fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: -.8))),
        const SizedBox(height: 3),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: _ink(context), fontSize: 8, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(trend, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: tone, fontSize: 6.2, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

class _PulseQuickAction extends StatelessWidget {
  const _PulseQuickAction({required this.title, required this.subtitle, required this.icon, required this.tone, required this.onTap});
  final String title, subtitle;
  final IconData icon;
  final Color tone;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 78,
    child: InkWell(
      borderRadius: BorderRadius.circular(18), onTap: onTap,
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Column(children: [
        Container(
          width: 54, height: 54,
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [tone, Color.lerp(tone, const Color(0xFF211A43), .20)!]),
            borderRadius: BorderRadius.circular(19),
            boxShadow: [BoxShadow(color: tone.withValues(alpha: .22), blurRadius: 13, offset: const Offset(0, 6))],
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(height: 7),
        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: _ink(context), fontSize: 8, fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: NexusStyle.muted, fontSize: 6.5)),
      ])),
    ),
  );
}

class _PulseAttentionTile extends StatelessWidget {
  const _PulseAttentionTile({required this.number, required this.label, required this.title, required this.detail, required this.value, required this.tone, required this.onTap});
  final String number, label, title, detail, value;
  final Color tone;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.fromLTRB(11, 11, 12, 11),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: Theme.of(context).dividerColor)),
        child: Row(children: [
          Container(width: 34, height: 34, decoration: BoxDecoration(color: tone.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)), child: Center(child: Text(number, style: TextStyle(color: tone, fontSize: 9, fontWeight: FontWeight.w900)))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(color: tone, fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: .8)),
            const SizedBox(height: 3),
            Text(title, style: TextStyle(color: _ink(context), fontSize: 9.5, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: NexusStyle.muted, fontSize: 7)),
          ])),
          const SizedBox(width: 5),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), decoration: BoxDecoration(color: tone.withValues(alpha: .10), borderRadius: BorderRadius.circular(9)), child: Text(value, style: TextStyle(color: tone, fontSize: 8, fontWeight: FontWeight.w900))),
        ]),
      ),
    ),
  );
}

class _PulseTeamPanel extends StatelessWidget {
  const _PulseTeamPanel({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: dark ? const Color(0xFF28243D) : const Color(0xFFEEEAFE), borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          SizedBox(width: 100, height: 35, child: Stack(children: [
            _TeamAvatar(left: 0, initials: 'KP', color: NexusStyle.violet),
            _TeamAvatar(left: 22, initials: 'DS', color: NexusStyle.coral),
            _TeamAvatar(left: 44, initials: 'RP', color: NexusStyle.teal),
            Positioned(left: 66, child: Container(width: 34, height: 34, alignment: Alignment.center, decoration: BoxDecoration(color: dark ? const Color(0xFF49425F) : Colors.white, shape: BoxShape.circle, border: Border.all(color: dark ? const Color(0xFF49425F) : Colors.white, width: 2)), child: Text('+3', style: TextStyle(color: _ink(context), fontSize: 8, fontWeight: FontWeight.w900)))),
          ])),
          const SizedBox(width: 5),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('6 team members on duty', style: TextStyle(color: _ink(context), fontSize: 9.5, fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            const Text('1 office  ·  5 field / 1 review pending', style: TextStyle(color: NexusStyle.muted, fontSize: 6.8)),
          ])),
          const Icon(Icons.arrow_forward_rounded, color: NexusStyle.violet, size: 17),
        ]),
      ),
    );
  }
}

class _TeamAvatar extends StatelessWidget {
  const _TeamAvatar({required this.left, required this.initials, required this.color});
  final double left;
  final String initials;
  final Color color;
  @override
  Widget build(BuildContext context) => Positioned(left: left, child: Container(
    width: 34, height: 34, alignment: Alignment.center,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF28243D) : const Color(0xFFEEEAFE), width: 2)),
    child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900)),
  ));
}

class _PulseRevenuePanel extends StatelessWidget {
  const _PulseRevenuePanel({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(21),
      child: Container(
        padding: const EdgeInsets.fromLTRB(15, 14, 15, 12),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(21), border: Border.all(color: Theme.of(context).dividerColor)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('₹ 1,24,860', style: TextStyle(color: _ink(context), fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: -1.1)),
              const SizedBox(height: 3),
              const Text('TOTAL COLLECTION  /  SAMPLE FIGURES', style: TextStyle(color: NexusStyle.muted, fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: .7)),
            ])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7), decoration: BoxDecoration(color: NexusStyle.teal.withValues(alpha: .12), borderRadius: BorderRadius.circular(10)), child: const Text('+12.4%', style: TextStyle(color: NexusStyle.teal, fontSize: 8, fontWeight: FontWeight.w900))),
          ]),
          const SizedBox(height: 9),
          SizedBox(height: 82, width: double.infinity, child: CustomPaint(painter: _PulseRevenuePainter(dark: dark))),
          const SizedBox(height: 5),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: ['FRI', 'SAT', 'SUN', 'MON', 'TUE', 'WED', 'THU'].map((d) => Text(d, style: const TextStyle(color: NexusStyle.muted, fontSize: 6.5, fontWeight: FontWeight.w800))).toList()),
        ]),
      ),
    );
  }
}

class _PulseRevenuePainter extends CustomPainter {
  const _PulseRevenuePainter({required this.dark});
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = dark ? Colors.white.withValues(alpha: .08) : const Color(0xFFEAE6F2)..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) { final y = size.height * i / 4; canvas.drawLine(Offset(0, y), Offset(size.width, y), grid); }
    const values = [.38, .57, .45, .68, .55, .92, .77];
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) { points.add(Offset(size.width * i / (values.length - 1), size.height * (1 - values[i]))); }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final mid = (points[i - 1].dx + points[i].dx) / 2;
      path.cubicTo(mid, points[i - 1].dy, mid, points[i].dy, points[i].dx, points[i].dy);
    }
    final fill = Path.from(path)..lineTo(size.width, size.height)..lineTo(0, size.height)..close();
    canvas.drawPath(fill, Paint()..shader = LinearGradient(colors: [NexusStyle.violet.withValues(alpha: .24), NexusStyle.violet.withValues(alpha: .01)], begin: Alignment.topCenter, end: Alignment.bottomCenter).createShader(Offset.zero & size));
    canvas.drawPath(path, Paint()..color = NexusStyle.violet..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    canvas.drawCircle(points[5], 4.5, Paint()..color = NexusStyle.coral);
    canvas.drawCircle(points[5], 8, Paint()..color = NexusStyle.coral.withValues(alpha: .13));
  }
  @override
  bool shouldRepaint(covariant _PulseRevenuePainter oldDelegate) => oldDelegate.dark != dark;
}

class _PulseAssistantBanner extends StatelessWidget {
  const _PulseAssistantBanner({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap, borderRadius: BorderRadius.circular(22),
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF29204F), Color(0xFF654BCF), Color(0xFFB45EAA)]),
        boxShadow: [BoxShadow(color: NexusStyle.violet.withValues(alpha: .19), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Row(children: [
        Container(width: 43, height: 43, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white.withValues(alpha: .18))), child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFD28B), size: 22)),
        const SizedBox(width: 11),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('NEXUS AI  /  OPERATIONS COPILOT', style: TextStyle(color: Color(0xFFFFD28B), fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: .8)),
          SizedBox(height: 4),
          Text('Make your next move clearer.', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
        ])),
        const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
      ]),
    ),
  );
}

class _FeatureMenu extends StatefulWidget {
  const _FeatureMenu({required this.role, required this.name, required this.selected, required this.onSelect, required this.onSignOut});
  final String role, name, selected;
  final ValueChanged<String> onSelect;
  final VoidCallback onSignOut;
  @override
  State<_FeatureMenu> createState() => _FeatureMenuState();
}

class _FeatureMenuState extends State<_FeatureMenu> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final items = nexusFeatures.where((item) => (widget.role == 'admin' || !item.adminOnly) && (item.title + ' ' + item.group).toLowerCase().contains(query.toLowerCase())).toList();
    final groups = items.map((item) => item.group).toSet().toList();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: MediaQuery.sizeOf(context).height * .90,
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(29))),
      child: Column(children: [
        Container(width: 37, height: 4, margin: const EdgeInsets.only(top: 9, bottom: 4), decoration: BoxDecoration(color: dark ? Colors.white24 : const Color(0xFFDAD6E5), borderRadius: BorderRadius.circular(20))),
        Padding(padding: const EdgeInsets.fromLTRB(18, 12, 14, 11), child: Row(children: [
          const NexusMark(size: 42),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Your workspace', style: TextStyle(color: _ink(context), fontSize: 15, fontWeight: FontWeight.w900)),
            Text(widget.name + '  ·  ' + widget.role.toUpperCase(), style: const TextStyle(color: NexusStyle.muted, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: .4)),
          ])),
          IconButton(tooltip: 'Close menu', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: Container(
          height: 91, clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF262047), Color(0xFF664DCF), Color(0xFFB65EA8)]), borderRadius: BorderRadius.circular(20)),
          child: Stack(children: [
            Positioned(right: 13, top: -18, child: Icon(Icons.hub_rounded, size: 112, color: Colors.white.withValues(alpha: .08))),
            const Positioned(left: 15, top: 14, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('NEXUS / ALL MODULES', style: TextStyle(color: Color(0xFFFFD28B), fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: 1)),
              SizedBox(height: 7),
              Text('Everything connected.', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: -.35)),
              SizedBox(height: 4),
              Text('People · service · finance · operations', style: TextStyle(color: Colors.white70, fontSize: 7.5)),
            ])),
          ]),
        )),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), child: TextField(
          onChanged: (value) => setState(() => query = value),
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Find a feature…', isDense: true),
        )),
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(15, 0, 15, 14), children: [
          for (final group in groups) ...[
            Padding(padding: const EdgeInsets.fromLTRB(5, 13, 5, 7), child: Row(children: [
              Text(group, style: const TextStyle(color: NexusStyle.muted, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1)),
              const SizedBox(width: 7),
              Expanded(child: Container(height: 1, color: Theme.of(context).dividerColor)),
            ])),
            for (final item in items.where((feature) => feature.group == group))
              Padding(padding: const EdgeInsets.only(bottom: 5), child: _FeatureMenuTile(item: item, selected: item.id == widget.selected, onTap: () => widget.onSelect(item.id))),
          ],
          const SizedBox(height: 7),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () => widget.onSelect('settings'), icon: const Icon(Icons.tune_rounded, size: 15), label: const Text('Settings'))),
            const SizedBox(width: 9),
            Expanded(child: FilledButton.tonalIcon(onPressed: widget.onSignOut, icon: const Icon(Icons.logout_rounded, size: 15), label: const Text('Sign out'))),
          ]),
          const SizedBox(height: 12),
          const Center(child: Text('K&B NET SERVICE  ·  © 2026', style: TextStyle(color: NexusStyle.muted, fontSize: 7, letterSpacing: .8))),
        ])),
      ]),
    );
  }
}

class _FeatureMenuTile extends StatelessWidget {
  const _FeatureMenuTile({required this.item, required this.selected, required this.onTap});
  final NexusFeature item;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final tone = _featureColor(item.id);
    return Material(
      color: selected ? tone.withValues(alpha: .09) : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        key: ValueKey('feature-' + item.id), onTap: onTap, borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: selected ? tone.withValues(alpha: .38) : Theme.of(context).dividerColor)),
          child: Row(children: [
            Container(width: 37, height: 37, decoration: BoxDecoration(color: tone.withValues(alpha: .13), borderRadius: BorderRadius.circular(13)), child: Icon(item.icon, color: tone, size: 18)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, style: TextStyle(color: _ink(context), fontSize: 9.5, fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(item.group, style: const TextStyle(color: NexusStyle.muted, fontSize: 6.5, fontWeight: FontWeight.w800, letterSpacing: .5)),
            ])),
            if (selected)
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: tone.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)), child: Text('OPEN', style: TextStyle(color: tone, fontSize: 6, fontWeight: FontWeight.w900)))
            else
              Icon(Icons.arrow_forward_ios_rounded, color: NexusStyle.muted.withValues(alpha: .65), size: 12),
          ]),
        ),
      ),
    );
  }
}

class _GlobalSearch extends StatefulWidget {
  const _GlobalSearch({required this.role, required this.onSelect});
  final String role;
  final ValueChanged<String> onSelect;
  @override
  State<_GlobalSearch> createState() => _GlobalSearchState();
}

class _GlobalSearchState extends State<_GlobalSearch> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final entries = demoRecords.entries.where((entry) {
      if (widget.role != 'admin' && {'staff', 'plans', 'invoices', 'expenses', 'inventory', 'portal', 'requests', 'bookings', 'appointments', 'reviews', 'offers'}.contains(entry.key)) return false;
      return entry.value.any((item) => (item.title + ' ' + item.subtitle + ' ' + item.ref).toLowerCase().contains(query.toLowerCase()));
    }).toList();
    return Container(
      height: MediaQuery.sizeOf(context).height * .80,
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(29))),
      child: Column(children: [
        Container(width: 37, height: 4, margin: const EdgeInsets.only(top: 9, bottom: 5), decoration: BoxDecoration(color: Theme.of(context).dividerColor, borderRadius: BorderRadius.circular(20))),
        Padding(padding: const EdgeInsets.fromLTRB(18, 11, 14, 11), child: Row(children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(color: NexusStyle.lavender, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.travel_explore_rounded, color: NexusStyle.violet)),
          const SizedBox(width: 10),
          Expanded(child: Text('Search across Nexus', style: TextStyle(color: _ink(context), fontSize: 15, fontWeight: FontWeight.w900))),
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: TextField(
          autofocus: true, onChanged: (value) => setState(() => query = value),
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Name, mobile, ID, plan, receipt…'),
        )),
        Expanded(child: ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [
          if (query.trim().length < 2)
            const Padding(padding: EdgeInsets.all(25), child: Text('Type at least two letters to search customer, staff, service and finance records.', textAlign: TextAlign.center, style: TextStyle(color: NexusStyle.muted, fontSize: 10, height: 1.5))),
          if (query.trim().length >= 2)
            for (final entry in entries)
              for (final item in entry.value.where((record) => (record.title + ' ' + record.subtitle + ' ' + record.ref).toLowerCase().contains(query.toLowerCase())))
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: Theme.of(context).dividerColor)),
                  child: ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    onTap: () => widget.onSelect(entry.key),
                    leading: Container(width: 34, height: 34, decoration: BoxDecoration(color: NexusStyle.lavender, borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.search_rounded, color: NexusStyle.violet, size: 17)),
                    title: Text(item.title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                    subtitle: Text(item.ref + ' · ' + item.subtitle, style: const TextStyle(fontSize: 8, color: NexusStyle.muted)),
                  ),
                ),
        ])),
      ]),
    );
  }
}

class DemoRecord {
  DemoRecord(this.title, this.ref, this.subtitle, this.status, this.icon, this.color, {this.amount = ''});
  String title, ref, subtitle, status, amount;
  IconData icon;
  Color color;
}

final demoRecords = <String, List<DemoRecord>>{
  'customers': [
    DemoRecord('Ravi Patel', 'KB-2048', 'Naroda · Home Fibre 30 Mbps', 'Active', Icons.wifi_rounded, NexusStyle.blue, amount: '₹549'),
    DemoRecord('Nisha Shah', 'KB-2041', 'Nikol · Fibre Plus 50 Mbps', 'Active', Icons.wifi_rounded, NexusStyle.teal, amount: '₹749'),
    DemoRecord('Amit Prajapati', 'KB-2037', 'Kathwada · Renewal overdue', 'Payment due', Icons.currency_rupee_rounded, NexusStyle.coral, amount: '₹549'),
    DemoRecord('Mehul Parmar', 'KB-2029', 'Haridarshan · Speed fluctuation', 'Complaint open', Icons.support_agent_rounded, NexusStyle.violet, amount: '₹999'),
    DemoRecord('Kavita Joshi', 'KB-2018', 'Vastral · Internet + IPTV', 'Active', Icons.tv_rounded, NexusStyle.blue, amount: '₹899'),
  ],
  'staff': [
    DemoRecord('Kunal Patel', 'ST-001', 'Field technician · Naroda', 'On field', Icons.person_pin_circle_rounded, NexusStyle.teal),
    DemoRecord('Dhruv Shah', 'ST-002', 'Support executive · Office', 'Available', Icons.support_agent_rounded, NexusStyle.violet),
    DemoRecord('Rohit Parmar', 'ST-003', 'Installation team · Nikol', 'On field', Icons.home_repair_service_rounded, NexusStyle.blue),
    DemoRecord('Amit Desai', 'ST-004', 'Service executive · Ahmedabad', 'Awaiting check-in', Icons.badge_rounded, NexusStyle.coral),
  ],
  'plans': [
    DemoRecord('Home Fibre 30', 'PL-030', 'RailWire · 30 Mbps · 1.5 TB', 'Active', Icons.wifi_rounded, NexusStyle.blue, amount: '₹549'),
    DemoRecord('Fibre Plus 50', 'PL-050', 'BSNL · 50 Mbps · 2 TB', 'Active', Icons.speed_rounded, NexusStyle.teal, amount: '₹749'),
    DemoRecord('Fibre Max 100', 'PL-100', 'One Broadband · 100 Mbps', 'Active', Icons.bolt_rounded, NexusStyle.violet, amount: '₹999'),
  ],
  'payments': [
    DemoRecord('Ravi Patel', 'PY-88041', 'UPI · 16 Dec 2026 · Invoice INV-88041', 'Received', Icons.payments_rounded, NexusStyle.teal, amount: '₹549'),
    DemoRecord('Amit Prajapati', 'PY-88031', 'Renewal · Due 12 Dec 2026', 'Pending', Icons.schedule_rounded, NexusStyle.coral, amount: '₹549'),
    DemoRecord('Nisha Shah', 'PY-88022', 'Cash · 14 Dec 2026', 'Received', Icons.payments_rounded, NexusStyle.teal, amount: '₹749'),
  ],
  'complaints': [
    DemoRecord('Mehul Parmar', 'TK-0928', 'Speed fluctuation · Haridarshan', 'High priority', Icons.signal_wifi_statusbar_connected_no_internet_4_rounded, NexusStyle.coral),
    DemoRecord('Ravi Patel', 'TK-0923', 'Router restart · Naroda', 'In progress', Icons.router_rounded, NexusStyle.violet),
  ],
  'tasks': [
    DemoRecord('Check pending renewal', 'TS-3201', 'Amit Prajapati · Assigned to Dhruv', 'Pending', Icons.task_alt_rounded, NexusStyle.coral),
    DemoRecord('Visit customer location', 'TS-3204', 'Mehul Parmar · Assigned to Kunal', 'In progress', Icons.route_rounded, NexusStyle.violet),
  ],
  'installations': [
    DemoRecord('New fibre connection', 'IN-4102', 'Harsh Solanki · Odhav · 17 Dec 10 AM', 'Scheduled', Icons.home_repair_service_rounded, NexusStyle.blue),
    DemoRecord('Router replacement', 'IN-4098', 'Ravi Patel · Naroda', 'In progress', Icons.router_rounded, NexusStyle.violet),
  ],
  'attendance': [
    DemoRecord('Kunal Patel', 'AT-1601', 'Check-in 08:04 AM · Naroda', 'Present', Icons.access_time_rounded, NexusStyle.teal),
    DemoRecord('Dhruv Shah', 'AT-1602', 'Check-in 08:16 AM · Office', 'Present', Icons.access_time_rounded, NexusStyle.teal),
    DemoRecord('Amit Desai', 'AT-1604', 'No check-in record yet', 'Pending review', Icons.schedule_rounded, NexusStyle.coral),
  ],
  'invoices': [
    DemoRecord('Ravi Patel', 'INV-88041', 'December 2026 · Paid', 'Paid', Icons.receipt_long_rounded, NexusStyle.teal, amount: '₹549'),
    DemoRecord('Amit Prajapati', 'INV-88031', 'November 2026 · Due', 'Overdue', Icons.receipt_long_rounded, NexusStyle.coral, amount: '₹549'),
  ],
  'expenses': [
    DemoRecord('Fibre cable purchase', 'EX-1182', 'Network materials · 16 Dec 2026', 'Recorded', Icons.cable_rounded, NexusStyle.violet, amount: '₹4,800'),
  ],
  'subscriptions': [
    DemoRecord('Ravi Patel', 'SU-2048', 'Home Fibre 30 Mbps · renews 18 Jan', 'Active', Icons.autorenew_rounded, NexusStyle.teal, amount: '₹549'),
    DemoRecord('Amit Prajapati', 'SU-2037', 'Home Fibre 30 Mbps · renewal overdue', 'Payment due', Icons.event_busy_rounded, NexusStyle.coral, amount: '₹549'),
  ],
  'visits': [
    DemoRecord('Signal inspection', 'VS-661', 'Kunal Patel · Mehul Parmar · 11:30 AM', 'Scheduled', Icons.route_rounded, NexusStyle.violet),
    DemoRecord('Installation handover', 'VS-660', 'Rohit Parmar · Harsh Solanki', 'Completed', Icons.check_circle_rounded, NexusStyle.teal),
  ],
  'inventory': [
    DemoRecord('Dual-band Wi-Fi router', 'EQ-001', 'Customer equipment · 18 available', 'In stock', Icons.router_rounded, NexusStyle.teal),
    DemoRecord('Fibre ONT device', 'EQ-002', 'Network equipment · reorder level 10', 'Low stock', Icons.devices_rounded, NexusStyle.coral),
  ],
  'requests': [
    DemoRecord('Priya Mehta', 'REQ-5012', 'New Fiber connection · Nava Naroda · 17 Dec', 'New', Icons.add_link_rounded, NexusStyle.violet, amount: 'PL-100'),
    DemoRecord('Rakesh Shah', 'REQ-5011', 'Plan upgrade · Kathwada · 16 Dec', 'Pending', Icons.upgrade_rounded, NexusStyle.coral),
    DemoRecord('Mansi Patel', 'REQ-5007', 'Air Fibre request · Odhav · 15 Dec', 'Approved', Icons.check_circle_rounded, NexusStyle.teal),
  ],
  'bookings': [
    DemoRecord('Priya Mehta', 'BK-3008', 'New connection · 98765 33008 · Nava Naroda', 'Awaiting', Icons.event_available_rounded, NexusStyle.violet),
    DemoRecord('Rakesh Shah', 'BK-3007', 'Fiber Plus · Kathwada · 18 Dec 3 PM', 'Scheduled', Icons.calendar_month_rounded, NexusStyle.blue),
    DemoRecord('Mansi Patel', 'BK-3003', 'Air Fibre · Odhav · 17 Dec 4 PM', 'Completed', Icons.check_circle_rounded, NexusStyle.teal),
  ],
  'appointments': [
    DemoRecord('Installation visit', 'APT-2209', 'Priya Mehta · Mihir Shah · 18 Dec 11 AM', 'Scheduled', Icons.home_repair_service_rounded, NexusStyle.blue),
    DemoRecord('Router inspection', 'APT-2208', 'Nisha Patel · Aarav Patel · 17 Dec 2 PM', 'In progress', Icons.router_rounded, NexusStyle.violet),
    DemoRecord('Plan discussion', 'APT-2204', 'Rakesh Shah · Support desk · 16 Dec', 'Completed', Icons.support_agent_rounded, NexusStyle.teal),
  ],
  'reviews': [
    DemoRecord('Nisha Patel', 'REV-401', '★★★★★ · Quick installation and helpful support', 'New', Icons.star_rounded, NexusStyle.coral),
    DemoRecord('Kunal Shah', 'REV-400', '★★★★☆ · Stable connection and clear support', 'Reviewed', Icons.star_rounded, NexusStyle.teal),
  ],
  'offers': [
    DemoRecord('New Connection Offer', 'OFR-101', 'Home hero · 15–31 Dec · New customers', 'Active', Icons.campaign_rounded, NexusStyle.coral),
    DemoRecord('Family Entertainment', 'OFR-100', 'Explore Plans · Internet + IPTV', 'Active', Icons.tv_rounded, NexusStyle.violet),
    DemoRecord('Winter Service Update', 'OFR-099', 'Notice strip · 1–10 Dec', 'Completed', Icons.announcement_rounded, NexusStyle.blue),
  ],
  'support': [
    DemoRecord('Wi-Fi troubleshooting guide', 'FAQ-201', 'Customer help article · Public', 'Published', Icons.wifi_rounded, NexusStyle.blue),
    DemoRecord('Billing and invoice help', 'FAQ-200', 'Invoice and payment FAQs · Public', 'Published', Icons.receipt_long_rounded, NexusStyle.teal),
    DemoRecord('New connection process', 'FAQ-199', 'Booking and installation steps', 'Draft', Icons.help_center_rounded, NexusStyle.violet),
  ],
  'calendar': [
    DemoRecord('Today · Wednesday', '16 DEC', '2 tasks · 1 installation · attendance', 'Today', Icons.calendar_today_rounded, NexusStyle.violet),
    DemoRecord('Tomorrow · Thursday', '17 DEC', '1 new connection · 2 follow-ups', 'Upcoming', Icons.event_rounded, NexusStyle.blue),
  ],
  'messages': [
    DemoRecord('Brajraj Rajput', 'DM-021', 'Please update today’s pending visits.', 'Unread', Icons.person_rounded, NexusStyle.violet),
    DemoRecord('Support team', 'DM-018', 'Customer KB-2029 needs a callback.', 'Unread', Icons.forum_rounded, NexusStyle.blue),
  ],
  'announcements': [
    DemoRecord('Holiday working schedule', 'AN-028', 'Admin announcement · 15 Dec', 'Pinned', Icons.campaign_rounded, NexusStyle.violet),
  ],
  'notifications': [
    DemoRecord('Payment follow-up needed', 'NT-551', 'Amit Prajapati · KB-2037', 'Unread', Icons.notifications_rounded, NexusStyle.coral),
    DemoRecord('New installation assigned', 'NT-548', 'Rohit Parmar · IN-4102', 'Unread', Icons.notifications_rounded, NexusStyle.violet),
  ],
  'audit': [
    DemoRecord('Payment receipt recorded', 'AU-0921', 'Dhruv Shah · PY-88041 · 12:04 PM', 'Logged', Icons.history_rounded, NexusStyle.teal),
  ],
};

class NexusModulePage extends StatefulWidget {
  const NexusModulePage({super.key, required this.page, required this.role, required this.onMenu, required this.onNavigate});
  final String page, role;
  final VoidCallback onMenu;
  final ValueChanged<String> onNavigate;
  @override
  State<NexusModulePage> createState() => _NexusModulePageState();
}

class _NexusModulePageState extends State<NexusModulePage> {
  final search = TextEditingController();
  String filter = 'All';
  @override
  void dispose() { search.dispose(); super.dispose(); }

  NexusFeature get feature => nexusFeatures.firstWhere((item) => item.id == widget.page, orElse: () => const NexusFeature('home', 'Overview', 'HOME', Icons.grid_view_rounded));
  List<DemoRecord> get records => demoRecords[widget.page] ?? [];

  @override
  Widget build(BuildContext context) {
    if (widget.page == 'portal') return _PortalControlPage(onNavigate: widget.onNavigate);
    if (widget.page == 'assistant') return const _AssistantPage();
    if (widget.page == 'data') return const _DataCentrePage();
    if (widget.page == 'settings') return const _SettingsPage();
    final query = search.text.trim().toLowerCase();
    final filtered = records.where((item) {
      final text = (item.title + ' ' + item.ref + ' ' + item.subtitle + ' ' + item.status).toLowerCase();
      final status = item.status.toLowerCase();
      final active = status.contains('active') || status.contains('present') || status.contains('received') || status.contains('paid') || status.contains('available') || status.contains('completed') || status.contains('in stock') || status == 'today';
      final attention = status.contains('pending') || status.contains('due') || status.contains('open') || status.contains('priority') || status.contains('overdue') || status.contains('low stock');
      return text.contains(query) && (filter == 'All' || (filter == 'Active' && active) || (filter == 'Attention' && attention));
    }).toList();
    final title = widget.page == 'payments' ? 'Payments & collections' : feature.title;
    return ListView(
      key: PageStorageKey(widget.page),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Row(children: [
          Container(width: 4, height: 44,
            decoration: BoxDecoration(color: _featureColor(widget.page), borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 10),
          Container(width: 36, height: 36,
            decoration: BoxDecoration(
              color: _featureColor(widget.page).withValues(alpha: .12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(feature.icon, color: _featureColor(widget.page), size: 18),
          ),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(feature.group, style: const TextStyle(color: NexusStyle.muted, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .75)),
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: _ink(context), fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -.5)),
          ])),
          IconButton(tooltip: 'All features', onPressed: widget.onMenu, icon: const Icon(Icons.apps_rounded, color: NexusStyle.violet)),
        ]),
        const SizedBox(height: 6),
        Text(_moduleDescription(widget.page), style: const TextStyle(color: NexusStyle.muted, fontSize: 9, height: 1.4)),
        const SizedBox(height: 14),
        _ModuleSummary(title: title, count: records.length, shown: filtered.length, page: widget.page, icon: feature.icon, tone: _featureColor(widget.page)),
        const SizedBox(height: 11),
        _NexusModuleShowcase(page: widget.page, onNavigate: widget.onNavigate, onMessage: (message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)))),
        const SizedBox(height: 4),
        TextField(
          controller: search, onChanged: (_) => setState(() {}),
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: 'Search ' + title.toLowerCase() + '…', suffixIcon: search.text.isEmpty ? null : IconButton(onPressed: () { search.clear(); setState(() {}); }, icon: const Icon(Icons.close_rounded))),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 7, children: [
          for (final value in ['All', 'Active', 'Attention'])
            ChoiceChip(
              label: Text(value, style: TextStyle(color: filter == value ? Colors.white : _ink(context), fontSize: 8, fontWeight: FontWeight.w800)),
              selected: filter == value, selectedColor: NexusStyle.violet,
              backgroundColor: Theme.of(context).colorScheme.surface,
              side: BorderSide(color: filter == value ? NexusStyle.violet : Theme.of(context).dividerColor),
              shape: const StadiumBorder(), showCheckmark: false, onSelected: (_) => setState(() => filter = value),
            ),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: Text('${filtered.length.toString().padLeft(2, '0')} RECORDS', style: const TextStyle(color: NexusStyle.muted, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .8))),
          if (widget.role == 'admin' && records.isNotEmpty)
            TextButton.icon(
              key: const ValueKey('add-record'),
              onPressed: () => _editDemoRecord(context, widget.page, onSaved: () { if (mounted) setState(() {}); }),
              icon: const Icon(Icons.add_rounded, size: 14),
              label: const Text('Add new', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900)),
            ),
        ]),
        if (filtered.isEmpty) const _EmptyResults()
        else for (final item in filtered) _RecordCard(item: item, onTap: () => _showRecord(context, item, widget.page, canEdit: widget.role == 'admin', onChanged: () { if (mounted) setState(() {}); })),
        const SizedBox(height: 10),
        _ModuleHint(page: widget.page),
      ],
    );
  }
}


class _NexusModuleShowcase extends StatelessWidget {
  const _NexusModuleShowcase({required this.page, required this.onNavigate, required this.onMessage});
  final String page;
  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    switch (page) {
      case 'customers':
        return _CustomerShowcase(onNavigate: onNavigate);
      case 'attendance':
        return _AttendanceShowcase(onMessage: onMessage, onNavigate: onNavigate);
      case 'staff':
        return _StaffShowcase(onNavigate: onNavigate);
      case 'plans':
        return _PlansShowcase(onMessage: onMessage);
      case 'complaints':
        return _ComplaintsShowcase(onNavigate: onNavigate);
      case 'tasks':
        return _TasksShowcase(onMessage: onMessage);
      case 'payments':
      case 'invoices':
      case 'expenses':
        return _FinanceShowcase(page: page, onNavigate: onNavigate, onMessage: onMessage);
      case 'installations':
      case 'visits':
        return _FieldShowcase(page: page, onMessage: onMessage);
      case 'inventory':
        return _InventoryShowcase(onMessage: onMessage);
      case 'calendar':
        return _CalendarShowcase(onMessage: onMessage);
      case 'subscriptions':
        return _RenewalShowcase(onNavigate: onNavigate);
      case 'messages':
        return _MessagesShowcase(onMessage: onMessage);
      case 'requests':
      case 'bookings':
      case 'appointments':
      case 'reviews':
      case 'offers':
      case 'support':
        return _PortalShowcase(page: page, onNavigate: onNavigate);
      case 'notifications':
      case 'announcements':
      case 'audit':
        return _SystemShowcase(page: page, onMessage: onMessage);
      default:
        return const SizedBox.shrink();
    }
  }
}

class _ShowcaseSurface extends StatelessWidget {
  const _ShowcaseSurface({required this.child, this.color});
  final Widget child;
  final Color? color;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 13),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color ?? Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(21),
      border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: .8)),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? .05 : .025), blurRadius: 18, offset: const Offset(0, 7))],
    ),
    child: child,
  );
}

class _ShowcaseHeading extends StatelessWidget {
  const _ShowcaseHeading(this.eyebrow, this.title, {this.action = '', this.onAction});
  final String eyebrow, title, action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(eyebrow, style: const TextStyle(color: NexusStyle.violet, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1)),
      const SizedBox(height: 3),
      Text(title, style: TextStyle(color: _ink(context), fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: -.25)),
    ])),
    if (action.isNotEmpty) TextButton(onPressed: onAction, child: Text(action, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w900))),
  ]);
}

class _ShowcaseStat extends StatelessWidget {
  const _ShowcaseStat(this.value, this.label, this.color);
  final String value, label;
  final Color color;
  @override
  Widget build(BuildContext context) => Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(value, style: TextStyle(color: _ink(context), fontSize: 19, height: 1, fontWeight: FontWeight.w900, letterSpacing: -.6)),
    const SizedBox(height: 5),
    Text(label, style: TextStyle(color: color, fontSize: 6.4, fontWeight: FontWeight.w900, letterSpacing: .55)),
  ]));
}

class _AttendanceShowcase extends StatelessWidget {
  const _AttendanceShowcase({required this.onMessage, required this.onNavigate});
  final ValueChanged<String> onMessage;
  final ValueChanged<String> onNavigate;
  @override
  Widget build(BuildContext context) => _ShowcaseSurface(color: const Color(0xFF282442), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      const Icon(Icons.schedule_rounded, color: Color(0xFFC9C1FF), size: 17),
      const SizedBox(width: 7),
      const Expanded(child: Text('SHIFT CONTROL', style: TextStyle(color: Color(0xFFDCD8FF), fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1))),
      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: const Color(0xFF3C735E), borderRadius: BorderRadius.circular(20)), child: const Text('SHIFT WINDOW', style: TextStyle(color: Color(0xFFD0F0D7), fontSize: 6, fontWeight: FontWeight.w900))),
    ]),
    const SizedBox(height: 10),
    const Text('08:00  —  19:00', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -.8)),
    const SizedBox(height: 5),
    const Text('Location sharing is consent-based and limited to an active shift.', style: TextStyle(color: Color(0xFFC9C5DD), fontSize: 8, height: 1.4)),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: OutlinedButton.icon(onPressed: () => onMessage('Check-in is a design preview; no attendance record was created.'), icon: const Icon(Icons.login_rounded, size: 13), label: const Text('Check in', style: TextStyle(fontSize: 8)), style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Color(0xFF716A95))))),
      const SizedBox(width: 7),
      Expanded(child: OutlinedButton.icon(onPressed: () => onMessage('Check-out is a design preview; no attendance record was changed.'), icon: const Icon(Icons.logout_rounded, size: 13), label: const Text('Check out', style: TextStyle(fontSize: 8)), style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Color(0xFF716A95))))),
    ]),
    const SizedBox(height: 10),
    const Row(children: [
      Icon(Icons.verified_user_outlined, color: Color(0xFFA9DFAF), size: 13),
      SizedBox(width: 5),
      Expanded(child: Text('Missed check-in stays pending for review — never auto-marked Absent.', style: TextStyle(color: Color(0xFFD5D1E7), fontSize: 7.5, height: 1.35))),
    ]),
    const SizedBox(height: 8),
    Row(children: [
      TextButton(onPressed: () => onMessage('Full-day attendance option selected in this preview.'), child: const Text('Full day', style: TextStyle(color: Colors.white, fontSize: 8))),
      TextButton(onPressed: () => onMessage('Half-day attendance option selected in this preview.'), child: const Text('Half day', style: TextStyle(color: Colors.white, fontSize: 8))),
      const Spacer(),
      TextButton(onPressed: () => onMessage('GPS permission and consent screen preview.'), child: const Text('GPS consent', style: TextStyle(color: Color(0xFFC8E7B6), fontSize: 8))),
    ]),
    const SizedBox(height: 13),
    const Divider(color: Color(0xFF47435F)),
    const SizedBox(height: 8),
    const _ShowcaseHeading('HOLIDAY MANAGEMENT', 'Requests & attendance calendar'),
    const SizedBox(height: 7),
    const _MiniTeamLine('Holiday request · Riya Shah', '21–22 December · Personal', 'PENDING', NexusStyle.lime, 'HR'),
    const _MiniTeamLine('Holiday request · Dev Mehta', '24 December · Family event', 'APPROVED', NexusStyle.teal, 'HR'),
    Row(children: [
      TextButton(onPressed: () => onMessage('Holiday request form preview.'), child: const Text('REQUEST HOLIDAY', style: TextStyle(color: Colors.white, fontSize: 7))),
      const Spacer(),
      TextButton(onPressed: () => onNavigate('calendar'), child: const Text('HOLIDAY CALENDAR ↗', style: TextStyle(color: Color(0xFFD4CCFF), fontSize: 7))),
    ]),
  ]));
}

class _CustomerShowcase extends StatelessWidget {
  const _CustomerShowcase({required this.onNavigate});
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) => _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const _ShowcaseHeading('CUSTOMER PORTFOLIO', 'Connection health at a glance'),
    const SizedBox(height: 12),
    Row(children: const [
      _ShowcaseStat('248', 'TOTAL CUSTOMERS', NexusStyle.blue),
      _ShowcaseStat('231', 'ACTIVE', NexusStyle.teal),
      _ShowcaseStat('11', 'NEEDS ATTENTION', NexusStyle.coral),
    ]),
    const SizedBox(height: 13),
    const _TaskProgressLine(label: 'Fibre', value: .72, amount: '178', color: NexusStyle.blue),
    const _TaskProgressLine(label: 'Air fibre', value: .19, amount: '47', color: NexusStyle.teal),
    const _TaskProgressLine(label: 'Internet + IPTV', value: .09, amount: '23', color: NexusStyle.violet),
    const SizedBox(height: 6),
    const _ShowcaseHeading('CUSTOMER RELATIONSHIPS', 'Recently updated'),
    const SizedBox(height: 5),
    const _MiniTeamLine('Ravi Patel', 'KB-2048 · Naroda · Home Fibre 30', 'ACTIVE', NexusStyle.teal, 'RP'),
    const _MiniTeamLine('Amit Prajapati', 'KB-2037 · Kathwada · Renewal', 'DUE', NexusStyle.coral, 'AP'),
    const _MiniTeamLine('Mehul Parmar', 'KB-2029 · Haridarshan · Service ticket', 'OPEN', NexusStyle.lime, 'MP'),
    const SizedBox(height: 7),
    Row(children: [
      Expanded(child: OutlinedButton.icon(onPressed: () => onNavigate('complaints'), icon: const Icon(Icons.support_agent_rounded, size: 13), label: const Text('Service desk', style: TextStyle(fontSize: 8)))),
      const SizedBox(width: 7),
      Expanded(child: OutlinedButton.icon(onPressed: () => onNavigate('subscriptions'), icon: const Icon(Icons.autorenew_rounded, size: 13), label: const Text('Renewals', style: TextStyle(fontSize: 8)))),
    ]),
  ]));
}

class _StaffShowcase extends StatelessWidget {
  const _StaffShowcase({required this.onNavigate});
  final ValueChanged<String> onNavigate;
  @override
  Widget build(BuildContext context) => _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const _ShowcaseHeading('TEAM COVERAGE', 'Who is working today'),
    const SizedBox(height: 13),
    Row(children: const [
      _ShowcaseStat('12 / 15', 'ON DUTY', NexusStyle.teal),
      _ShowcaseStat('02', 'ON FIELD', NexusStyle.blue),
      _ShowcaseStat('01', 'REVIEW', NexusStyle.coral),
    ]),
    const SizedBox(height: 13),
    ClipRRect(borderRadius: BorderRadius.circular(8), child: const LinearProgressIndicator(value: .8, minHeight: 6, backgroundColor: Color(0xFFEDEAF4), color: NexusStyle.teal)),
    const SizedBox(height: 12),
    const _MiniTeamLine('Aarav Patel', 'Field technician', 'ON FIELD', NexusStyle.teal, 'AP'),
    const _MiniTeamLine('Riya Shah', 'Customer support', 'ON SHIFT', NexusStyle.blue, 'RS'),
    const _MiniTeamLine('Dev Mehta', 'Network operations', 'ON SHIFT', NexusStyle.violet, 'DM'),
    const Divider(height: 17),
    Row(children: [
      const Expanded(child: Text('Admin accounts & staff approvals', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900))),
      TextButton(onPressed: () => onNavigate('audit'), child: const Text('Access log', style: TextStyle(fontSize: 8))),
    ]),
    const SizedBox(height: 13),
    const Divider(),
    const SizedBox(height: 8),
    Row(children: [
      const Expanded(child: _ShowcaseHeading('LIVE FIELD STATUS', 'Staff location updates')),
      TextButton(onPressed: () => onNavigate('attendance'), child: const Text('History', style: TextStyle(fontSize: 8))),
    ]),
    const _MiniTeamLine('Kunal Patel', 'Naroda · Last update 09:41 AM', 'GPS OK', NexusStyle.teal, 'KP'),
    const _MiniTeamLine('Rohit Parmar', 'Nikol · Last update 09:37 AM', 'GPS OK', NexusStyle.blue, 'RP'),
    const SizedBox(height: 7),
    OutlinedButton.icon(onPressed: () => onNavigate('payments'), icon: const Icon(Icons.account_balance_wallet_rounded, size: 14), label: const Text('Staff collection summary', style: TextStyle(fontSize: 8))),
  ]));
}

class _MiniTeamLine extends StatelessWidget {
  const _MiniTeamLine(this.name, this.role, this.state, this.color, this.initials);
  final String name, role, state, initials; final Color color;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
    Container(width: 30, height: 30, decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(10)), child: Center(child: Text(initials, style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.w900)))),
    const SizedBox(width: 8),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(name, style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900)),
      Text(role, style: const TextStyle(color: NexusStyle.muted, fontSize: 7)),
    ])),
    Text(state, style: TextStyle(color: color, fontSize: 6.3, fontWeight: FontWeight.w900, letterSpacing: .4)),
  ]));
}

class _PlansShowcase extends StatelessWidget {
  const _PlansShowcase({required this.onMessage});
  final ValueChanged<String> onMessage;
  @override
  Widget build(BuildContext context) => _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const _ShowcaseHeading('SERVICE CATALOGUE', 'Featured broadband plans'),
    const SizedBox(height: 10),
    _PlanShowcaseTile(title: 'Home Fibre 30', provider: 'RAILWIRE', speed: '30', unit: 'Mbps', quota: '1.5 TB / month', price: '₹549', color: NexusStyle.blue, onTap: onMessage),
    const SizedBox(height: 8),
    _PlanShowcaseTile(title: 'Fibre Plus 50', provider: 'BSNL', speed: '50', unit: 'Mbps', quota: '2 TB / month', price: '₹749', color: NexusStyle.teal, onTap: onMessage),
    const SizedBox(height: 8),
    _PlanShowcaseTile(title: 'Fibre Max 100', provider: 'ONE BROADBAND', speed: '100', unit: 'Mbps', quota: 'Unlimited', price: '₹999', color: NexusStyle.violet, onTap: onMessage),
  ]));
}

class _PlanShowcaseTile extends StatelessWidget {
  const _PlanShowcaseTile({required this.title, required this.provider, required this.speed, required this.unit, required this.quota, required this.price, required this.color, required this.onTap});
  final String title, provider, speed, unit, quota, price; final Color color; final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: () => onTap('Plan details preview for ' + title), borderRadius: BorderRadius.circular(15), child: Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: color.withValues(alpha: .08), borderRadius: BorderRadius.circular(15), border: Border.all(color: color.withValues(alpha: .17))),
    child: Row(children: [
      Container(width: 39, height: 39, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.wifi_rounded, color: Colors.white, size: 19)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(provider, style: TextStyle(color: color, fontSize: 6, fontWeight: FontWeight.w900, letterSpacing: .7)),
        Text(title, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900)),
        Text(quota, style: const TextStyle(color: NexusStyle.muted, fontSize: 7)),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        RichText(text: TextSpan(children: [TextSpan(text: speed, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w900)), TextSpan(text: ' ' + unit, style: TextStyle(color: color, fontSize: 6, fontWeight: FontWeight.w800))])),
        Text(price, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900)),
      ]),
    ]),
  ));
}

class _ComplaintsShowcase extends StatelessWidget {
  const _ComplaintsShowcase({required this.onNavigate});
  final ValueChanged<String> onNavigate;
  @override
  Widget build(BuildContext context) => _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const _ShowcaseHeading('SERVICE DESK', 'Resolution control', action: 'Visits'),
    const SizedBox(height: 11),
    Row(children: const [
      _ShowcaseStat('02', 'NEW', NexusStyle.coral),
      _ShowcaseStat('03', 'IN PROGRESS', NexusStyle.violet),
      _ShowcaseStat('02', 'WAITING', NexusStyle.lime),
    ]),
    const SizedBox(height: 12),
    _PriorityLine(color: NexusStyle.coral, title: 'High priority', detail: 'Speed fluctuation · Haridarshan', value: '01'),
    _PriorityLine(color: NexusStyle.violet, title: 'Technician assigned', detail: 'Router restart · Naroda', value: '03'),
    _PriorityLine(color: NexusStyle.lime, title: 'Customer follow-up', detail: 'Waiting for confirmation', value: '02'),
    Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => onNavigate('visits'), child: const Text('Open field visits', style: TextStyle(fontSize: 8)))),
  ]));
}

class _PriorityLine extends StatelessWidget {
  const _PriorityLine({required this.color, required this.title, required this.detail, required this.value});
  final Color color; final String title, detail, value;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
    Container(width: 4, height: 30, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
    const SizedBox(width: 9),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900)),
      Text(detail, style: const TextStyle(color: NexusStyle.muted, fontSize: 7)),
    ])),
    Text(value, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w900)),
  ]));
}

class _TasksShowcase extends StatelessWidget {
  const _TasksShowcase({required this.onMessage});
  final ValueChanged<String> onMessage;
  @override
  Widget build(BuildContext context) => _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const _ShowcaseHeading('WORK ALLOCATION', 'Team workload'),
    const SizedBox(height: 12),
    const _TaskProgressLine(label: 'Pending', value: .28, amount: '04', color: NexusStyle.coral),
    const _TaskProgressLine(label: 'In progress', value: .46, amount: '06', color: NexusStyle.violet),
    const _TaskProgressLine(label: 'Completed', value: .78, amount: '11', color: NexusStyle.teal),
    const SizedBox(height: 8),
    FilledButton.icon(onPressed: () => onMessage('Task assignment form preview.'), icon: const Icon(Icons.add_task_rounded, size: 15), label: const Text('Create task')),
  ]));
}

class _TaskProgressLine extends StatelessWidget {
  const _TaskProgressLine({required this.label, required this.value, required this.amount, required this.color});
  final String label, amount; final double value; final Color color;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
    SizedBox(width: 75, child: Text(label, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w800))),
    Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: value, minHeight: 6, color: color, backgroundColor: color.withValues(alpha: .12)))),
    SizedBox(width: 28, child: Text(amount, textAlign: TextAlign.end, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w900))),
  ]));
}

class _FinanceShowcase extends StatelessWidget {
  const _FinanceShowcase({required this.page, required this.onNavigate, required this.onMessage});
  final String page; final ValueChanged<String> onNavigate; final ValueChanged<String> onMessage;
  @override
  Widget build(BuildContext context) {
    final title = page == 'payments' ? 'Collections snapshot' : page == 'invoices' ? 'Billing & tax snapshot' : 'Monthly spending';
    final metric = page == 'expenses' ? '₹18,450' : page == 'invoices' ? '36' : '₹84,500';
    final caption = page == 'expenses' ? 'RECORDED EXPENSES' : page == 'invoices' ? 'INVOICES GENERATED' : 'COLLECTED THIS MONTH';
    return _ShowcaseSurface(color: const Color(0xFF24253D), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(page == 'expenses' ? 'COST CONTROL' : page == 'invoices' ? 'BILLING OPERATIONS' : 'COLLECTION PERFORMANCE', style: const TextStyle(color: Color(0xFFC9C2FF), fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1)),
      const SizedBox(height: 5),
      Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      Text(metric, style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: -.8)),
      Text(caption, style: const TextStyle(color: Color(0xFFB7B4D0), fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: .7)),
      const SizedBox(height: 12),
      const Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        _FinanceBar(height: 25, color: NexusStyle.blue),
        _FinanceBar(height: 39, color: NexusStyle.violet),
        _FinanceBar(height: 31, color: NexusStyle.teal),
        _FinanceBar(height: 50, color: NexusStyle.teal),
        _FinanceBar(height: 43, color: NexusStyle.lime),
        _FinanceBar(height: 63, color: NexusStyle.coral),
        _FinanceBar(height: 54, color: NexusStyle.teal),
      ]),
      const SizedBox(height: 11),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => onNavigate('invoices'), icon: const Icon(Icons.receipt_long_rounded, size: 13), label: const Text('Invoices', style: TextStyle(fontSize: 7)), style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Color(0xFF666784))))),
        const SizedBox(width: 6),
        Expanded(child: OutlinedButton.icon(onPressed: () => onNavigate('expenses'), icon: const Icon(Icons.query_stats_rounded, size: 13), label: const Text('Expenses', style: TextStyle(fontSize: 7)), style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Color(0xFF666784))))),
      ]),
      const SizedBox(height: 5),
      const Text('Corrections keep a traceable history. Issued financial records use void or reversal workflows.', style: TextStyle(color: Color(0xFFC5C2D8), fontSize: 7, height: 1.35)),
      if (page == 'payments') ...[
        const SizedBox(height: 13),
        const Divider(color: Color(0xFF555572)),
        const SizedBox(height: 8),
        const _ShowcaseHeading('CUSTOMER ACCOUNT', 'Transaction ledger'),
        const SizedBox(height: 5),
        const Text('Follow invoices, received payments and the running balance for an individual customer.', style: TextStyle(color: Color(0xFFC5C2D8), fontSize: 7.5, height: 1.4)),
        Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => onMessage('Customer ledger detail preview.'), child: const Text('OPEN LEDGER', style: TextStyle(color: Color(0xFFD5D0FF), fontSize: 7)))),
      ],
      if (page == 'expenses') ...[
        const SizedBox(height: 13),
        const Divider(color: Color(0xFF555572)),
        const SizedBox(height: 8),
        const _ShowcaseHeading('STAFF PAYROLL', 'Monthly salary records'),
        const SizedBox(height: 5),
        const Row(children: [
          _ShowcaseStat('15', 'STAFF PAID', NexusStyle.teal),
          _ShowcaseStat('₹42K', 'THIS MONTH', NexusStyle.lime),
          _ShowcaseStat('02', 'PENDING', NexusStyle.coral),
        ]),
        const SizedBox(height: 8),
        const Text('Record amount, payment date, method and notes. Salary is also reflected in the expense ledger.', style: TextStyle(color: Color(0xFFC5C2D8), fontSize: 7.5, height: 1.4)),
        OutlinedButton.icon(onPressed: () => onMessage('Salary record form preview: select staff, amount, payment date and method.'), icon: const Icon(Icons.payments_rounded, size: 13), label: const Text('Record staff salary', style: TextStyle(fontSize: 8)), style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Color(0xFF666784)))),
      ],
    ]));
  }
}

class _FinanceBar extends StatelessWidget {
  const _FinanceBar({required this.height, required this.color});
  final double height; final Color color;
  @override
  Widget build(BuildContext context) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: Container(height: height, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)))));
}

class _FieldShowcase extends StatelessWidget {
  const _FieldShowcase({required this.page, required this.onMessage});
  final String page; final ValueChanged<String> onMessage;
  @override
  Widget build(BuildContext context) => _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _ShowcaseHeading(page == 'visits' ? 'ROUTE & CUSTOMER VISITS' : 'INSTALLATION PIPELINE', page == 'visits' ? 'Today’s field route' : 'Job progress', action: 'Plan', onAction: () => onMessage('Route planning preview.')),
    const SizedBox(height: 12),
    const _TimelineStep(time: '09:00', title: 'New connection setup', detail: 'Harsh Solanki · Odhav', color: NexusStyle.blue, last: false),
    const _TimelineStep(time: '11:30', title: 'Signal inspection', detail: 'Mehul Parmar · Haridarshan', color: NexusStyle.violet, last: false),
    const _TimelineStep(time: '14:00', title: 'Router replacement', detail: 'Ravi Patel · Naroda', color: NexusStyle.teal, last: true),
  ]));
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.time, required this.title, required this.detail, required this.color, required this.last});
  final String time, title, detail; final Color color; final bool last;
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    SizedBox(width: 44, child: Padding(padding: const EdgeInsets.only(top: 2), child: Text(time, style: TextStyle(color: color, fontSize: 7.5, fontWeight: FontWeight.w900)))),
    SizedBox(width: 18, child: Column(children: [
      Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      if (!last) Container(width: 1.3, height: 34, color: color.withValues(alpha: .25)),
    ])),
    Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900)),
      Text(detail, style: const TextStyle(color: NexusStyle.muted, fontSize: 7)),
    ]))),
  ]);
}

class _InventoryShowcase extends StatelessWidget {
  const _InventoryShowcase({required this.onMessage});
  final ValueChanged<String> onMessage;
  @override
  Widget build(BuildContext context) => _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const _ShowcaseHeading('ASSET & STOCK CONTROL', 'Equipment position'),
    const SizedBox(height: 12),
    Row(children: const [
      _ShowcaseStat('18', 'AVAILABLE', NexusStyle.teal),
      _ShowcaseStat('04', 'ASSIGNED', NexusStyle.blue),
      _ShowcaseStat('02', 'LOW STOCK', NexusStyle.coral),
    ]),
    const SizedBox(height: 12),
    const _TaskProgressLine(label: 'Wi-Fi routers', value: .74, amount: '18', color: NexusStyle.teal),
    const _TaskProgressLine(label: 'ONT devices', value: .28, amount: '07', color: NexusStyle.coral),
    const _TaskProgressLine(label: 'Fibre reels', value: .52, amount: '13', color: NexusStyle.blue),
    OutlinedButton.icon(onPressed: () => onMessage('Asset assignment and stock adjustment preview.'), icon: const Icon(Icons.qr_code_scanner_rounded, size: 14), label: const Text('Assign / scan equipment', style: TextStyle(fontSize: 8))),
  ]));
}

class _CalendarShowcase extends StatelessWidget {
  const _CalendarShowcase({required this.onMessage});
  final ValueChanged<String> onMessage;
  @override
  Widget build(BuildContext context) => _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      const Expanded(child: _ShowcaseHeading('OPERATIONS CALENDAR', 'December 2026')),
      IconButton(onPressed: () => onMessage('Previous month preview.'), icon: const Icon(Icons.chevron_left_rounded, size: 18)),
      IconButton(onPressed: () => onMessage('Next month preview.'), icon: const Icon(Icons.chevron_right_rounded, size: 18)),
    ]),
    const SizedBox(height: 6),
    const Row(children: [
      _CalendarCell('M', muted: true), _CalendarCell('T', muted: true), _CalendarCell('W', muted: true), _CalendarCell('T', muted: true), _CalendarCell('F', muted: true), _CalendarCell('S', muted: true), _CalendarCell('S', muted: true),
    ]),
    const SizedBox(height: 5),
    for (final week in const [['30','1','2','3','4','5','6'],['7','8','9','10','11','12','13'],['14','15','16','17','18','19','20'],['21','22','23','24','25','26','27'],['28','29','30','31','1','2','3']])
      Row(children: [
        for (var i = 0; i < week.length; i++) _CalendarCell(week[i], selected: week[i] == '19' && i == 5, dot: ['17','19','22'].contains(week[i])),
      ]),
    const SizedBox(height: 8),
    const Text('SELECTED DAY  ·  19 DECEMBER', style: TextStyle(color: NexusStyle.violet, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .6)),
    const Text('2 tasks  ·  1 installation  ·  attendance review', style: TextStyle(color: NexusStyle.muted, fontSize: 8)),
  ]));
}

class _CalendarCell extends StatelessWidget {
  const _CalendarCell(this.value, {this.selected = false, this.muted = false, this.dot = false});
  final String value; final bool selected, muted, dot;
  @override
  Widget build(BuildContext context) => Expanded(child: Container(height: 29, margin: const EdgeInsets.all(1), decoration: BoxDecoration(color: selected ? NexusStyle.violet : Colors.transparent, borderRadius: BorderRadius.circular(8)), child: Stack(alignment: Alignment.center, children: [
    Text(value, style: TextStyle(color: selected ? Colors.white : muted ? NexusStyle.muted : _ink(context), fontSize: 8, fontWeight: selected ? FontWeight.w900 : FontWeight.w600)),
    if (dot) Positioned(bottom: 2, child: Container(width: 3, height: 3, decoration: BoxDecoration(color: selected ? Colors.white : NexusStyle.coral, shape: BoxShape.circle))),
  ])));
}

class _RenewalShowcase extends StatelessWidget {
  const _RenewalShowcase({required this.onNavigate});
  final ValueChanged<String> onNavigate;
  @override
  Widget build(BuildContext context) => _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const _ShowcaseHeading('CUSTOMER LIFECYCLE', 'Renewal watch'),
    const SizedBox(height: 11),
    Row(children: const [
      _ShowcaseStat('24', 'ACTIVE', NexusStyle.teal),
      _ShowcaseStat('05', 'DUE SOON', NexusStyle.lime),
      _ShowcaseStat('02', 'EXPIRED', NexusStyle.coral),
    ]),
    const SizedBox(height: 10),
    const _PriorityLine(color: NexusStyle.lime, title: 'Amit Prajapati', detail: 'Renewal due · Home Fibre 30', value: '₹549'),
    const _PriorityLine(color: NexusStyle.teal, title: 'Ravi Patel', detail: 'Renewal 18 January · Active', value: '₹549'),
    Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => onNavigate('payments'), child: const Text('Open billing', style: TextStyle(fontSize: 8)))),
  ]));
}

class _MessagesShowcase extends StatelessWidget {
  const _MessagesShowcase({required this.onMessage});
  final ValueChanged<String> onMessage;
  @override
  Widget build(BuildContext context) => _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const _ShowcaseHeading('TEAM COMMUNICATION', 'Conversation preview'),
    const SizedBox(height: 9),
    Align(alignment: Alignment.centerLeft, child: _Bubble(text: 'Please update today’s pending visits.', label: 'Brajraj · 10:14 AM', mine: false)),
    Align(alignment: Alignment.centerRight, child: _Bubble(text: 'Two visits are assigned. I’ll update the status.', label: 'You · 10:16 AM', mine: true)),
    const SizedBox(height: 9),
    OutlinedButton.icon(onPressed: () => onMessage('Group chat preview. No message was sent.'), icon: const Icon(Icons.groups_rounded, size: 14), label: const Text('Open team groups', style: TextStyle(fontSize: 8))),
  ]));
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.label, required this.mine});
  final String text, label; final bool mine;
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 7), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9), constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .72), decoration: BoxDecoration(color: mine ? NexusStyle.lavender : Theme.of(context).scaffoldBackgroundColor, borderRadius: BorderRadius.circular(14)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(text, style: TextStyle(color: _ink(context), fontSize: 8.5, height: 1.4)),
    const SizedBox(height: 4),
    Text(label, style: const TextStyle(color: NexusStyle.muted, fontSize: 6.5)),
  ]));
}

class _PortalShowcase extends StatelessWidget {
  const _PortalShowcase({required this.page, required this.onNavigate});
  final String page; final ValueChanged<String> onNavigate;
  @override
  Widget build(BuildContext context) {
    final feature = nexusFeatures.firstWhere((item) => item.id == page);
    final accent = _featureColor(page);
    final items = page == 'requests' ? const [('06', 'NEW REQUESTS'), ('02', 'NEED REVIEW'), ('04', 'APPROVED')] :
      page == 'bookings' ? const [('04', 'AWAITING'), ('06', 'SCHEDULED'), ('12', 'COMPLETED')] :
      page == 'appointments' ? const [('03', 'TODAY'), ('05', 'UPCOMING'), ('02', 'UNASSIGNED')] :
      page == 'reviews' ? const [('4.7', 'AVERAGE SCORE'), ('18', 'REVIEWS'), ('03', 'TO REVIEW')] :
      page == 'offers' ? const [('05', 'PUBLISHED'), ('02', 'DRAFTS'), ('01', 'SCHEDULED')] :
      const [('12', 'ARTICLES'), ('04', 'CATEGORIES'), ('02', 'DRAFTS')];
    return _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _ShowcaseHeading('CUSTOMER NEXUS', feature.title),
      const SizedBox(height: 10),
      Row(children: [for (var i = 0; i < items.length; i++) _ShowcaseStat(items[i].$1, items[i].$2, accent)]),
      const SizedBox(height: 11),
      const Text('CUSTOMER JOURNEY', style: TextStyle(color: NexusStyle.muted, fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: .8)),
      const SizedBox(height: 7),
      const Row(children: [
        _JourneyStep('REQUEST', Icons.inbox_rounded, NexusStyle.violet),
        _JourneyArrow(),
        _JourneyStep('REVIEW', Icons.fact_check_rounded, NexusStyle.blue),
        _JourneyArrow(),
        _JourneyStep('SCHEDULE', Icons.calendar_month_rounded, NexusStyle.teal),
        _JourneyArrow(),
        _JourneyStep('COMPLETE', Icons.verified_rounded, NexusStyle.mint),
      ]),
      const SizedBox(height: 10),
      Text(_moduleDescription(page), style: const TextStyle(color: NexusStyle.muted, fontSize: 7.5, height: 1.4)),
      if (page != 'support') Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => onNavigate('portal'), child: const Text('Portal control', style: TextStyle(fontSize: 8)))),
    ]));
  }
}

class _JourneyStep extends StatelessWidget {
  const _JourneyStep(this.label, this.icon, this.color);
  final String label; final IconData icon; final Color color;
  @override
  Widget build(BuildContext context) => Expanded(child: Column(children: [
    Container(width: 28, height: 28, decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(9)), child: Icon(icon, color: color, size: 15)),
    const SizedBox(height: 4),
    Text(label, textAlign: TextAlign.center, style: const TextStyle(color: NexusStyle.muted, fontSize: 5.5, fontWeight: FontWeight.w900)),
  ]));
}

class _JourneyArrow extends StatelessWidget {
  const _JourneyArrow();
  @override
  Widget build(BuildContext context) => const Icon(Icons.chevron_right_rounded, color: NexusStyle.muted, size: 12);
}

class _SystemShowcase extends StatelessWidget {
  const _SystemShowcase({required this.page, required this.onMessage});
  final String page; final ValueChanged<String> onMessage;
  @override
  Widget build(BuildContext context) {
    final audit = page == 'audit';
    final announcements = page == 'announcements';
    return _ShowcaseSurface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _ShowcaseHeading(audit ? 'CONTROLLED HISTORY' : announcements ? 'TEAM BULLETINS' : 'SYSTEM CENTRE', audit ? 'Activity trace' : announcements ? 'Team updates' : 'Priority notifications'),
      const SizedBox(height: 11),
      if (audit) const _SystemLine(icon: Icons.payments_rounded, color: NexusStyle.teal, title: 'Payment receipt recorded', detail: 'Riya Shah · PY-88041 · 12:04 PM'),
      if (audit) const _SystemLine(icon: Icons.assignment_turned_in_rounded, color: NexusStyle.violet, title: 'Task assigned', detail: 'Admin · TS-3204 · 11:41 AM'),
      if (announcements) const _SystemLine(icon: Icons.campaign_rounded, color: NexusStyle.violet, title: 'Holiday working schedule', detail: 'Pinned · All staff · 15 December'),
      if (!audit && !announcements) const _SystemLine(icon: Icons.warning_amber_rounded, color: NexusStyle.coral, title: 'Payment follow-up needed', detail: 'Amit Prajapati · KB-2037'),
      if (!audit && !announcements) const _SystemLine(icon: Icons.home_repair_service_rounded, color: NexusStyle.blue, title: 'Installation assigned', detail: 'Aarav Patel · IN-4102'),
      Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => onMessage('All items are sample notifications in this preview.'), child: Text(audit ? 'Export log' : 'Mark all reviewed', style: const TextStyle(fontSize: 8)))),
    ]));
  }
}

class _SystemLine extends StatelessWidget {
  const _SystemLine({required this.icon, required this.color, required this.title, required this.detail});
  final IconData icon; final Color color; final String title, detail;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
    Container(width: 30, height: 30, decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 15)),
    const SizedBox(width: 8),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 8.3, fontWeight: FontWeight.w900)),
      Text(detail, style: const TextStyle(color: NexusStyle.muted, fontSize: 7)),
    ])),
  ]));
}

class _ModuleSummary extends StatelessWidget {
  const _ModuleSummary({required this.title, required this.count, required this.shown, required this.page, required this.icon, required this.tone});
  final String title, page;
  final int count, shown;
  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final ratio = count == 0 ? 0.0 : (shown / count).clamp(0.0, 1.0);
    return Container(
      height: 112,
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 12),
      decoration: BoxDecoration(
        color: NexusStyle.navy,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF33414A)),
      ),
      child: Stack(children: [
        Positioned(left: 0, top: 0, bottom: 0, child: Container(width: 3, color: tone)),
        Positioned(right: 9, top: -18, child: Icon(icon, size: 116, color: Colors.white.withValues(alpha: .055))),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(page == 'customers' ? 'DIRECTORY / INDEX' : page == 'payments' ? 'FINANCE / COLLECTIONS' : 'WORKSPACE / RECORD INDEX',
              style: const TextStyle(color: Colors.white70, fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: .9)),
            const Spacer(),
            Container(width: 7, height: 7, decoration: const BoxDecoration(color: NexusStyle.lime, shape: BoxShape.circle)),
          ]),
          const Spacer(),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(count.toString().padLeft(2, '0'), style: const TextStyle(
              color: Colors.white, fontSize: 32, height: .95,
              fontWeight: FontWeight.w900, letterSpacing: -1.8,
            )),
            const SizedBox(width: 9),
            Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 3),
              child: Text(title, style: const TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.w700)))),
            Text('${(ratio * 100).round()}%', style: const TextStyle(color: NexusStyle.lime, fontSize: 12, fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio),
            duration: const Duration(milliseconds: 850),
            curve: Curves.easeOutCubic,
            builder: (context, progress, child) => ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress, minHeight: 4,
                backgroundColor: Colors.white24, color: NexusStyle.lime,
              ),
            ),
          ),
          ]),
        ),
      ]),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.item, required this.onTap});
  final DemoRecord item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(item.status);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
          ),
          child: Row(children: [
            Container(width: 3, height: 42, decoration: BoxDecoration(color: item.color, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 10),
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(color: item.color.withValues(alpha: .11), borderRadius: BorderRadius.circular(10)),
              child: Icon(item.icon, color: item.color, size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: _ink(context), fontSize: 10, fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text(item.ref + '  ·  ' + item.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: NexusStyle.muted, fontSize: 7)),
              const SizedBox(height: 5),
              Row(children: [
                Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 5),
                Flexible(child: Text(item.status.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: color, fontSize: 6.3, fontWeight: FontWeight.w900, letterSpacing: .45))),
              ]),
            ])),
            if (item.amount.isNotEmpty) ...[
              const SizedBox(width: 7),
              Text(item.amount, style: TextStyle(color: _ink(context), fontSize: 9, fontWeight: FontWeight.w900)),
            ] else
              const Padding(padding: EdgeInsets.only(left: 6),
                child: Icon(Icons.arrow_forward_ios_rounded, color: NexusStyle.muted, size: 11)),
          ]),
        ),
      ),
    );
  }
}

class _RecordDetails extends StatelessWidget {
  const _RecordDetails({required this.item, required this.page, required this.onEdit, required this.onDelete, required this.canEdit});
  final DemoRecord item;
  final String page;
  final VoidCallback onEdit, onDelete;
  final bool canEdit;
  @override
  Widget build(BuildContext context) => Container(
    height: MediaQuery.sizeOf(context).height * .72,
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
    child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(18, 15, 15, 12), child: Row(children: [
        Container(width: 43, height: 43, decoration: BoxDecoration(color: item.color.withValues(alpha: .12), borderRadius: BorderRadius.circular(14)), child: Icon(item.icon, color: item.color)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.ref, style: const TextStyle(color: NexusStyle.violet, fontSize: 8, fontWeight: FontWeight.w900)),
          Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: _ink(context), fontSize: 14, fontWeight: FontWeight.w900)),
        ])),
        IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
      ])),
      Divider(color: Theme.of(context).dividerColor, height: 1),
      Expanded(child: ListView(padding: const EdgeInsets.all(18), children: [
        const Text('RECORD OVERVIEW', style: TextStyle(color: NexusStyle.muted, fontSize: 7.5, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 11),
        _DetailLine(label: 'Record ID', value: item.ref),
        _DetailLine(label: 'Name', value: item.title),
        _DetailLine(label: 'Details', value: item.subtitle),
        _DetailLine(label: 'Current status', value: item.status),
        if (item.amount.isNotEmpty) _DetailLine(label: 'Amount / price', value: item.amount),
        const SizedBox(height: 15),
        const Text('CONNECTED WORKFLOW', style: TextStyle(color: NexusStyle.muted, fontSize: 7.5, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 7),
        const Text('The final app will connect this record to its canonical customer, staff, plan and payment references. This sample view does not edit live records.', style: TextStyle(color: NexusStyle.muted, fontSize: 9, height: 1.45)),
      ])),
      SafeArea(top: false, child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(children: [
          if (canEdit) ...[
            Expanded(child: OutlinedButton.icon(onPressed: () { Navigator.pop(context); onEdit(); }, icon: const Icon(Icons.edit_outlined, size: 15), label: const Text('Edit record'))),
            const SizedBox(width: 8),
            Expanded(child: FilledButton.icon(onPressed: () { Navigator.pop(context); onDelete(); }, icon: const Icon(Icons.delete_outline_rounded, size: 15), label: const Text('Delete sample'))),
          ] else
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))),
        ]),
      )),
    ]),
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 105, child: Text(label, style: const TextStyle(color: NexusStyle.muted, fontSize: 8))),
      Expanded(child: Text(value, style: TextStyle(color: _ink(context), fontSize: 9, fontWeight: FontWeight.w800))),
    ]),
  );
}

class _AssistantPage extends StatefulWidget {
  const _AssistantPage();
  @override
  State<_AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<_AssistantPage> {
  final input = TextEditingController();
  final messages = <({String text, bool assistant})>[
    (text: 'I’m the Nexus AI interface preview. In the connected app, I’ll help explain operational records and highlight follow-ups allowed by your role.', assistant: true),
  ];
  @override
  void dispose() { input.dispose(); super.dispose(); }

  void send([String? prompt]) {
    final value = (prompt ?? input.text).trim();
    if (value.isEmpty) return;
    setState(() {
      messages.add((text: value, assistant: false));
      messages.add((text: 'This is a design preview. A secured AI service has not been connected yet; no customer or staff data is being queried.', assistant: true));
      input.clear();
    });
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    const Padding(padding: EdgeInsets.fromLTRB(17, 11, 17, 10), child: _ModuleHeader(title: 'Nexus AI assistant', subtitle: 'A smarter operations companion', icon: Icons.auto_awesome_rounded, color: NexusStyle.violet)),
    Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(gradient: const LinearGradient(colors: [NexusStyle.navy, Color(0xFF3E3A91), NexusStyle.violet]), borderRadius: BorderRadius.circular(19)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.auto_awesome_rounded, color: NexusStyle.lime, size: 21),
        SizedBox(height: 10),
        Text('Make the next move clear.', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
        SizedBox(height: 5),
        Text('Ask about customers, collections, plans or your team’s workload.', style: TextStyle(color: Colors.white70, fontSize: 9, height: 1.4)),
      ])),
      const SizedBox(height: 14),
      for (final message in messages)
        Align(alignment: message.assistant ? Alignment.centerLeft : Alignment.centerRight, child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .82),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: message.assistant ? Theme.of(context).colorScheme.surface : NexusStyle.violet, borderRadius: BorderRadius.circular(15)),
          child: Text(message.text, style: TextStyle(color: message.assistant ? _ink(context) : Colors.white, fontSize: 9, height: 1.45)),
        )),
      const SizedBox(height: 8),
      const Text('TRY A PROMPT', style: TextStyle(color: NexusStyle.muted, fontSize: 7.5, fontWeight: FontWeight.w900, letterSpacing: 1)),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final value in ['Show pending payments', 'Find open complaints', 'What needs attention today?'])
          ActionChip(label: Text(value, style: const TextStyle(fontSize: 8)), backgroundColor: NexusStyle.lavender, side: BorderSide.none, onPressed: () => send(value)),
      ]),
    ])),
    Padding(padding: const EdgeInsets.fromLTRB(12, 5, 12, 10), child: Row(children: [
      Expanded(child: TextField(controller: input, onSubmitted: (_) => send(), decoration: const InputDecoration(hintText: 'Ask Nexus…'))),
      const SizedBox(width: 7),
      IconButton.filled(onPressed: send, style: IconButton.styleFrom(backgroundColor: NexusStyle.violet, foregroundColor: Colors.white), icon: const Icon(Icons.arrow_upward_rounded)),
    ])),
  ]);
}

class _DataCentrePage extends StatelessWidget {
  const _DataCentrePage();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(17, 12, 17, 30), children: [
    const _ModuleHeader(title: 'Data centre', subtitle: 'A calmer structure for every business record', icon: Icons.account_tree_rounded, color: NexusStyle.violet),
    const SizedBox(height: 14),
    Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [NexusStyle.navy, Color(0xFF45409B), NexusStyle.violet]), borderRadius: BorderRadius.circular(20)),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ONE SOURCE OF TRUTH', style: TextStyle(color: NexusStyle.lime, fontSize: 7.5, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        SizedBox(height: 9),
        Text('One ID.\nConnected records.', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900, height: 1.03)),
        SizedBox(height: 7),
        Text('Find a record once. Follow every relationship.', style: TextStyle(color: Colors.white70, fontSize: 9)),
      ]),
    ),
    const SizedBox(height: 16),
    const _DataCard(icon: Icons.person_rounded, color: NexusStyle.blue, title: 'Customer profile', id: 'CUSTOMER ID · KB-2048', detail: 'One customer record connects the active plan, subscription, payment history, complaints and field visits.', links: 'Plan  ·  Payments  ·  Complaints  ·  Visits'),
    const _DataCard(icon: Icons.groups_rounded, color: NexusStyle.violet, title: 'Staff profile', id: 'STAFF ID · ST-001', detail: 'One staff record links role permissions, attendance, shifts, assigned work and collections recorded.', links: 'Permissions  ·  Attendance  ·  Tasks  ·  Collections'),
    const _DataCard(icon: Icons.wifi_rounded, color: NexusStyle.teal, title: 'Plan catalogue', id: 'PLAN CODE · PL-030', detail: 'Plans stay in one catalogue. Customers reference a plan code rather than copied plan text.', links: 'Provider  ·  Speed  ·  Quota  ·  Price'),
    const _DataCard(icon: Icons.account_balance_wallet_rounded, color: NexusStyle.coral, title: 'Money records', id: 'RECEIPT / INVOICE ID', detail: 'Every receipt links to a customer, period, payment method and recorder. Corrections leave an audit trail.', links: 'Receipt  ·  Invoice  ·  Period  ·  Recorded by'),
    const SizedBox(height: 11),
    const Text('DATA GUARDRAILS', style: TextStyle(color: NexusStyle.muted, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1)),
    const SizedBox(height: 7),
    const _Guardrail(title: 'Unique IDs', detail: 'Prevent duplicate customer, staff, plan and receipt records.'),
    const _Guardrail(title: 'Required relationships', detail: 'A payment must reference a valid customer; a task must have a clear owner or unassigned state.'),
    const _Guardrail(title: 'Validate before saving', detail: 'Check mobile numbers, amounts, dates, plan state and permissions.'),
    const _Guardrail(title: 'Keep financial history', detail: 'Use archive, void or reversal workflows instead of silent deletion.'),
    const _Guardrail(title: 'No automatic absence', detail: 'A missed check-in stays pending for review; shift start alone never marks someone absent.'),
    const SizedBox(height: 12),
    const _PreviewDisclaimer(),
  ]);
}

class _DataCard extends StatelessWidget {
  const _DataCard({required this.icon, required this.color, required this.title, required this.id, required this.detail, required this.links});
  final IconData icon;
  final Color color;
  final String title, id, detail, links;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 9),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: dark ? Colors.white24 : const Color(0xFFD4D0C4)))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 3, height: 72, color: color),
        const SizedBox(width: 11),
        Icon(icon, color: color, size: 19),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(id, style: TextStyle(color: color, fontSize: 6.2, fontWeight: FontWeight.w900, letterSpacing: .8)),
          const SizedBox(height: 3),
          Text(title, style: TextStyle(color: _ink(context), fontSize: 10, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(detail, style: const TextStyle(color: NexusStyle.muted, fontSize: 7.7, height: 1.4)),
          const SizedBox(height: 5),
          Text(links, style: TextStyle(color: color, fontSize: 6.8, fontWeight: FontWeight.w900)),
        ])),
      ]),
    );
  }
}

class _Guardrail extends StatelessWidget {
  const _Guardrail({required this.title, required this.detail});
  final String title, detail;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.verified_rounded, color: NexusStyle.teal, size: 16),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: _ink(context), fontSize: 9, fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(detail, style: const TextStyle(color: NexusStyle.muted, fontSize: 8, height: 1.4)),
      ])),
    ]),
  );
}

class _SettingsPage extends StatelessWidget {
  const _SettingsPage();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(17, 12, 17, 30), children: const [
    _ModuleHeader(title: 'Settings', subtitle: 'Account, language and workspace preferences', icon: Icons.settings_rounded, color: NexusStyle.violet),
    SizedBox(height: 14),
    _SettingItem(icon: Icons.language_rounded, title: 'Language', subtitle: 'English · Hindi · Gujarati'),
    _SettingItem(icon: Icons.palette_outlined, title: 'Appearance', subtitle: 'Light and dark themes'),
    _SettingItem(icon: Icons.lock_outline_rounded, title: 'Security', subtitle: 'Password and account access'),
    _SettingItem(icon: Icons.devices_rounded, title: 'Device sessions', subtitle: 'Remembered devices'),
    _SettingItem(icon: Icons.privacy_tip_outlined, title: 'Privacy & location', subtitle: 'Shift-only location consent'),
    _SettingItem(icon: Icons.info_outline_rounded, title: 'About K&B Nexus', subtitle: 'K&B NET SERVICE · © 2026'),
    SizedBox(height: 12),
    _PreviewDisclaimer(),
  ]);
}

class _SettingItem extends StatelessWidget {
  const _SettingItem({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    leading: Container(width: 38, height: 38, decoration: BoxDecoration(color: NexusStyle.lavender, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: NexusStyle.violet, size: 18)),
    title: Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
    subtitle: Text(subtitle, style: const TextStyle(color: NexusStyle.muted, fontSize: 8)),
    trailing: const Icon(Icons.chevron_right_rounded, color: NexusStyle.muted),
  );
}

class _ModuleHeader extends StatelessWidget {
  const _ModuleHeader({required this.title, required this.subtitle, required this.icon, required this.color});
  final String title, subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(children: [
      Container(width: 4, height: 42,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 11),
      Container(width: 34, height: 34,
        decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 17)),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: _ink(context), fontSize: 17, height: 1.05, fontWeight: FontWeight.w900, letterSpacing: -.5)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: NexusStyle.muted, fontSize: 8, height: 1.3)),
      ])),
    ]),
  );
}

class _ModuleHint extends StatelessWidget {
  const _ModuleHint({required this.page});
  final String page;
  @override
  Widget build(BuildContext context) {
    final message = page == 'customers'
      ? 'One customer ID should anchor the plan, payments, complaints and service history.'
      : page == 'payments'
        ? 'Every payment should have a receipt ID, customer reference, method, amount and recorder.'
        : page == 'staff'
          ? 'One staff profile connects permissions, tasks, attendance and field activity.'
          : 'Each record needs a unique ID, a clear status, a responsible owner and a date.';
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(color: NexusStyle.lavender.withValues(alpha: .7), borderRadius: BorderRadius.circular(13)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.lightbulb_outline_rounded, color: NexusStyle.violet, size: 15),
        const SizedBox(width: 8),
        Expanded(child: Text(message, style: const TextStyle(color: NexusStyle.muted, fontSize: 8, height: 1.4))),
      ]),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(25),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16)),
    child: const Column(children: [
      Icon(Icons.manage_search_rounded, color: NexusStyle.violet, size: 30),
      SizedBox(height: 8),
      Text('No matching records', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
      SizedBox(height: 4),
      Text('Try another search or status filter.', style: TextStyle(color: NexusStyle.muted, fontSize: 8)),
    ]),
  );
}

String _moduleDescription(String page) => switch (page) {
  'portal' => 'Customer-facing screens, bookings, requests, content and support in one control centre.',
  'requests' => 'New connection requests and plan changes with trackable customer status.',
  'bookings' => 'Customer bookings with verified mobile numbers, addresses and selected plans.',
  'appointments' => 'Installation visits, call-backs and scheduled service appointments.',
  'reviews' => 'Customer feedback, moderation and follow-up workflow.',
  'offers' => 'Promotions, plan highlights, awards and customer-facing portal content.',
  'support' => 'Customer complaints, help articles, FAQs and policy information.',
  'customers' => 'Search the customer directory and follow each connection history.',
  'staff' => 'Team profiles, roles, shifts and workload in one place.',
  'plans' => 'A clear catalogue of providers, speeds, quotas and monthly prices.',
  'payments' => 'Collections, due amounts and payment receipt history.',
  'complaints' => 'Track customer issues, priority and resolution progress.',
  'tasks' => 'Work assigned across office and field teams.',
  'installations' => 'New connections, upgrades and equipment replacements.',
  'attendance' => 'Shift check-ins, check-outs and pending review records.',
  'invoices' => 'Invoices, tax breakdowns and customer balances.',
  'expenses' => 'Business expenses and finance reporting.',
  'subscriptions' => 'Plan periods, renewals and service status.',
  'visits' => 'Scheduled and completed customer visits.',
  'inventory' => 'Equipment, stock levels and assignments.',
  'calendar' => 'Upcoming work, visits and important dates.',
  'messages' => 'Direct messages and team conversations.',
  'announcements' => 'Official updates for the K&B team.',
  'notifications' => 'Approvals, reminders and operational updates.',
  'audit' => 'A traceable record of important account activity.',
  _ => 'Your K&B workspace at a glance.',
};

Color _featureColor(String page) => switch (page) {
  'customers' => NexusStyle.blue,
  'staff' => NexusStyle.violet,
  'plans' => NexusStyle.teal,
  'payments' => NexusStyle.coral,
  'complaints' => NexusStyle.coral,
  'attendance' => NexusStyle.blue,
  'inventory' => NexusStyle.teal,
  'invoices' => NexusStyle.violet,
  _ => NexusStyle.violet,
};

Color _statusColor(String status) {
  final value = status.toLowerCase();
  if (value.contains('active') || value.contains('present') || value.contains('received') || value.contains('paid') || value.contains('available') || value.contains('completed') || value.contains('in stock') || value == 'today') return NexusStyle.teal;
  if (value.contains('due') || value.contains('open') || value.contains('priority') || value.contains('overdue') || value.contains('pending') || value.contains('low stock') || value.contains('unread')) return NexusStyle.coral;
  if (value.contains('field') || value.contains('progress') || value.contains('scheduled')) return NexusStyle.violet;
  return NexusStyle.blue;
}

void _showRecord(BuildContext context, DemoRecord item, String page, {required VoidCallback onChanged, required bool canEdit}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _RecordDetails(
      item: item,
      page: page,
      canEdit: canEdit,
      onEdit: () => _editDemoRecord(context, page, existing: item, onSaved: onChanged),
      onDelete: () => _deleteDemoRecord(context, page, item, onChanged),
    ),
  );
}

Future<void> _editDemoRecord(BuildContext context, String page, {DemoRecord? existing, required VoidCallback onSaved}) async {
  final title = TextEditingController(text: existing?.title ?? '');
  final ref = TextEditingController(text: existing?.ref ?? '');
  final details = TextEditingController(text: existing?.subtitle ?? '');
  final status = TextEditingController(text: existing?.status ?? 'New');
  final amount = TextEditingController(text: existing?.amount ?? '');
  final formKey = GlobalKey<FormState>();
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        decoration: BoxDecoration(color: Theme.of(sheetContext).colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(25))),
        child: SingleChildScrollView(child: Form(
          key: formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Expanded(child: Text(existing == null ? 'Add new record' : 'Edit record', style: TextStyle(color: _ink(sheetContext), fontSize: 17, fontWeight: FontWeight.w900))),
              IconButton(onPressed: () => Navigator.pop(sheetContext, false), icon: const Icon(Icons.close_rounded)),
            ]),
            const Text('LOCAL SAMPLE DATA · NOT CONNECTED TO LIVE SERVICES', style: TextStyle(color: NexusStyle.muted, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .7)),
            const SizedBox(height: 14),
            _EditorField(label: 'Name / title', controller: title, requiredField: true),
            const SizedBox(height: 9),
            _EditorField(label: 'Reference ID', controller: ref),
            const SizedBox(height: 9),
            _EditorField(label: 'Details', controller: details, maxLines: 2),
            const SizedBox(height: 9),
            _EditorField(label: 'Status', controller: status),
            const SizedBox(height: 9),
            _EditorField(label: 'Amount / extra detail (optional)', controller: amount),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(sheetContext, false), child: const Text('Cancel'))),
              const SizedBox(width: 8),
              Expanded(child: FilledButton.icon(
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  final stamp = DateTime.now().millisecondsSinceEpoch.toString();
                  final recordRef = ref.text.trim().isEmpty ? page.substring(0, page.length > 3 ? 3 : page.length).toUpperCase() + '-' + stamp.substring(stamp.length - 5) : ref.text.trim();
                  final matchingFeatures = nexusFeatures.where((f) => f.id == page);
                  final feature = matchingFeatures.isEmpty ? null : matchingFeatures.first;
                  if (existing == null) {
                    demoRecords.putIfAbsent(page, () => []).insert(0, DemoRecord(
                      title.text.trim(), recordRef, details.text.trim(), status.text.trim().isEmpty ? 'New' : status.text.trim(),
                      feature?.icon ?? Icons.folder_open_rounded, _featureColor(page), amount: amount.text.trim(),
                    ));
                  } else {
                    existing
                      ..title = title.text.trim()
                      ..ref = recordRef
                      ..subtitle = details.text.trim()
                      ..status = status.text.trim().isEmpty ? 'New' : status.text.trim()
                      ..amount = amount.text.trim();
                  }
                  Navigator.pop(sheetContext, true);
                },
                icon: const Icon(Icons.check_rounded, size: 16),
                label: Text(existing == null ? 'Add record' : 'Save changes'),
              )),
            ]),
          ]),
        )),
      ),
    ),
  );
  title.dispose(); ref.dispose(); details.dispose(); status.dispose(); amount.dispose();
  if (saved == true) onSaved();
}

Future<void> _deleteDemoRecord(BuildContext context, String page, DemoRecord item, VoidCallback onChanged) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete sample record?'),
      content: Text('“' + item.title + '” will be removed from this local preview only.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
        FilledButton.tonal(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete sample')),
      ],
    ),
  );
  if (confirmed == true) {
    demoRecords[page]?.remove(item);
    onChanged();
    _toast(context, 'Sample record deleted. No live data was changed.');
  }
}

class _EditorField extends StatelessWidget {
  const _EditorField({required this.label, required this.controller, this.requiredField = false, this.maxLines = 1});
  final String label;
  final TextEditingController controller;
  final bool requiredField;
  final int maxLines;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label.toUpperCase(), style: const TextStyle(color: NexusStyle.muted, fontSize: 7.5, fontWeight: FontWeight.w900, letterSpacing: .65)),
    const SizedBox(height: 5),
    TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: requiredField ? (value) => (value == null || value.trim().isEmpty) ? 'This field is required.' : null : null,
      decoration: const InputDecoration(isDense: true, hintText: 'Enter value'),
    ),
  ]);
}

class _PortalControlPage extends StatelessWidget {
  const _PortalControlPage({required this.onNavigate});
  final ValueChanged<String> onNavigate;
  @override
  Widget build(BuildContext context) {
    final cards = <({String title, String detail, IconData icon, Color color, String page})>[
      (title: 'Home & offers', detail: 'Hero campaign, promotional cards and announcements shown to customers.', icon: Icons.home_rounded, color: NexusStyle.coral, page: 'offers'),
      (title: 'Explore plans', detail: 'Internet, Internet + IPTV and Internet + OTT plan catalogue.', icon: Icons.wifi_rounded, color: NexusStyle.blue, page: 'plans'),
      (title: 'Connection requests', detail: 'New connection and plan-change requests with a customer-facing tracker.', icon: Icons.swap_horiz_rounded, color: NexusStyle.violet, page: 'requests'),
      (title: 'Bookings & appointments', detail: 'Verified mobile, address, requested plan and installation time slots.', icon: Icons.event_available_rounded, color: NexusStyle.teal, page: 'bookings'),
      (title: 'Invoices & notifications', detail: 'Admin payment verification, customer invoice and update history.', icon: Icons.receipt_long_rounded, color: NexusStyle.coral, page: 'invoices'),
      (title: 'Support, FAQs & policies', detail: 'Complaints with router/modem photo evidence, help articles and policies.', icon: Icons.support_agent_rounded, color: NexusStyle.blue, page: 'support'),
      (title: 'Customer reviews', detail: 'Moderate feedback and follow up on customer experience.', icon: Icons.star_rounded, color: NexusStyle.violet, page: 'reviews'),
      (title: 'Awards & connections', detail: 'Original award wall, institution gallery and partner showcase.', icon: Icons.workspace_premium_rounded, color: NexusStyle.coral, page: 'offers'),
      (title: 'AI plan advisor', detail: 'Plan guidance, billing explanations and safe basic Wi-Fi help.', icon: Icons.auto_awesome_rounded, color: NexusStyle.teal, page: 'assistant'),
    ];
    return ListView(padding: const EdgeInsets.fromLTRB(17, 12, 17, 30), children: [
      const _ModuleHeader(title: 'Customer Portal Control', subtitle: 'Manage customer-facing experience from Management Nexus', icon: Icons.web_rounded, color: NexusStyle.violet),
      const SizedBox(height: 13),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [NexusStyle.navy, Color(0xFF51449F), NexusStyle.violet]), borderRadius: BorderRadius.circular(20)),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('CUSTOMER EXPERIENCE · CONNECTED WORKFLOW', style: TextStyle(color: NexusStyle.lime, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1)),
          SizedBox(height: 8),
          Text('One portal.\nA complete service journey.', style: TextStyle(color: Colors.white, fontSize: 22, height: 1.05, fontWeight: FontWeight.w900)),
          SizedBox(height: 6),
          Text('Phone verification → plan discovery → request → appointment → payment verification → invoice and updates.', style: TextStyle(color: Colors.white70, fontSize: 8.5, height: 1.4)),
        ]),
      ),
      const SizedBox(height: 13),
      for (final card in cards) Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).dividerColor)),
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            onTap: () => onNavigate(card.page),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            leading: Container(width: 39, height: 39, decoration: BoxDecoration(color: card.color.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)), child: Icon(card.icon, color: card.color, size: 19)),
            title: Text(card.title, style: TextStyle(color: _ink(context), fontSize: 10, fontWeight: FontWeight.w900)),
            subtitle: Text(card.detail, style: const TextStyle(color: NexusStyle.muted, fontSize: 7.8, height: 1.35)),
            trailing: const Icon(Icons.chevron_right_rounded, color: NexusStyle.muted),
          ),
        ),
      ),
      const SizedBox(height: 6),
      const _PreviewDisclaimer(),
    ]);
  }
}

class _PreviewDisclaimer extends StatelessWidget {
  const _PreviewDisclaimer();
  @override
  Widget build(BuildContext context) => const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(Icons.info_outline_rounded, color: NexusStyle.muted, size: 13),
    SizedBox(width: 6),
    Expanded(child: Text('Sample design data only. No real customer, staff, payment, attendance or finance record is changed.', style: TextStyle(color: NexusStyle.muted, fontSize: 7.5, height: 1.4))),
  ]);
}

Color _ink(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? Colors.white : NexusStyle.ink;

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)));
}


String _initials(String value) {
  final parts = value.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
  if (parts.isEmpty) return 'KB';
  return parts.take(2).map((part) => part.substring(0, 1).toUpperCase()).join();
}

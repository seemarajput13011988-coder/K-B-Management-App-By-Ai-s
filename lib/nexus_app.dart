import 'dart:math' as math;
import 'package:flutter/material.dart';

abstract final class NexusStyle {
  static const ink = Color(0xFF17213A);
  static const muted = Color(0xFF778199);
  static const violet = Color(0xFF6257E8);
  static const blue = Color(0xFF3D9BEA);
  static const coral = Color(0xFFFF765F);
  static const lime = Color(0xFFD9F36A);
  static const teal = Color(0xFF159E91);
  static const canvas = Color(0xFFF4F6FB);
  static const navy = Color(0xFF17213A);
  static const night = Color(0xFF0F1728);
  static const nightSurface = Color(0xFF19243A);
  static const lavender = Color(0xFFF0EEFF);
  static const mint = Color(0xFFE4F7F1);
  static const peach = Color(0xFFFFEAE5);
  static const sky = Color(0xFFE8F4FF);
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
    final scheme = ColorScheme.fromSeed(seedColor: NexusStyle.violet, brightness: brightness)
        .copyWith(primary: NexusStyle.violet, secondary: NexusStyle.blue, surface: dark ? NexusStyle.nightSurface : Colors.white);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? NexusStyle.night : NexusStyle.canvas,
      dividerColor: dark ? Colors.white12 : const Color(0xFFE8EBF3),
      splashFactory: InkSparkle.splashFactory,
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        backgroundColor: dark ? NexusStyle.nightSurface : Colors.white,
        indicatorColor: dark ? NexusStyle.violet.withValues(alpha: .25) : NexusStyle.lavender,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
          fontSize: 10,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
        )),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF222E45) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        hintStyle: const TextStyle(color: NexusStyle.muted, fontSize: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: NexusStyle.violet, width: 1.4)),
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
  void dispose() {
    user.dispose();
    password.dispose();
    super.dispose();
  }

  void _enter() {
    final name = user.text.trim();
    if (name.isEmpty) {
      _toast(context, 'Enter your preview account name.');
      return;
    }
    widget.onEnter(name, role);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(23, 19, 23, 22),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 41),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const NexusMark(size: 45),
                    const SizedBox(width: 11),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('K&B NEXUS', style: TextStyle(color: _ink(context), fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.1)),
                      const Text('MANAGEMENT COMMAND', style: TextStyle(color: NexusStyle.muted, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
                    ]),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Preview information',
                      onPressed: () => _toast(context, 'This is a local design preview, not a real sign-in.'),
                      icon: const Icon(Icons.info_outline_rounded),
                    ),
                  ]),
                  const SizedBox(height: 24),
                  const _LoginVisual(),
                  const SizedBox(height: 25),
                  Text('Everything,\nin its right place.', style: TextStyle(color: _ink(context), fontSize: 34, height: 1.02, letterSpacing: -1.7, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  const Text('A clearer command centre for K&B NET SERVICE.', style: TextStyle(color: NexusStyle.muted, fontSize: 12)),
                  const SizedBox(height: 22),
                  const _FieldCaption('WORKSPACE ACCESS'),
                  const SizedBox(height: 9),
                  Row(children: [
                    _RoleChoice(title: 'Administrator', detail: 'Full control', icon: Icons.shield_rounded, selected: role == 'admin', onTap: () => setState(() => role = 'admin')),
                    const SizedBox(width: 10),
                    _RoleChoice(title: 'Staff member', detail: 'Daily operations', icon: Icons.badge_rounded, selected: role == 'staff', onTap: () => setState(() => role = 'staff')),
                  ]),
                  const SizedBox(height: 17),
                  const _FieldCaption('ACCOUNT NAME'),
                  const SizedBox(height: 7),
                  TextField(
                    controller: user,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline_rounded, color: NexusStyle.violet), hintText: 'Your K&B account name'),
                  ),
                  const SizedBox(height: 13),
                  const _FieldCaption('PASSWORD'),
                  const SizedBox(height: 7),
                  TextField(
                    controller: password,
                    obscureText: !visible,
                    onSubmitted: (_) => _enter(),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline_rounded, color: NexusStyle.violet),
                      hintText: 'Preview only — no password required',
                      suffixIcon: IconButton(onPressed: () => setState(() => visible = !visible), icon: Icon(visible ? Icons.visibility_off_rounded : Icons.visibility_rounded)),
                    ),
                  ),
                  Row(children: [
                    Checkbox(value: remember, activeColor: NexusStyle.violet, visualDensity: VisualDensity.compact, onChanged: (value) => setState(() => remember = value ?? false)),
                    const Expanded(child: Text('Remember this device', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: NexusStyle.muted, fontSize: 10))),
                    TextButton(
                      style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 4)),
                      onPressed: () => _toast(context, 'Account recovery will be connected after design approval.'),
                      child: const Text('Account help', style: TextStyle(fontSize: 10)),
                    ),
                  ]),
                  const SizedBox(height: 7),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      key: const ValueKey('enter-workspace'),
                      onPressed: _enter,
                      style: FilledButton.styleFrom(backgroundColor: NexusStyle.violet, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)), elevation: 2),
                      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('Open demo workspace', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward_rounded, size: 17),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 13),
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(color: dark ? Colors.white.withValues(alpha: .06) : NexusStyle.lavender, borderRadius: BorderRadius.circular(13)),
                    child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.info_outline_rounded, color: NexusStyle.violet, size: 15),
                      SizedBox(width: 8),
                      Expanded(child: Text('DESIGN PREVIEW ONLY  ·  Sample records are used. This screen does not authenticate a real K&B account or connect to live services.', style: TextStyle(color: NexusStyle.muted, fontSize: 8.5, height: 1.45, fontWeight: FontWeight.w700))),
                    ]),
                  ),
                  const SizedBox(height: 17),
                  const Center(child: Text('K&B NET SERVICE  ·  © 2026', style: TextStyle(color: NexusStyle.muted, fontSize: 8, letterSpacing: 1.2, fontWeight: FontWeight.w800))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginVisual extends StatelessWidget {
  const _LoginVisual();
  @override
  Widget build(BuildContext context) => Container(
    height: 150,
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(25),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF151D3B), Color(0xFF443E9B), Color(0xFF6D67EF)]),
    ),
    child: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _OrbitPainter())),
      const Positioned(left: 19, top: 20, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ONE CONNECTED BUSINESS', style: TextStyle(color: NexusStyle.lime, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.7)),
        SizedBox(height: 9),
        Text('People. Service.\nMomentum.', style: TextStyle(color: Colors.white, fontSize: 23, height: 1.03, letterSpacing: -.7, fontWeight: FontWeight.w900)),
        SizedBox(height: 7),
        Text('A BETTER WAY TO RUN THE EVERYDAY', style: TextStyle(color: Colors.white70, fontSize: 7.5, letterSpacing: .8)),
      ])),
      Positioned(right: 20, bottom: 18, child: Container(width: 64, height: 64, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .12), border: Border.all(color: Colors.white30)), child: const Icon(Icons.hub_rounded, color: Colors.white, size: 31))),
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
      color: selected ? NexusStyle.lavender : Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: selected ? NexusStyle.violet : Theme.of(context).dividerColor, width: selected ? 1.4 : 1)),
          child: Row(children: [
            Icon(icon, color: NexusStyle.violet, size: 19),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: selected ? NexusStyle.violet : _ink(context), fontSize: 9, fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text(detail, style: const TextStyle(color: NexusStyle.muted, fontSize: 7.5)),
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
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [NexusStyle.navy, NexusStyle.violet, NexusStyle.blue]),
      borderRadius: BorderRadius.circular(size * .3),
      boxShadow: [BoxShadow(color: NexusStyle.violet.withValues(alpha: .18), blurRadius: size * .3, offset: Offset(0, size * .1))],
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
      role: widget.role,
      name: widget.name,
      selected: page,
      onSelect: (id) { Navigator.pop(sheetContext); _select(id); },
      onSignOut: () { Navigator.pop(sheetContext); widget.onSignOut(); },
    ),
  );

  void _openSearch() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _GlobalSearch(
      role: widget.role,
      onSelect: (id) { Navigator.pop(sheetContext); _select(id); },
    ),
  );

  @override
  Widget build(BuildContext context) {
    const navItems = ['home', 'customers', 'tasks', 'payments'];
    final navIndex = navItems.indexOf(page);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          _NexusTopBar(
            name: widget.name,
            role: widget.role,
            onMenu: _openMenu,
            onSearch: _openSearch,
            onNotifications: () => _select('notifications'),
            onTheme: widget.onTheme,
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(position: Tween<Offset>(begin: const Offset(.018, 0), end: Offset.zero).animate(animation), child: child),
              ),
              child: page == 'home'
                ? NexusDashboard(
                    key: const ValueKey('home'),
                    name: widget.name,
                    onNavigate: _select,
                    onMenu: _openMenu,
                    onAssistant: () => _select('assistant'),
                  )
                : NexusModulePage(key: ValueKey(page), page: page, role: widget.role, onMenu: _openMenu, onNavigate: _select),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navIndex < 0 ? 4 : navIndex,
        onDestinationSelected: (index) {
          if (index == 4) { _openMenu(); } else { _select(navItems[index]); }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.people_alt_outlined), selectedIcon: Icon(Icons.people_alt_rounded), label: 'Customers'),
          NavigationDestination(icon: Icon(Icons.task_alt_outlined), selectedIcon: Icon(Icons.task_alt_rounded), label: 'Work'),
          NavigationDestination(icon: Icon(Icons.payments_outlined), selectedIcon: Icon(Icons.payments_rounded), label: 'Finance'),
          NavigationDestination(icon: Icon(Icons.apps_rounded), label: 'More'),
        ],
      ),
      floatingActionButton: page == 'home'
        ? FloatingActionButton.extended(
            key: const ValueKey('nexus-ai-shortcut'),
            onPressed: () => _select('assistant'),
            backgroundColor: NexusStyle.violet,
            foregroundColor: Colors.white,
            elevation: 3,
            icon: const Icon(Icons.auto_awesome_rounded, size: 17),
            label: const Text('Nexus AI', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10)),
          )
        : null,
    );
  }
}

class _NexusTopBar extends StatelessWidget {
  const _NexusTopBar({required this.name, required this.role, required this.onMenu, required this.onSearch, required this.onNotifications, required this.onTheme});
  final String name, role;
  final VoidCallback onMenu, onSearch, onNotifications, onTheme;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(13, 7, 13, 7),
    child: Row(children: [
      IconButton(
        key: const ValueKey('nexus-menu-button'),
        tooltip: 'Open app menu',
        onPressed: onMenu,
        style: IconButton.styleFrom(fixedSize: const Size(39, 39), backgroundColor: Theme.of(context).colorScheme.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
        icon: const Icon(Icons.menu_rounded),
      ),
      const SizedBox(width: 7),
      const NexusMark(size: 36),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('K&B NEXUS', style: TextStyle(color: _ink(context), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .9)),
        Text(role == 'admin' ? 'ADMIN COMMAND' : 'TEAM WORKSPACE', style: const TextStyle(color: NexusStyle.muted, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .9)),
      ])),
      _RoundAction(icon: Icons.search_rounded, tooltip: 'Search records', onTap: onSearch),
      const SizedBox(width: 4),
      _RoundAction(icon: Theme.of(context).brightness == Brightness.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, tooltip: 'Switch appearance', onTap: onTheme),
      const SizedBox(width: 4),
      _RoundAction(icon: Icons.notifications_none_rounded, tooltip: 'Notifications', onTap: onNotifications),
    ]),
  );
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onTap,
    style: IconButton.styleFrom(fixedSize: const Size(37, 37), padding: EdgeInsets.zero, backgroundColor: Theme.of(context).colorScheme.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
    icon: Icon(icon, size: 18),
  );
}

class NexusDashboard extends StatelessWidget {
  const NexusDashboard({super.key, required this.name, required this.onNavigate, required this.onMenu, required this.onAssistant});
  final String name;
  final ValueChanged<String> onNavigate;
  final VoidCallback onMenu, onAssistant;

  @override
  Widget build(BuildContext context) {
    final firstName = name.trim().split(RegExp(r'\\s+')).first;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 390;
      return ListView(
        key: const PageStorageKey('nexus-dashboard'),
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 112),
        children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFF35C6A2), shape: BoxShape.circle)),
                const SizedBox(width: 6),
                const Text('THURSDAY  ·  17 DECEMBER', style: TextStyle(color: NexusStyle.muted, fontSize: 7.5, fontWeight: FontWeight.w900, letterSpacing: 1.15)),
              ]),
              const SizedBox(height: 7),
              Text('Good afternoon, $firstName', style: TextStyle(color: _ink(context), fontSize: compact ? 18 : 20, fontWeight: FontWeight.w900, letterSpacing: -.65)),
              const SizedBox(height: 2),
              const Text('Let’s move business forward.', style: TextStyle(color: NexusStyle.muted, fontSize: 9.5)),
            ])),
            InkWell(
              onTap: onMenu,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [Color(0xFF907EFF), Color(0xFFF08CB8)]), boxShadow: [BoxShadow(color: const Color(0xFF8976EB).withValues(alpha: .2), blurRadius: 13, offset: const Offset(0, 5))]),
                child: Container(width: 38, height: 38, decoration: BoxDecoration(shape: BoxShape.circle, color: dark ? NexusStyle.nightSurface : Colors.white), alignment: Alignment.center, child: Text(_initials(firstName), style: const TextStyle(color: NexusStyle.violet, fontSize: 10, fontWeight: FontWeight.w900))),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          _NexusCommandCenter(onNavigate: onNavigate),
          const SizedBox(height: 18),
          Row(children: [
            const Expanded(child: _NexusSectionTitle(kicker: 'AT A GLANCE', title: 'Business pulse')),
            TextButton(onPressed: () => onNavigate('data'), child: const Text('Insights  ↗', style: TextStyle(color: NexusStyle.violet, fontSize: 8.5, fontWeight: FontWeight.w900))),
          ]),
          const SizedBox(height: 9),
          Row(children: [
            Expanded(child: _NexusMiniMetric(value: '1,284', label: 'CUSTOMERS', note: '+18 this month', icon: Icons.groups_rounded, accent: const Color(0xFF6F61E8), tint: const Color(0xFFEDEAFF))),
            const SizedBox(width: 8),
            Expanded(child: _NexusMiniMetric(value: '1,172', label: 'CONNECTED', note: '91.3% active', icon: Icons.wifi_tethering_rounded, accent: const Color(0xFF18A999), tint: const Color(0xFFE2F8F3))),
            const SizedBox(width: 8),
            Expanded(child: _NexusMiniMetric(value: '₹18.4k', label: 'COLLECTED', note: 'Today · demo', icon: Icons.currency_rupee_rounded, accent: const Color(0xFFEB875F), tint: const Color(0xFFFFEEE7))),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            const Expanded(child: _NexusSectionTitle(kicker: 'MOVE QUICKLY', title: 'Your shortcuts')),
            TextButton(onPressed: onMenu, child: const Text('All features  ↗', style: TextStyle(color: NexusStyle.violet, fontSize: 8.5, fontWeight: FontWeight.w900))),
          ]),
          const SizedBox(height: 9),
          GridView.count(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 9,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: compact ? .83 : .96,
            children: [
              _NexusShortcut(icon: Icons.person_add_alt_1_rounded, label: 'Customer', tone: const Color(0xFF695BE4), onTap: () => onNavigate('customers')),
              _NexusShortcut(icon: Icons.badge_rounded, label: 'Team', tone: const Color(0xFF319BCB), onTap: () => onNavigate('staff')),
              _NexusShortcut(icon: Icons.receipt_long_rounded, label: 'Invoice', tone: const Color(0xFFE27A91), onTap: () => onNavigate('invoices')),
              _NexusShortcut(icon: Icons.auto_awesome_rounded, label: 'Nexus AI', tone: const Color(0xFF19A88E), onTap: onAssistant),
            ],
          ),
          const SizedBox(height: 20),
          Row(children: [
            const Expanded(child: _NexusSectionTitle(kicker: 'REVENUE TRACKER', title: 'Collection rhythm')),
            Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: dark ? const Color(0xFF34314D) : const Color(0xFFF0EDFF), borderRadius: BorderRadius.circular(20)), child: const Text('THIS WEEK', style: TextStyle(color: NexusStyle.violet, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .8))),
          ]),
          const SizedBox(height: 9),
          _NexusRevenuePanel(onTap: () => onNavigate('payments')),
          const SizedBox(height: 20),
          Row(children: [
            const Expanded(child: _NexusSectionTitle(kicker: 'PRIORITY INBOX', title: 'Needs your attention')),
            TextButton(onPressed: () => onNavigate('tasks'), child: const Text('View queue  ↗', style: TextStyle(color: NexusStyle.violet, fontSize: 8.5, fontWeight: FontWeight.w900))),
          ]),
          const SizedBox(height: 8),
          _NexusPriorityTile(
            icon: Icons.account_balance_wallet_rounded,
            accent: const Color(0xFFE47E6D),
            tag: 'PAYMENT DUE',
            title: 'Payment follow-up',
            detail: 'Amit Prajapati  ·  KB-2037',
            trailing: '₹549',
            onTap: () => onNavigate('payments'),
          ),
          _NexusPriorityTile(
            icon: Icons.wifi_tethering_error_rounded,
            accent: const Color(0xFF816BEE),
            tag: 'OPEN TICKET',
            title: 'Service complaint',
            detail: 'Mehul Parmar  ·  Speed fluctuation',
            trailing: 'HIGH',
            onTap: () => onNavigate('complaints'),
          ),
          _NexusPriorityTile(
            icon: Icons.home_repair_service_rounded,
            accent: const Color(0xFF399BCC),
            tag: 'UPCOMING',
            title: 'Installation visit',
            detail: 'Harsh Solanki  ·  Odhav',
            trailing: '10:00 AM',
            onTap: () => onNavigate('installations'),
          ),
          const SizedBox(height: 18),
          _NexusTeamStrip(onTap: () => onNavigate('attendance')),
          const SizedBox(height: 15),
          InkWell(
            onTap: onAssistant,
            borderRadius: BorderRadius.circular(19),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF25224B), Color(0xFF5144A8), Color(0xFF7563DF)]),
                borderRadius: BorderRadius.circular(19),
                boxShadow: [BoxShadow(color: const Color(0xFF6752E8).withValues(alpha: .17), blurRadius: 17, offset: const Offset(0, 8))],
              ),
              child: Row(children: [
                Container(width: 39, height: 39, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .13), borderRadius: BorderRadius.circular(13), border: Border.all(color: Colors.white24)), child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFFD8F27B), size: 19)),
                const SizedBox(width: 11),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('YOUR OPERATIONS CO-PILOT', style: TextStyle(color: Color(0xFFD8F27B), fontSize: 6.8, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                  SizedBox(height: 4),
                  Text('Make the next move clear.', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
                  SizedBox(height: 2),
                  Text('Ask Nexus to explain your business snapshot.', style: TextStyle(color: Colors.white70, fontSize: 7.5)),
                ])),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          const Center(child: Text('K&B NET SERVICE  ·  © 2026', style: TextStyle(color: NexusStyle.muted, fontSize: 7, fontWeight: FontWeight.w800, letterSpacing: 1))),
        ],
      );
    });
  }
}

String _initials(String value) => value.trim().split(RegExp(r'\\s+')).map((part) => part.isEmpty ? '' : part[0]).join().toUpperCase();

class _NexusSectionTitle extends StatelessWidget {
  const _NexusSectionTitle({required this.kicker, required this.title});
  final String kicker, title;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(kicker, style: const TextStyle(color: NexusStyle.muted, fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
    const SizedBox(height: 3),
    Text(title, style: TextStyle(color: _ink(context), fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: -.35)),
  ]);
}

class _NexusCommandCenter extends StatelessWidget {
  const _NexusCommandCenter({required this.onNavigate});
  final ValueChanged<String> onNavigate;
  @override
  Widget build(BuildContext context) => Container(
    height: 205,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(25),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF201B4D), Color(0xFF4537A5), Color(0xFF8260E5), Color(0xFFB86FCB)]),
      boxShadow: [BoxShadow(color: const Color(0xFF6F5CE8).withValues(alpha: .28), blurRadius: 23, offset: const Offset(0, 11))],
    ),
    child: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _NexusOrbitalPainter())),
      Positioned(right: -27, top: -40, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Colors.white.withValues(alpha: .17), Colors.white.withValues(alpha: 0)])))),
      Positioned(left: 17, right: 16, top: 16, child: Row(children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .13), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white24)), child: const Row(children: [Icon(Icons.hub_rounded, color: Color(0xFFD9F27A), size: 11), SizedBox(width: 5), Text('NEXUS COMMAND CENTRE', style: TextStyle(color: Colors.white, fontSize: 6.3, fontWeight: FontWeight.w900, letterSpacing: .9))])),
        const Spacer(),
        const Text('LIVE PREVIEW', style: TextStyle(color: Colors.white60, fontSize: 6.2, fontWeight: FontWeight.w800, letterSpacing: .8)),
      ])),
      Positioned(left: 18, top: 61, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Text('Your network.', style: TextStyle(color: Colors.white, fontSize: 24, height: 1, letterSpacing: -.9, fontWeight: FontWeight.w900)),
        SizedBox(height: 3),
        Text('Under control.', style: TextStyle(color: Color(0xFFE0D9FF), fontSize: 24, height: 1, letterSpacing: -.9, fontWeight: FontWeight.w900)),
        SizedBox(height: 8),
        Text('PEOPLE  ·  SERVICE  ·  MOMENTUM', style: TextStyle(color: Colors.white70, fontSize: 6.5, fontWeight: FontWeight.w800, letterSpacing: .65)),
      ])),
      Positioned(right: 18, bottom: 16, child: _NexusGauge()),
      Positioned(left: 17, bottom: 16, child: InkWell(
        onTap: () => onNavigate('data'),
        borderRadius: BorderRadius.circular(12),
        child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .13), borderRadius: BorderRadius.circular(11), border: Border.all(color: Colors.white24)), child: const Row(children: [Text('OPEN BUSINESS INSIGHTS', style: TextStyle(color: Colors.white, fontSize: 6.2, fontWeight: FontWeight.w900, letterSpacing: .7)), SizedBox(width: 6), Icon(Icons.arrow_outward_rounded, color: Color(0xFFD9F27A), size: 11)])),
      )),
    ]),
  );
}

class _NexusGauge extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(width: 67, height: 67, child: CustomPaint(
    painter: _NexusGaugePainter(),
    child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text('91%', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: -.6)),
      Text('CONNECTED', style: TextStyle(color: Colors.white70, fontSize: 5.5, fontWeight: FontWeight.w900, letterSpacing: .65)),
    ]),
  ));
}

class _NexusGaugePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final base = Paint()..color = Colors.white.withValues(alpha: .18)..style = PaintingStyle.stroke..strokeWidth = 5;
    final value = Paint()..shader = const SweepGradient(colors: [Color(0xFFB9F77A), Color(0xFF62E1CB), Color(0xFFB9F77A)]).createShader(rect)..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round;
    canvas.drawCircle(rect.center, size.width * .43, base);
    canvas.drawArc(Rect.fromCircle(center: rect.center, radius: size.width * .43), -math.pi / 2, math.pi * 2 * .91, false, value);
  }
  @override
  bool shouldRepaint(covariant _NexusGaugePainter oldDelegate) => false;
}

class _NexusOrbitalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .77, size.height * .53);
    for (var i = 0; i < 4; i++) {
      final rect = Rect.fromCenter(center: center, width: 95 + i * 33, height: 38 + i * 26);
      final paint = Paint()..color = Colors.white.withValues(alpha: .13 - i * .018)..style = PaintingStyle.stroke..strokeWidth = 1;
      canvas.drawOval(rect, paint);
    }
    final points = [Offset(size.width * .66, size.height * .29), Offset(size.width * .84, size.height * .65), Offset(size.width * .93, size.height * .35), Offset(size.width * .73, size.height * .79)];
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 2.4 + (i.isEven ? 1 : 0), Paint()..color = i.isOdd ? const Color(0xFFD9F27A) : const Color(0xFF79D7FF));
      canvas.drawCircle(points[i], 6, Paint()..color = (i.isOdd ? const Color(0xFFD9F27A) : const Color(0xFF79D7FF)).withValues(alpha: .15));
    }
  }
  @override
  bool shouldRepaint(covariant _NexusOrbitalPainter oldDelegate) => false;
}

class _NexusMiniMetric extends StatelessWidget {
  const _NexusMiniMetric({required this.value, required this.label, required this.note, required this.icon, required this.accent, required this.tint});
  final String value, label, note;
  final IconData icon;
  final Color accent, tint;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(10, 11, 8, 10),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: Theme.of(context).dividerColor), boxShadow: [BoxShadow(color: accent.withValues(alpha: .045), blurRadius: 12, offset: const Offset(0, 5))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 27, height: 27, decoration: BoxDecoration(gradient: LinearGradient(colors: [tint, tint.withValues(alpha: .65)]), borderRadius: BorderRadius.circular(9)), child: Icon(icon, color: accent, size: 14)),
      const SizedBox(height: 9),
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: TextStyle(color: _ink(context), fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: -.7))),
      const SizedBox(height: 3),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: accent, fontSize: 6.4, fontWeight: FontWeight.w900, letterSpacing: .6)),
      const SizedBox(height: 4),
      Text(note, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: NexusStyle.muted, fontSize: 6.4)),
    ]),
  );
}

class _NexusShortcut extends StatelessWidget {
  const _NexusShortcut({required this.icon, required this.label, required this.tone, required this.onTap});
  final IconData icon;
  final String label;
  final Color tone;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Column(children: [
        Expanded(child: Container(
          width: double.infinity,
          decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [tone.withValues(alpha: .17), tone.withValues(alpha: .055)]), borderRadius: BorderRadius.circular(16), border: Border.all(color: tone.withValues(alpha: .12))),
          child: Stack(alignment: Alignment.center, children: [
            Positioned(right: 7, top: 6, child: Icon(Icons.north_east_rounded, color: tone.withValues(alpha: .45), size: 10)),
            Icon(icon, color: tone, size: 22),
          ]),
        )),
        const SizedBox(height: 6),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: _ink(context), fontSize: 7.1, fontWeight: FontWeight.w800)),
      ]),
    ),
  );
}

class _NexusRevenuePanel extends StatelessWidget {
  const _NexusRevenuePanel({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 12),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: Theme.of(context).dividerColor), boxShadow: [BoxShadow(color: const Color(0xFF6455CC).withValues(alpha: .04), blurRadius: 17, offset: const Offset(0, 7))]),
      child: Column(children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('₹ 1,24,860', style: TextStyle(color: _ink(context), fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.8)),
            const SizedBox(height: 2),
            const Text('TOTAL COLLECTION  ·  SAMPLE FIGURES', style: TextStyle(color: NexusStyle.muted, fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: .7)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFE5F8F1), borderRadius: BorderRadius.circular(20)), child: const Text('↗  12.4%', style: TextStyle(color: Color(0xFF159B80), fontSize: 7, fontWeight: FontWeight.w900))),
        ]),
        const SizedBox(height: 13),
        SizedBox(height: 94, width: double.infinity, child: CustomPaint(painter: _NexusRevenuePainter())),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: ['FRI', 'SAT', 'SUN', 'MON', 'TUE', 'WED', 'THU'].map((d) => Text(d, style: const TextStyle(color: NexusStyle.muted, fontSize: 6.2, fontWeight: FontWeight.w800))).toList()),
      ]),
    ),
  );
}

class _NexusRevenuePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const values = [0.42, 0.61, 0.47, 0.73, 0.58, 0.92, 0.79];
    const pending = [0.18, 0.29, 0.24, 0.31, 0.22, 0.34, 0.27];
    final grid = Paint()..color = const Color(0xFF8B87AE).withValues(alpha: .12)..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = size.height * (.2 + i * .31);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final slot = size.width / values.length;
    for (var i = 0; i < values.length; i++) {
      final x = slot * i + slot * .25;
      final barW = slot * .28;
      final baseY = size.height - 2;
      final h = size.height * .77 * values[i];
      final p = size.height * .77 * pending[i];
      final rect = RRect.fromRectAndRadius(Rect.fromLTWH(x, baseY - h, barW, h), const Radius.circular(5));
      final shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: i == 5 ? const [Color(0xFFAB8CFF), Color(0xFF6555E7)] : const [Color(0xFF8D80ED), Color(0xFFC5BDFB)]).createShader(rect.outerRect);
      canvas.drawRRect(rect, Paint()..shader = shader);
      final pRect = RRect.fromRectAndRadius(Rect.fromLTWH(x + barW + 3, baseY - p, barW * .62, p), const Radius.circular(4));
      canvas.drawRRect(pRect, Paint()..color = const Color(0xFFF3A0BE).withValues(alpha: .88));
      if (i == 5) {
        canvas.drawCircle(Offset(x + barW / 2, baseY - h - 6), 3, Paint()..color = const Color(0xFF6555E7));
        canvas.drawCircle(Offset(x + barW / 2, baseY - h - 6), 6, Paint()..color = const Color(0xFF6555E7).withValues(alpha: .13));
      }
    }
  }
  @override
  bool shouldRepaint(covariant _NexusRevenuePainter oldDelegate) => false;
}

class _NexusPriorityTile extends StatelessWidget {
  const _NexusPriorityTile({required this.icon, required this.accent, required this.tag, required this.title, required this.detail, required this.trailing, required this.onTap});
  final IconData icon;
  final Color accent;
  final String tag, title, detail, trailing;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).dividerColor)),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10), child: Row(children: [
          Container(width: 37, height: 37, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [accent.withValues(alpha: .2), accent.withValues(alpha: .06)]), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: accent, size: 17)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tag, style: TextStyle(color: accent, fontSize: 6.3, fontWeight: FontWeight.w900, letterSpacing: .8)),
            const SizedBox(height: 3),
            Text(title, style: TextStyle(color: _ink(context), fontSize: 9, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: NexusStyle.muted, fontSize: 7.2)),
          ])),
          const SizedBox(width: 7),
          Text(trailing, style: TextStyle(color: _ink(context), fontSize: 8, fontWeight: FontWeight.w900)),
          const SizedBox(width: 3),
          const Icon(Icons.chevron_right_rounded, color: NexusStyle.muted, size: 15),
        ])),
      ),
    ),
  );
}

class _NexusTeamStrip extends StatelessWidget {
  const _NexusTeamStrip({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(19),
    child: Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: Theme.of(context).brightness == Brightness.dark ? const [Color(0xFF27263F), Color(0xFF302D50)] : const [Color(0xFFF2F0FF), Color(0xFFFFF0F6)]), borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFF8E7DF1).withValues(alpha: .16))),
      child: Row(children: [
        Stack(children: const [
          _NexusTeamAvatar(initials: 'KP', color: Color(0xFF7563E6)),
          Padding(padding: EdgeInsets.only(left: 22), child: _NexusTeamAvatar(initials: 'DS', color: Color(0xFF39A5D4))),
          Padding(padding: EdgeInsets.only(left: 44), child: _NexusTeamAvatar(initials: 'RP', color: Color(0xFFE781A4))),
        ]),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Your team is moving', style: TextStyle(color: _ink(context), fontSize: 9, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          const Text('6 on duty  ·  1 office  ·  1 pending review', style: TextStyle(color: NexusStyle.muted, fontSize: 7)),
        ])),
        const Icon(Icons.arrow_forward_rounded, color: NexusStyle.violet, size: 17),
      ]),
    ),
  );
}

class _NexusTeamAvatar extends StatelessWidget {
  const _NexusTeamAvatar({required this.initials, required this.color});
  final String initials;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(width: 32, height: 32, decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [color, color.withValues(alpha: .7)]), border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2), boxShadow: [BoxShadow(color: color.withValues(alpha: .18), blurRadius: 7, offset: const Offset(0, 3))]), alignment: Alignment.center, child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.w900)));
}

class _CommandHero extends StatelessWidget {
  const _CommandHero();
  @override
  Widget build(BuildContext context) => Container(
    height: 169,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(23),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF17213A), Color(0xFF302F70), Color(0xFF6158D7)]),
      boxShadow: [BoxShadow(color: NexusStyle.violet.withValues(alpha: .18), blurRadius: 18, offset: const Offset(0, 8))],
    ),
    child: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _CommandPainter())),
      const Positioned(left: 17, top: 17, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('K&B  /  OPERATIONS OVERVIEW', style: TextStyle(color: NexusStyle.lime, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        SizedBox(height: 10),
        Text('Your network.\nUnder control.', style: TextStyle(color: Colors.white, fontSize: 25, height: 1.02, letterSpacing: -.8, fontWeight: FontWeight.w900)),
        SizedBox(height: 9),
        Text('People, plans and service — in one view.', style: TextStyle(color: Colors.white70, fontSize: 8.5)),
      ])),
      Positioned(right: 14, bottom: 14, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .13), borderRadius: BorderRadius.circular(11), border: Border.all(color: Colors.white24)),
        child: const Row(children: [Icon(Icons.bolt_rounded, color: NexusStyle.lime, size: 13), SizedBox(width: 5), Text('DAILY SNAPSHOT', style: TextStyle(color: Colors.white, fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: .8))]),
      )),
    ]),
  );
}

class _CommandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = Colors.white.withValues(alpha: .12)..style = PaintingStyle.stroke..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final path = Path()
        ..moveTo(size.width * .57, size.height * (.15 + i * .18))
        ..cubicTo(size.width * .68, size.height * .08, size.width * .77, size.height * .92, size.width * 1.05, size.height * (.24 + i * .1));
      canvas.drawPath(path, line);
    }
    final points = [Offset(size.width * .65, size.height * .22), Offset(size.width * .77, size.height * .65), Offset(size.width * .91, size.height * .36)];
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 3.2, Paint()..color = i == 1 ? NexusStyle.lime : NexusStyle.blue);
    }
  }
  @override
  bool shouldRepaint(covariant _CommandPainter oldDelegate) => false;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.number, required this.label, required this.delta, required this.tint, required this.accent, required this.icon});
  final String number, label, delta;
  final Color tint, accent;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(10, 11, 8, 10),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).dividerColor)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 25, height: 25, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: accent, size: 14)),
      const SizedBox(height: 8),
      Text(number, style: TextStyle(color: _ink(context), fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -.7)),
      const SizedBox(height: 2),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: NexusStyle.muted, fontSize: 6.6, fontWeight: FontWeight.w900, letterSpacing: .55)),
      const SizedBox(height: 5),
      Text(delta, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: accent, fontSize: 6.8, fontWeight: FontWeight.w800)),
    ]),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.action, required this.onTap});
  final String title, action;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: TextStyle(color: _ink(context), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .65))),
    TextButton(onPressed: onTap, style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 5)), child: Text(action, style: const TextStyle(color: NexusStyle.violet, fontSize: 8, fontWeight: FontWeight.w900))),
  ]);
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Column(children: [
      Container(width: 46, height: 44, decoration: BoxDecoration(color: color.withValues(alpha: .11), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 20)),
      const SizedBox(height: 6),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: _ink(context), fontSize: 7.2, fontWeight: FontWeight.w800)),
    ]),
  );
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({required this.icon, required this.color, required this.title, required this.detail, required this.meta, required this.tag, required this.onTap});
  final IconData icon;
  final Color color;
  final String title, detail, meta, tag;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 7),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: Theme.of(context).dividerColor)),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15), child: Padding(
      padding: const EdgeInsets.all(10),
      child: Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: color, size: 17)),
        const SizedBox(width: 9),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: _ink(context), fontSize: 9, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: NexusStyle.muted, fontSize: 7.5)),
          const SizedBox(height: 5),
          Text(tag, style: TextStyle(color: color, fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: .55)),
        ])),
        const SizedBox(width: 5),
        Text(meta, textAlign: TextAlign.right, style: TextStyle(color: _ink(context), fontSize: 7.5, fontWeight: FontWeight.w800)),
        const Icon(Icons.chevron_right_rounded, color: NexusStyle.muted, size: 16),
      ]),
    )),
  );
}

class _TeamPulse extends StatelessWidget {
  const _TeamPulse({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(17),
    child: Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: Theme.of(context).dividerColor)),
      child: Row(children: [
        const _Avatar(initials: 'KP', color: NexusStyle.violet),
        const SizedBox(width: 6),
        const _Avatar(initials: 'DS', color: NexusStyle.blue),
        const SizedBox(width: 6),
        const _Avatar(initials: 'RP', color: NexusStyle.coral),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('4 team members', style: TextStyle(color: _ink(context), fontSize: 9, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          const Text('2 on field  ·  1 at office  ·  1 pending', style: TextStyle(color: NexusStyle.muted, fontSize: 7.4)),
        ])),
        const Icon(Icons.arrow_forward_ios_rounded, color: NexusStyle.muted, size: 13),
      ]),
    ),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, required this.color});
  final String initials;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 31,
    height: 31,
    decoration: BoxDecoration(color: color.withValues(alpha: .13), shape: BoxShape.circle, border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2)),
    alignment: Alignment.center,
    child: Text(initials, style: TextStyle(color: color, fontSize: 7, fontWeight: FontWeight.w900)),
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
    final items = nexusFeatures.where((item) =>
      (widget.role == 'admin' || !item.adminOnly) &&
      (item.title + ' ' + item.group).toLowerCase().contains(query.toLowerCase())
    ).toList();
    final groups = items.map((item) => item.group).toSet().toList();
    return Container(
      height: MediaQuery.sizeOf(context).height * .88,
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(27))),
      child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(19, 17, 15, 11), child: Row(children: [
          const NexusMark(size: 41),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Your K&B workspace', style: TextStyle(color: _ink(context), fontSize: 16, fontWeight: FontWeight.w900)),
            Text(widget.name + '  ·  ' + widget.role.toUpperCase(), style: const TextStyle(color: NexusStyle.muted, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: .5)),
          ])),
          IconButton(tooltip: 'Close menu', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(17, 0, 17, 12), child: Container(
          height: 88,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF211D4C), Color(0xFF5446BC), Color(0xFF9073E8)]),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(children: [
            Positioned(right: -25, top: -55, child: Container(width: 145, height: 145, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: .15), width: 1.2)))),
            Positioned(right: 25, bottom: -43, child: Icon(Icons.hub_rounded, size: 115, color: Colors.white.withValues(alpha: .07))),
            const Positioned(left: 14, top: 15, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('ONE CONNECTED BUSINESS', style: TextStyle(color: Color(0xFFD9F27A), fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
              SizedBox(height: 7),
              Text('Every team. Every connection.', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: -.2)),
              SizedBox(height: 4),
              Text('A clearer view of the work that matters.', style: TextStyle(color: Colors.white70, fontSize: 7.2)),
            ])),
          ]),
        )),
        Padding(padding: const EdgeInsets.fromLTRB(17, 0, 17, 10), child: TextField(
          onChanged: (value) => setState(() => query = value),
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded, color: NexusStyle.violet), hintText: 'Find a feature…', isDense: true),
        )),
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(17, 0, 17, 13), children: [
          for (final group in groups) ...[
            Padding(padding: const EdgeInsets.fromLTRB(5, 14, 5, 7), child: Text(group, style: const TextStyle(color: NexusStyle.muted, fontSize: 7.5, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
            for (final item in items.where((feature) => feature.group == group))
              Padding(padding: const EdgeInsets.only(bottom: 5), child: _FeatureMenuTile(
                item: item,
                selected: item.id == widget.selected,
                onTap: () => widget.onSelect(item.id),
              )),
          ],
          const Divider(height: 22),
          Material(
            color: Colors.transparent,
            child: ListTile(
              leading: const Icon(Icons.settings_rounded, color: NexusStyle.violet),
              title: const Text('Settings', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
              onTap: () => widget.onSelect('settings'),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: ListTile(
              leading: const Icon(Icons.logout_rounded, color: NexusStyle.coral),
              title: const Text('Sign out', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
              onTap: widget.onSignOut,
            ),
          ),
          const SizedBox(height: 7),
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
      color: selected ? tone.withValues(alpha: .09) : Colors.transparent,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        key: ValueKey('feature-' + item.id),
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          child: Row(children: [
            Container(
              width: 41,
              height: 41,
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [tone.withValues(alpha: .20), tone.withValues(alpha: .055)]),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: tone.withValues(alpha: .12)),
              ),
              child: Stack(children: [
                Positioned(right: 5, top: 5, child: Icon(Icons.north_east_rounded, size: 8, color: tone.withValues(alpha: .45))),
                Center(child: Icon(item.icon, color: tone, size: 19)),
              ]),
            ),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, style: TextStyle(color: _ink(context), fontSize: 9.5, fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(item.group, style: const TextStyle(color: NexusStyle.muted, fontSize: 6.2, fontWeight: FontWeight.w800, letterSpacing: .65)),
            ])),
            if (selected) Icon(Icons.check_circle_rounded, color: tone, size: 16)
            else const Icon(Icons.chevron_right_rounded, color: NexusStyle.muted, size: 16),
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
      height: MediaQuery.sizeOf(context).height * .78,
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
      child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(18, 15, 14, 10), child: Row(children: [
          const Icon(Icons.travel_explore_rounded, color: NexusStyle.violet),
          const SizedBox(width: 9),
          Expanded(child: Text('Search across Nexus', style: TextStyle(color: _ink(context), fontSize: 15, fontWeight: FontWeight.w900))),
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: TextField(
          autofocus: true,
          onChanged: (value) => setState(() => query = value),
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded, color: NexusStyle.violet), hintText: 'Name, mobile, ID, plan, receipt…'),
        )),
        Expanded(child: ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [
          if (query.trim().length < 2) const Padding(padding: EdgeInsets.all(24), child: Text('Type at least two letters to search customer, staff, service and finance records.', textAlign: TextAlign.center, style: TextStyle(color: NexusStyle.muted, fontSize: 10))),
          if (query.trim().length >= 2)
            for (final entry in entries)
              for (final item in entry.value.where((record) => (record.title + ' ' + record.subtitle + ' ' + record.ref).toLowerCase().contains(query.toLowerCase())))
                ListTile(
                  onTap: () => widget.onSelect(entry.key),
                  leading: const Icon(Icons.search_rounded, color: NexusStyle.violet),
                  title: Text(item.title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                  subtitle: Text(item.ref + ' · ' + item.subtitle, style: const TextStyle(fontSize: 8, color: NexusStyle.muted)),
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
      padding: const EdgeInsets.fromLTRB(17, 10, 17, 30),
      children: [
        Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: _featureColor(widget.page).withValues(alpha: .12), borderRadius: BorderRadius.circular(14)), child: Icon(feature.icon, color: _featureColor(widget.page), size: 20)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(feature.group, style: const TextStyle(color: NexusStyle.muted, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: 1)),
            Text(title, style: TextStyle(color: _ink(context), fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: -.55)),
          ])),
          IconButton(tooltip: 'All features', onPressed: widget.onMenu, icon: const Icon(Icons.apps_rounded, color: NexusStyle.violet)),
        ]),
        const SizedBox(height: 5),
        Text(_moduleDescription(widget.page), style: const TextStyle(color: NexusStyle.muted, fontSize: 9)),
        const SizedBox(height: 15),
        _ModuleSummary(title: title, count: records.length, shown: filtered.length, page: widget.page, icon: feature.icon, tone: _featureColor(widget.page)),
        const SizedBox(height: 12),
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded, color: NexusStyle.violet),
            hintText: 'Search ' + title.toLowerCase() + '…',
            suffixIcon: search.text.isEmpty ? null : IconButton(onPressed: () { search.clear(); setState(() {}); }, icon: const Icon(Icons.close_rounded)),
          ),
        ),
        const SizedBox(height: 9),
        Wrap(spacing: 7, children: [
          for (final value in ['All', 'Active', 'Attention'])
            ChoiceChip(
              label: Text(value, style: TextStyle(color: filter == value ? Colors.white : _ink(context), fontSize: 8.5, fontWeight: FontWeight.w800)),
              selected: filter == value,
              selectedColor: NexusStyle.violet,
              backgroundColor: Theme.of(context).colorScheme.surface,
              side: BorderSide(color: filter == value ? NexusStyle.violet : Theme.of(context).dividerColor),
              showCheckmark: false,
              onSelected: (_) => setState(() => filter = value),
            ),
        ]),
        const SizedBox(height: 9),
        Row(children: [
          Expanded(child: Text(filtered.length.toString().padLeft(2, '0') + ' RECORDS', style: const TextStyle(color: NexusStyle.muted, fontSize: 7.5, fontWeight: FontWeight.w900, letterSpacing: .8))),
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

class _ModuleSummary extends StatelessWidget {
  const _ModuleSummary({required this.title, required this.count, required this.shown, required this.page, required this.icon, required this.tone});
  final String title, page;
  final int count, shown;
  final IconData icon;
  final Color tone;
  @override
  Widget build(BuildContext context) => Container(
    height: 121,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF211D4C), Color(0xFF463C9B), Color(0xFF725FE0)]),
      borderRadius: BorderRadius.circular(21),
      boxShadow: [BoxShadow(color: NexusStyle.violet.withValues(alpha: .16), blurRadius: 18, offset: const Offset(0, 8))],
    ),
    child: Stack(children: [
      Positioned(right: -27, top: -50, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: .12), width: 1.2)))),
      Positioned(right: 22, bottom: -46, child: Icon(icon, size: 145, color: Colors.white.withValues(alpha: .055))),
      Padding(
        padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Row(children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFFD9F27A), shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(page == 'customers' ? 'CUSTOMER DIRECTORY' : page == 'payments' ? 'COLLECTIONS SNAPSHOT' : 'WORKSPACE SNAPSHOT', style: const TextStyle(color: Colors.white70, fontSize: 6.5, letterSpacing: .9, fontWeight: FontWeight.w900)),
            ]),
            const SizedBox(height: 7),
            Text(count.toString().padLeft(2, '0'), style: const TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w900, letterSpacing: -1.4, height: 1)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 7.5)),
          ])),
          const SizedBox(width: 8),
          SizedBox(width: 70, height: 70, child: CustomPaint(
            painter: _ModuleRingPainter(tone: tone, progress: count == 0 ? 0 : shown / count),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(count == 0 ? '0' : '${((shown / count) * 100).round()}%', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
              const Text('MATCHING', style: TextStyle(color: Colors.white70, fontSize: 5.5, fontWeight: FontWeight.w900, letterSpacing: .55)),
            ]),
          )),
        ]),
      ),
    ]),
  );
}

class _ModuleRingPainter extends CustomPainter {
  const _ModuleRingPainter({required this.tone, required this.progress});
  final Color tone;
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: size.width * .42);
    canvas.drawCircle(center, size.width * .42, Paint()..color = Colors.white.withValues(alpha: .16)..style = PaintingStyle.stroke..strokeWidth = 5);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress.clamp(0.0, 1.0), false, Paint()..color = const Color(0xFFD9F27A)..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round);
  }
  @override
  bool shouldRepaint(covariant _ModuleRingPainter oldDelegate) => oldDelegate.progress != progress || oldDelegate.tone != tone;
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.item, required this.onTap});
  final DemoRecord item;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final color = _statusColor(item.status);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [BoxShadow(color: item.color.withValues(alpha: dark ? .025 : .045), blurRadius: 13, offset: const Offset(0, 5))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(17),
          child: Padding(padding: const EdgeInsets.fromLTRB(11, 11, 10, 11), child: Row(children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [item.color.withValues(alpha: .20), item.color.withValues(alpha: .055)]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: item.color.withValues(alpha: .12)),
              ),
              child: Stack(children: [
                Positioned(right: 5, top: 5, child: Icon(Icons.north_east_rounded, size: 8, color: item.color.withValues(alpha: .45))),
                Center(child: Icon(item.icon, color: item.color, size: 19)),
              ]),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: _ink(context), fontSize: 10, fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text(item.ref + '  ·  ' + item.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: NexusStyle.muted, fontSize: 7.3)),
              const SizedBox(height: 6),
              Row(children: [
                Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 5),
                Flexible(child: Text(item.status.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: 6.2, fontWeight: FontWeight.w900, letterSpacing: .55))),
              ]),
            ])),
            if (item.amount.isNotEmpty) ...[
              const SizedBox(width: 6),
              Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(item.amount, style: TextStyle(color: _ink(context), fontSize: 9, fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                const Text('DETAILS', style: TextStyle(color: NexusStyle.muted, fontSize: 5.5, fontWeight: FontWeight.w900, letterSpacing: .5)),
              ]),
            ],
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: NexusStyle.muted, size: 16),
          ])),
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
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).dividerColor)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 35, height: 35, decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: color, size: 17)),
        const SizedBox(width: 9),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: _ink(context), fontSize: 10, fontWeight: FontWeight.w900)),
          Text(id, style: TextStyle(color: color, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .6)),
        ])),
        const Icon(Icons.hub_outlined, color: NexusStyle.muted, size: 17),
      ]),
      const SizedBox(height: 8),
      Text(detail, style: const TextStyle(color: NexusStyle.muted, fontSize: 8.2, height: 1.4)),
      const SizedBox(height: 8),
      Text(links, style: TextStyle(color: color, fontSize: 7.5, fontWeight: FontWeight.w900)),
    ]),
  );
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
  Widget build(BuildContext context) => Row(children: [
    Container(width: 42, height: 42, decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 20)),
    const SizedBox(width: 10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(color: _ink(context), fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -.45)),
      Text(subtitle, style: const TextStyle(color: NexusStyle.muted, fontSize: 8.5)),
    ])),
  ]);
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
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).dividerColor)),
        child: ListTile(
          onTap: () => onNavigate(card.page),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          leading: Container(width: 39, height: 39, decoration: BoxDecoration(color: card.color.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)), child: Icon(card.icon, color: card.color, size: 19)),
          title: Text(card.title, style: TextStyle(color: _ink(context), fontSize: 10, fontWeight: FontWeight.w900)),
          subtitle: Text(card.detail, style: const TextStyle(color: NexusStyle.muted, fontSize: 7.8, height: 1.35)),
          trailing: const Icon(Icons.chevron_right_rounded, color: NexusStyle.muted),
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

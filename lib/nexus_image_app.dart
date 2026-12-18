import 'dart:math' as math;
import 'package:flutter/material.dart';

const _ink = Color(0xFF142B55);
const _navy = Color(0xFF102A58);
const _blue = Color(0xFF1769E8);
const _cyan = Color(0xFF22BDEB);
const _green = Color(0xFF18B978);
const _gold = Color(0xFFFFB52E);
const _coral = Color(0xFFFF765E);
const _paper = Color(0xFFF3F7FF);
const _tiny = TextStyle(color: Color(0xFF95A3B6), fontSize: 7, fontWeight: FontWeight.w800, letterSpacing: .5);

class NexusImageApp extends StatefulWidget {
  const NexusImageApp({super.key});
  @override
  State<NexusImageApp> createState() => _NexusImageAppState();
}

class _NexusImageAppState extends State<NexusImageApp> {
  ThemeMode _mode = ThemeMode.light;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'K&B Management Nexus',
    debugShowCheckedModeBanner: false,
    themeMode: _mode,
    theme: ThemeData(useMaterial3: true, brightness: Brightness.light, scaffoldBackgroundColor: _paper, colorScheme: ColorScheme.fromSeed(seedColor: _blue).copyWith(primary: _blue, secondary: _cyan, tertiary: _green, surface: Colors.white), fontFamily: 'sans-serif', dividerColor: const Color(0xFFE4ECF8), splashFactory: InkSparkle.splashFactory),
    darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark, scaffoldBackgroundColor: const Color(0xFF101C32), colorScheme: ColorScheme.fromSeed(seedColor: _blue, brightness: Brightness.dark).copyWith(primary: const Color(0xFF70B7FF), secondary: _cyan, surface: const Color(0xFF192B47)), fontFamily: 'sans-serif'),
    home: Builder(builder: (appContext) => _ImageLogin(onEnter: (name, role) => Navigator.of(appContext).pushReplacement(MaterialPageRoute(builder: (_) => _ImageDashboard(name: name, role: role, onTheme: () => setState(() => _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark)))))),
  );
}

class _ImageLogin extends StatefulWidget {
  const _ImageLogin({required this.onEnter});
  final void Function(String, String) onEnter;
  @override
  State<_ImageLogin> createState() => _ImageLoginState();
}

class _ImageLoginState extends State<_ImageLogin> {
  final _name = TextEditingController(text: 'Brajraj');
  String _role = 'Administrator';
  @override
  void dispose() { _name.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _BrandLockup(),
        const SizedBox(height: 26),
        const _CorporateHero(compact: true),
        const SizedBox(height: 25),
        const Text('Welcome to your', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: _ink, letterSpacing: -1)),
        const Text('management workspace.', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: _blue, letterSpacing: -1.2)),
        const SizedBox(height: 8),
        const Text('A connected view of your people, customers and operations.', style: TextStyle(color: Color(0xFF71819A), fontSize: 13)),
        const SizedBox(height: 22),
        _Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _Eyebrow('WORKSPACE ACCESS'),
          const SizedBox(height: 13),
          Row(children: [
            _RoleChip(label: 'Administrator', icon: Icons.admin_panel_settings_rounded, active: _role == 'Administrator', onTap: () => setState(() => _role = 'Administrator')),
            const SizedBox(width: 9),
            _RoleChip(label: 'Staff member', icon: Icons.badge_rounded, active: _role == 'Staff member', onTap: () => setState(() => _role = 'Staff member')),
          ]),
          const SizedBox(height: 18),
          const _Eyebrow('ACCOUNT NAME'),
          const SizedBox(height: 7),
          TextField(controller: _name, decoration: InputDecoration(prefixIcon: const Icon(Icons.person_outline_rounded), hintText: 'Enter account name', filled: true, fillColor: const Color(0xFFF5F8FE), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 54, child: _ShineButton(label: 'Enter workspace', icon: Icons.arrow_forward_rounded, onTap: () { if (_name.text.trim().isNotEmpty) widget.onEnter(_name.text.trim(), _role); })),
          const SizedBox(height: 12),
          const Text('DESIGN PREVIEW ONLY · Uses sample information and does not sign in to live K&B services.', style: TextStyle(color: Color(0xFF8997AA), fontSize: 10, height: 1.5)),
        ])),
        const SizedBox(height: 18),
        const Center(child: Text('K&B NET SERVICE  ·  © 2026', style: TextStyle(color: Color(0xFF8A9AB0), fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w700))),
      ]),
    )))),
  );
}

class _ImageDashboard extends StatefulWidget {
  const _ImageDashboard({required this.name, required this.role, required this.onTheme});
  final String name, role;
  final VoidCallback onTheme;
  @override
  State<_ImageDashboard> createState() => _ImageDashboardState();
}

class _ImageDashboardState extends State<_ImageDashboard> with TickerProviderStateMixin {
  int _tab = 0;
  late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat(reverse: true);
  final _tabs = const ['Home', 'Staff', 'Customers', 'Payments', 'More'];
  @override
  void dispose() { _float.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(bottom: false, child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 380),
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: SlideTransition(position: Tween(begin: const Offset(.025, .015), end: Offset.zero).animate(animation), child: child)),
        child: _tab == 0 ? _home(dark) : _module(dark, _tabs[_tab]),
      )),
      bottomNavigationBar: _bottomBar(dark),
    );
  }

  Widget _home(bool dark) => CustomScrollView(
    key: const ValueKey('home'),
    physics: const BouncingScrollPhysics(),
    slivers: [
      SliverPadding(padding: const EdgeInsets.fromLTRB(18, 12, 18, 28), sliver: SliverList(delegate: SliverChildListDelegate([
        Row(children: [
          const _BrandLockup(compact: true),
          const Spacer(),
          _CircleAction(icon: Icons.search_rounded, onTap: () => setState(() => _tab = 4)),
          const SizedBox(width: 8),
          _CircleAction(icon: Icons.notifications_none_rounded, badge: true, onTap: () => _toast(context, 'You are all caught up in this preview.')),
          const SizedBox(width: 8),
          _CircleAction(icon: dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, onTap: widget.onTheme),
        ]),
        const SizedBox(height: 22),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_dateLabel(), style: const TextStyle(color: Color(0xFF8493A9), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
            const SizedBox(height: 5),
            Text('Welcome back, ' + widget.name.split(' ').first + '!', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: dark ? Colors.white : _ink, fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: -.8)),
            const SizedBox(height: 3),
            Text('Your network. Our priority.', style: TextStyle(color: dark ? Colors.white60 : const Color(0xFF71819A), fontSize: 12)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: const Color(0xFFE1F8ED), borderRadius: BorderRadius.circular(30)), child: const Row(children: [Icon(Icons.circle, size: 7, color: _green), SizedBox(width: 6), Text('ONLINE', style: TextStyle(color: Color(0xFF138B5A), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .7))])),
        ]),
        const SizedBox(height: 17),
        AnimatedBuilder(animation: _float, builder: (context, child) => Transform.translate(offset: Offset(0, math.sin(_float.value * math.pi * 2) * 2.2), child: child), child: const _CorporateHero()),
        const SizedBox(height: 21),
        const _SectionHeading(title: 'Business overview', kicker: 'LIVE AT A GLANCE', trailing: 'VIEW REPORTS'),
        const SizedBox(height: 12),
        _metricGrid(),
        const SizedBox(height: 21),
        _chartPanel(dark),
        const SizedBox(height: 21),
        _teamPanel(),
        const SizedBox(height: 21),
        _quickActions(),
        const SizedBox(height: 21),
        _schedulePanel(),
        const SizedBox(height: 20),
        _activityPanel(),
        const SizedBox(height: 22),
        const Center(child: Text('K&B NET SERVICE  ·  © 2026', style: TextStyle(color: Color(0xFF8A9AB0), fontSize: 9, letterSpacing: 1.1, fontWeight: FontWeight.w700))),
      ]))),
    ],
  );

  Widget _metricGrid() {
    final items = [
      _MetricData('248', 'Total customers', Icons.people_alt_rounded, const Color(0xFF1674F5), const Color(0xFF42C7F5), '+12 this month'),
      _MetricData('12 / 15', 'Staff on duty', Icons.groups_rounded, const Color(0xFF0B9C69), const Color(0xFF54D9A2), '3 not on shift'),
      _MetricData('₹84,500', 'Collections', Icons.account_balance_wallet_rounded, const Color(0xFF6654E8), const Color(0xFFAA8BFF), 'This month'),
      _MetricData('07', 'Open complaints', Icons.support_agent_rounded, const Color(0xFFE67B21), const Color(0xFFFFB44F), '2 need attention'),
    ];
    return GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.38, children: items.map((item) => _MetricTile(data: item)).toList());
  }

  Widget _chartPanel(bool dark) => _Panel(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 13),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const _IconBadge(icon: Icons.query_stats_rounded, color: _blue), const SizedBox(width: 9), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Business analytics', style: TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w900)), Text('Collection performance', style: TextStyle(color: Color(0xFF8997AA), fontSize: 10))])), const _MiniPill('LAST 7 DAYS')]),
      const SizedBox(height: 12),
      SizedBox(height: 142, width: double.infinity, child: CustomPaint(painter: _ChartPainter(dark: dark))),
      const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('MON', style: _tiny), Text('TUE', style: _tiny), Text('WED', style: _tiny), Text('THU', style: _tiny), Text('FRI', style: _tiny), Text('SAT', style: _tiny), Text('SUN', style: _tiny)]),
    ]),
  );

  Widget _teamPanel() => _Panel(
    padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
    child: Column(children: [
      Row(children: [const _IconBadge(icon: Icons.groups_rounded, color: _cyan), const SizedBox(width: 9), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Team activity', style: TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w900)), Text('People and shift status', style: TextStyle(color: Color(0xFF8997AA), fontSize: 10))])), TextButton(onPressed: () => setState(() => _tab = 1), child: const Text('View all'))]),
      const SizedBox(height: 5),
      const _TeamRow(name: 'Aarav Patel', role: 'Field technician', time: '08:12 AM', status: 'ON FIELD', color: _green, initials: 'AP'),
      const _TeamRow(name: 'Riya Shah', role: 'Customer support', time: '08:26 AM', status: 'ON SHIFT', color: _blue, initials: 'RS'),
      const _TeamRow(name: 'Dev Mehta', role: 'Network operations', time: '08:41 AM', status: 'ON SHIFT', color: _cyan, initials: 'DM'),
      const _TeamRow(name: 'Mihir Joshi', role: 'Field technician', time: '09:03 AM', status: 'ON FIELD', color: _gold, initials: 'MJ'),
    ]),
  );

  Widget _quickActions() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const _SectionHeading(title: 'Quick actions', kicker: 'YOUR DAILY TOOLS'),
    const SizedBox(height: 12),
    GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 3, mainAxisSpacing: 9, crossAxisSpacing: 9, childAspectRatio: .92, children: [
      _QuickTile(icon: Icons.person_add_alt_1_rounded, label: 'Add staff', color: _blue, onTap: () => _toast(context, 'Staff form opens in the full module.')),
      _QuickTile(icon: Icons.wifi_rounded, label: 'New customer', color: _green, onTap: () => setState(() => _tab = 2)),
      _QuickTile(icon: Icons.receipt_long_rounded, label: 'Create invoice', color: const Color(0xFF8063E8), onTap: () => setState(() => _tab = 3)),
      _QuickTile(icon: Icons.fact_check_rounded, label: 'Attendance', color: _cyan, onTap: () => setState(() => _tab = 1)),
      _QuickTile(icon: Icons.headset_mic_rounded, label: 'Complaint', color: _coral, onTap: () => setState(() => _tab = 4)),
      _QuickTile(icon: Icons.bar_chart_rounded, label: 'Reports', color: _gold, onTap: () => _toast(context, 'Reports preview selected.')),
    ]),
  ]);

  Widget _schedulePanel() => _Panel(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const _IconBadge(icon: Icons.calendar_month_rounded, color: _gold), const SizedBox(width: 9), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Today’s schedule', style: TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w900)), Text('Upcoming team activities', style: TextStyle(color: Color(0xFF8997AA), fontSize: 10))])), const _MiniPill('19 DEC')]),
    const SizedBox(height: 14),
    const _TimelineRow(time: '08:00', title: 'Morning shift begins', detail: 'Staff check-in window', color: _blue),
    const _TimelineRow(time: '11:30', title: 'Network inspection', detail: 'Field operations', color: _green),
    const _TimelineRow(time: '14:00', title: 'Customer follow-ups', detail: 'Support team', color: _gold),
    const _TimelineRow(time: '19:00', title: 'Shift closing', detail: 'End-of-day review', color: _coral, last: true),
  ]));

  Widget _activityPanel() => _Panel(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const _IconBadge(icon: Icons.bolt_rounded, color: _coral), const SizedBox(width: 9), const Expanded(child: Text('Recent activity', style: TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w900))), const Text('LIVE FEED', style: TextStyle(color: _green, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .7))]),
    const SizedBox(height: 13),
    const _ActivityLine(icon: Icons.check_circle_rounded, color: _green, title: 'Aarav Patel checked in', time: '2 min ago'),
    const _ActivityLine(icon: Icons.person_add_alt_1_rounded, color: _blue, title: 'New customer request received', time: '5 min ago'),
    const _ActivityLine(icon: Icons.warning_amber_rounded, color: _gold, title: 'Payment pending: ₹20,300', time: '8 min ago'),
  ]));

  Widget _module(bool dark, String label) {
    final details = switch (label) {
      'Staff' => ('People & attendance', Icons.groups_rounded, _cyan, ['Aarav Patel · Field technician · On field', 'Riya Shah · Customer support · On shift', 'Dev Mehta · Network operations · On shift', 'Mihir Joshi · Field technician · On field']),
      'Customers' => ('Customer connections', Icons.wifi_rounded, _blue, ['NIOH Campus · Business connection · Active', 'Pratap Residency · Broadband · Active', 'Meghaninagar Office · Internet + IPTV · Review due']),
      'Payments' => ('Collections & invoices', Icons.account_balance_wallet_rounded, _green, ['Received · ₹64,200', 'Pending · ₹20,300', 'Invoices generated · 36', 'GST summary · CGST + SGST']),
      _ => ('Operations workspace', Icons.dashboard_customize_rounded, _gold, ['Attendance & shifts', 'Complaints & service desk', 'Plans & subscriptions', 'Inventory & reports', 'Settings & workspace preferences']),
    };
    return CustomScrollView(key: ValueKey(label), physics: const BouncingScrollPhysics(), slivers: [
      SliverPadding(padding: const EdgeInsets.fromLTRB(18, 14, 18, 28), sliver: SliverList(delegate: SliverChildListDelegate([
        Row(children: [const _BrandLockup(compact: true), const Spacer(), _CircleAction(icon: Icons.search_rounded, onTap: () => _toast(context, 'Search ' + label.toLowerCase()))]),
        const SizedBox(height: 24),
        Text(label.toUpperCase(), style: const TextStyle(color: _blue, fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(details.$1, style: TextStyle(color: dark ? Colors.white : _ink, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -.8)),
        const SizedBox(height: 17),
        Container(height: 122, decoration: BoxDecoration(gradient: const LinearGradient(colors: [_navy, _blue, _cyan]), borderRadius: BorderRadius.circular(24), boxShadow: const [BoxShadow(color: Color(0x302D74C9), blurRadius: 20, offset: Offset(0, 10))]), child: Stack(children: [
          Positioned(right: -12, top: -28, child: Icon(details.$2, size: 150, color: Colors.white.withValues(alpha: .13))),
          Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('K&B MANAGEMENT NEXUS', style: TextStyle(color: Colors.white70, fontSize: 8, letterSpacing: 1.1, fontWeight: FontWeight.w900)), const Spacer(), Text(details.$1, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)), const Text('A clear view of every operation.', style: TextStyle(color: Colors.white70, fontSize: 10))])),
        ])),
        const SizedBox(height: 19),
        _Panel(child: Column(children: [
          for (var i = 0; i < details.$4.length; i++) ...[
            ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3), leading: _IconBadge(icon: details.$2, color: details.$3), title: Text(details.$4[i].split(' · ').first, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: _ink)), subtitle: Text(details.$4[i].split(' · ').skip(1).join(' · '), style: const TextStyle(fontSize: 10, color: Color(0xFF8493A9))), trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA9BB)), onTap: () => _toast(context, 'This is a visual design preview.')),
            if (i != details.$4.length - 1) const Divider(height: 1, indent: 56),
          ],
        ])),
        const SizedBox(height: 16),
        const Text('SAMPLE INFORMATION · NOT CONNECTED TO LIVE BUSINESS RECORDS', style: TextStyle(color: Color(0xFF8A9AB0), fontSize: 8, letterSpacing: .6, fontWeight: FontWeight.w800)),
      ]))),
    ]);
  }

  Widget _bottomBar(bool dark) => SafeArea(top: false, child: Container(
    margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
    decoration: BoxDecoration(color: dark ? const Color(0xFF192B47) : _navy, borderRadius: BorderRadius.circular(25), boxShadow: const [BoxShadow(color: Color(0x30213D70), blurRadius: 20, offset: Offset(0, 8))], border: Border.all(color: Colors.white.withValues(alpha: .15))),
    child: Row(children: List.generate(_tabs.length, (index) {
      final icons = [Icons.home_rounded, Icons.groups_rounded, Icons.wifi_rounded, Icons.payments_rounded, Icons.apps_rounded];
      final selected = _tab == index;
      return Expanded(child: GestureDetector(onTap: () => setState(() => _tab = index), child: AnimatedContainer(duration: const Duration(milliseconds: 240), curve: Curves.easeOutCubic, margin: const EdgeInsets.symmetric(horizontal: 3), padding: const EdgeInsets.symmetric(vertical: 9), decoration: BoxDecoration(gradient: selected ? const LinearGradient(colors: [_gold, Color(0xFFFFD56D)]) : null, borderRadius: BorderRadius.circular(17), boxShadow: selected ? const [BoxShadow(color: Color(0x55FFB52E), blurRadius: 12, offset: Offset(0, 4))] : null), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icons[index], size: 20, color: selected ? _navy : Colors.white70),
        const SizedBox(height: 3),
        Text(_tabs[index], style: TextStyle(color: selected ? _navy : Colors.white70, fontSize: 9, fontWeight: selected ? FontWeight.w900 : FontWeight.w600)),
      ]))));
    })),
  ));

  String _dateLabel() {
    final d = DateTime.now();
    const months = ['JAN','FEB','MAR','APR','MAY','JUN','JUL','AUG','SEP','OCT','NOV','DEC'];
    return d.day.toString() + ' ' + months[d.month - 1] + ' ' + d.year.toString() + '  ·  ' + widget.role.toUpperCase() + ' WORKSPACE';
  }
  void _toast(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)));
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup({this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: compact ? 39 : 49, height: compact ? 39 : 49, decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_gold, Color(0xFFFFD66F), Color(0xFFF18B25)]), borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x44E99B26), blurRadius: 13, offset: Offset(0, 5))], border: Border.all(color: Colors.white, width: 1.5)), child: Center(child: Text('K&B', style: TextStyle(color: _navy, fontSize: compact ? 12 : 15, fontWeight: FontWeight.w900, letterSpacing: -1)))),
    const SizedBox(width: 9),
    Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text('K&B NET SERVICE', style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : _ink, fontSize: compact ? 9 : 11, fontWeight: FontWeight.w900, letterSpacing: .8)),
      Text('MANAGEMENT NEXUS', style: TextStyle(color: _blue, fontSize: compact ? 8 : 9, fontWeight: FontWeight.w900, letterSpacing: .9)),
    ]),
  ]);
}

class _CorporateHero extends StatelessWidget {
  const _CorporateHero({this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => Container(
    height: compact ? 170 : 222,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(25), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0D3B85), Color(0xFF1676E8), Color(0xFF49BFEA)]), boxShadow: const [BoxShadow(color: Color(0x302B6FC6), blurRadius: 23, offset: Offset(0, 12))], border: Border.all(color: Colors.white.withValues(alpha: .65), width: 1.2)),
    child: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _SkylinePainter())),
      Positioned(right: -10, bottom: -4, child: SizedBox(width: compact ? 175 : 210, height: compact ? 160 : 195, child: CustomPaint(painter: _BuildingPainter()))),
      Positioned(left: 17, top: 17, child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .15), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white.withValues(alpha: .28))), child: const Row(children: [Icon(Icons.circle, size: 6, color: Color(0xFF7EFFB5)), SizedBox(width: 6), Text('K&B  /  SYSTEM ONLINE', style: TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .7))]))),
      Positioned(left: 18, top: 55, child: SizedBox(width: compact ? 220 : 240, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(compact ? 'Connected business.' : 'Welcome back, Admin!', style: TextStyle(color: Colors.white, fontSize: compact ? 20 : 23, fontWeight: FontWeight.w900, letterSpacing: -.8, shadows: const [Shadow(color: Color(0x44000000), blurRadius: 8)])),
        const SizedBox(height: 4),
        Text(compact ? 'One workspace. Every connection.' : 'Your network. Our priority.', style: TextStyle(color: Colors.white.withValues(alpha: .86), fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 13),
        if (!compact) _GoldAction(label: 'Explore workspace', onTap: () {}),
      ]))),
      Positioned(left: 18, bottom: 12, child: Text(compact ? 'CONNECT  ·  MANAGE  ·  GROW' : 'SMART MANAGEMENT FOR A STRONGER TOMORROW', style: const TextStyle(color: Colors.white70, fontSize: 6.5, fontWeight: FontWeight.w900, letterSpacing: .8))),
    ]),
  );
}

class _SkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 7; i++) {
      final x = size.width * (i * .17 - .06);
      final h = size.height * (.20 + (i % 3) * .055);
      p.color = Colors.white.withValues(alpha: .055 + (i % 2) * .025);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, size.height - h, size.width * .12, h), const Radius.circular(5)), p);
    }
    p.shader = const LinearGradient(colors: [Color(0x44FFFFFF), Color(0x002FFFFFFF)]).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Offset.zero & size, p);
  }
  @override
  bool shouldRepaint(covariant _SkylinePainter oldDelegate) => false;
}

class _BuildingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawOval(Rect.fromLTWH(w * .08, h * .87, w * .92, h * .10), Paint()..color = const Color(0x33001A4B));
    final path = Path()..moveTo(w * .15, h * .34)..lineTo(w * .73, h * .06)..lineTo(w * .98, h * .22)..lineTo(w * .98, h * .91)..lineTo(w * .15, h * .91)..close();
    canvas.drawPath(path, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE9F7FF), Color(0xFF86C9F5), Color(0xFF2675C6)]).createShader(Rect.fromLTWH(0, 0, w, h)));
    final side = Path()..moveTo(w * .73, h * .06)..lineTo(w * .98, h * .22)..lineTo(w * .98, h * .91)..lineTo(w * .73, h * .78)..close();
    canvas.drawPath(side, Paint()..shader = const LinearGradient(colors: [Color(0xFF5AADEB), Color(0xFF174D9A)]).createShader(Rect.fromLTWH(w * .7, 0, w * .3, h)));
    final stroke = Paint()..color = const Color(0xFF15529A)..strokeWidth = 1.2..style = PaintingStyle.stroke;
    for (var i = 0; i < 5; i++) {
      final y = h * (.34 + i * .105);
      canvas.drawLine(Offset(w * .20, y), Offset(w * .70, y - h * .23), stroke);
      for (var j = 0; j < 4; j++) {
        final x = w * (.24 + j * .115);
        final top = y - h * .045;
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, top, w * .065, h * .058), const Radius.circular(2)), Paint()..color = const Color(0xFF2873B5));
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 2, top + 2, w * .052, h * .044), const Radius.circular(1)), Paint()..color = const Color(0xFFB9E9FF));
      }
    }
    final roof = Paint()..color = const Color(0xFFFFC44E)..strokeWidth = 3..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * .14, h * .34), Offset(w * .73, h * .06), roof);
    canvas.drawLine(Offset(w * .73, h * .06), Offset(w * .98, h * .22), roof);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * .37, h * .26, w * .28, h * .105), const Radius.circular(5)), Paint()..color = const Color(0xFF123A79));
    final tp = TextPainter(text: const TextSpan(text: 'K&B', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: -.5)), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, Offset(w * .43, h * .285));
  }
  @override
  bool shouldRepaint(covariant _BuildingPainter oldDelegate) => false;
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({required this.dark});
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = (dark ? Colors.white12 : const Color(0xFFE7EEF8))..strokeWidth = 1;
    for (var i = 0; i < 4; i++) { final y = size.height * (i / 3); canvas.drawLine(Offset(0, y), Offset(size.width, y), grid); }
    final pts = [Offset(0, size.height * .77), Offset(size.width * .16, size.height * .48), Offset(size.width * .33, size.height * .57), Offset(size.width * .50, size.height * .34), Offset(size.width * .67, size.height * .42), Offset(size.width * .84, size.height * .15), Offset(size.width, size.height * .28)];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) { final mid = (pts[i - 1].dx + pts[i].dx) / 2; path.cubicTo(mid, pts[i - 1].dy, mid, pts[i].dy, pts[i].dx, pts[i].dy); }
    final fill = Path.from(path)..lineTo(size.width, size.height)..lineTo(0, size.height)..close();
    canvas.drawPath(fill, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x6652BDF2), Color(0x003C9AE8)]).createShader(Offset.zero & size));
    canvas.drawPath(path, Paint()..color = _cyan..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round);
    for (final pt in pts) { canvas.drawCircle(pt, 4.5, Paint()..color = Colors.white); canvas.drawCircle(pt, 3, Paint()..color = _blue); }
  }
  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) => oldDelegate.dark != dark;
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = const EdgeInsets.all(13)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(padding: padding, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(21), border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white12 : const Color(0xFFDCE8F7)), boxShadow: [BoxShadow(color: const Color(0xFF1B4C89).withValues(alpha: Theme.of(context).brightness == Brightness.dark ? .08 : .055), blurRadius: 20, offset: const Offset(0, 8)), const BoxShadow(color: Colors.white70, blurRadius: 1, offset: Offset(-1, -1))]), child: child);
}

class _MetricData {
  const _MetricData(this.value, this.label, this.icon, this.a, this.b, this.note);
  final String value, label, note;
  final IconData icon;
  final Color a, b;
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.data});
  final _MetricData data;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [data.a, data.b]), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withValues(alpha: .7), width: 1.2), boxShadow: [BoxShadow(color: data.a.withValues(alpha: .22), blurRadius: 15, offset: const Offset(0, 7)), const BoxShadow(color: Colors.white24, blurRadius: 1, offset: Offset(-1, -1))]), child: Stack(children: [
    Positioned(right: -13, top: -16, child: Icon(data.icon, size: 76, color: Colors.white.withValues(alpha: .13))),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 33, height: 33, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .22), borderRadius: BorderRadius.circular(11), border: Border.all(color: Colors.white30)), child: Icon(data.icon, color: Colors.white, size: 19)),
      const Spacer(),
      Text(data.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -.7)),
      const SizedBox(height: 2),
      Text(data.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(data.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.w600)),
    ]),
  ]));
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({required this.name, required this.role, required this.time, required this.status, required this.color, required this.initials});
  final String name, role, time, status, initials;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
    Container(width: 37, height: 37, decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [color, color.withValues(alpha: .55)]), border: Border.all(color: color.withValues(alpha: .3), width: 2)), child: Center(child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)))),
    const SizedBox(width: 10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(color: _ink, fontSize: 11, fontWeight: FontWeight.w900)), const SizedBox(height: 2), Text(role, style: const TextStyle(color: Color(0xFF8796AA), fontSize: 9))])),
    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)), child: Text(status, style: TextStyle(color: color.withValues(alpha: .95), fontSize: 7, fontWeight: FontWeight.w900))), const SizedBox(height: 3), Text(time, style: const TextStyle(color: Color(0xFF9AA8BA), fontSize: 8))]),
  ]));
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(19), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(19), child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(19), border: Border.all(color: color.withValues(alpha: .18)), boxShadow: const [BoxShadow(color: Color(0x0C173F72), blurRadius: 12, offset: Offset(0, 5))]), padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 11), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(width: 42, height: 42, decoration: BoxDecoration(gradient: LinearGradient(colors: [color.withValues(alpha: .16), color.withValues(alpha: .06)]), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 23)),
    const SizedBox(height: 8),
    Text(label, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(color: _ink, fontSize: 9, fontWeight: FontWeight.w900, height: 1.2)),
  ]))));
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.time, required this.title, required this.detail, required this.color, this.last = false});
  final String time, title, detail;
  final Color color;
  final bool last;
  @override
  Widget build(BuildContext context) => IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    SizedBox(width: 47, child: Padding(padding: const EdgeInsets.only(top: 2), child: Text(time, style: const TextStyle(color: _ink, fontSize: 9, fontWeight: FontWeight.w900)))),
    SizedBox(width: 18, child: Column(children: [Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: color.withValues(alpha: .2), width: 3))), if (!last) Expanded(child: Container(width: 2, color: const Color(0xFFE3ECF8)))])),
    const SizedBox(width: 8),
    Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 13), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: _ink, fontSize: 10, fontWeight: FontWeight.w900)), const SizedBox(height: 2), Text(detail, style: const TextStyle(color: Color(0xFF8998AC), fontSize: 9))]))),
  ]));
}

class _ActivityLine extends StatelessWidget {
  const _ActivityLine({required this.icon, required this.color, required this.title, required this.time});
  final IconData icon;
  final Color color;
  final String title, time;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
    Icon(icon, color: color, size: 19), const SizedBox(width: 9),
    Expanded(child: Text(title, style: const TextStyle(color: _ink, fontSize: 10, fontWeight: FontWeight.w700))),
    Text(time, style: const TextStyle(color: Color(0xFF93A1B3), fontSize: 8)),
  ]));
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.kicker, this.trailing});
  final String title, kicker;
  final String? trailing;
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(kicker, style: const TextStyle(color: _blue, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.2)), const SizedBox(height: 3), Text(title, style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : _ink, fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: -.4))])),
    if (trailing != null) Text(trailing!, style: const TextStyle(color: _blue, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .4)),
  ]);
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(color: Color(0xFF8796AA), fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.2));
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.label, required this.icon, required this.active, required this.onTap});
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15), child: AnimatedContainer(duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8), decoration: BoxDecoration(color: active ? const Color(0xFFE8F2FF) : const Color(0xFFF7F9FC), borderRadius: BorderRadius.circular(15), border: Border.all(color: active ? _blue : const Color(0xFFE4EAF3), width: active ? 1.4 : 1)), child: Row(children: [Icon(icon, color: active ? _blue : const Color(0xFF8997AA), size: 18), const SizedBox(width: 6), Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: active ? _blue : _ink, fontSize: 9, fontWeight: FontWeight.w900))), if (active) const Icon(Icons.check_circle_rounded, color: _blue, size: 13)]))));
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color});
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(width: 35, height: 35, decoration: BoxDecoration(gradient: LinearGradient(colors: [color.withValues(alpha: .18), color.withValues(alpha: .06)]), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: .12))), child: Icon(icon, color: color, size: 19));
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.icon, required this.onTap, this.badge = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool badge;
  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
    Material(color: Theme.of(context).colorScheme.surface, shape: const CircleBorder(), child: InkWell(onTap: onTap, customBorder: const CircleBorder(), child: Container(width: 38, height: 38, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFDCE7F5))), child: Icon(icon, color: _ink, size: 18)))),
    if (badge) Positioned(right: 0, top: 0, child: Container(width: 9, height: 9, decoration: BoxDecoration(color: _coral, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)))),
  ]);
}

class _MiniPill extends StatelessWidget {
  const _MiniPill(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFEAF3FF), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFD7E8FC))), child: Text(label, style: const TextStyle(color: _blue, fontSize: 7, fontWeight: FontWeight.w900, letterSpacing: .6)));
}

class _GoldAction extends StatelessWidget {
  const _GoldAction({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: Colors.transparent, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(30), child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), decoration: BoxDecoration(gradient: const LinearGradient(colors: [_gold, Color(0xFFFFD879)]), borderRadius: BorderRadius.circular(30), boxShadow: const [BoxShadow(color: Color(0x55FFB52E), blurRadius: 12, offset: Offset(0, 4))], border: Border.all(color: Colors.white70)), child: Row(mainAxisSize: MainAxisSize.min, children: [Text(label, style: const TextStyle(color: _navy, fontSize: 9, fontWeight: FontWeight.w900)), const SizedBox(width: 7), const Icon(Icons.arrow_forward_rounded, color: _navy, size: 13)]))));
}

class _ShineButton extends StatelessWidget {
  const _ShineButton({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: Colors.transparent, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: Ink(decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_blue, Color(0xFF1254C4)]), borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x44216CD0), blurRadius: 15, offset: Offset(0, 7))], border: Border.all(color: Colors.white70)), child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)), const SizedBox(width: 9), Icon(icon, color: Colors.white, size: 17)])))));
}

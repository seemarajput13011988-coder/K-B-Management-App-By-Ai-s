import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../theme/nexus_theme.dart';
import '../auth/auth_service.dart';

class NexusShell extends StatefulWidget {
  const NexusShell({super.key, required this.profile, required this.api, required this.auth});
  final KbUserProfile profile;
  final KbApiClient api;
  final KbAuthService auth;

  @override
  State<NexusShell> createState() => _NexusShellState();
}

class _NexusShellState extends State<NexusShell> {
  int _tab = 0;
  bool _loading = true;
  String? _error;
  String _customerQuery = '';
  List<Map<String, dynamic>> _customers = [];
  List<Map<String, dynamic>> _complaints = [];
  List<Map<String, dynamic>> _tasks = [];
  List<Map<String, dynamic>> _payments = [];
  List<Map<String, dynamic>> _attendance = [];
  List<Map<String, dynamic>> _staff = [];

  bool get _admin => widget.profile.role == 'admin';
  List<_Destination> get _destinations => _admin
      ? const [_Destination('Home', Icons.space_dashboard_rounded), _Destination('Customers', Icons.people_alt_rounded), _Destination('Team', Icons.groups_rounded), _Destination('Finance', Icons.account_balance_wallet_rounded), _Destination('AI help', Icons.auto_awesome_rounded)]
      : const [_Destination('Home', Icons.space_dashboard_rounded), _Destination('My work', Icons.task_alt_rounded), _Destination('Attendance', Icons.calendar_month_rounded), _Destination('AI help', Icons.auto_awesome_rounded)];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  List<Map<String, dynamic>> _items(Map<String, dynamic> response) {
    final root = response['data'] is Map ? Map<String, dynamic>.from(response['data'] as Map) : response;
    final raw = root['items'];
    if (raw is! List) return [];
    return raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
  }

  Future<void> _refresh() async {
    if (mounted) setState(() { _loading = true; _error = null; });
    try {
      final responses = await Future.wait([
        widget.api.get('/api/customers'),
        widget.api.get('/api/complaints'),
        widget.api.get('/api/tasks'),
        widget.api.get('/api/payments'),
        widget.api.get('/api/attendance'),
        if (_admin) widget.api.get('/api/staff'),
      ]);
      if (!mounted) return;
      setState(() {
        _customers = _items(responses[0]);
        _complaints = _items(responses[1]);
        _tasks = _items(responses[2]);
        _payments = _items(responses[3]);
        _attendance = _items(responses[4]);
        _staff = _admin ? _items(responses[5]) : [];
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() { _error = error.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinations = _destinations;
    final selected = _tab.clamp(0, destinations.length - 1);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(bottom: false, child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        child: KeyedSubtree(key: ValueKey(selected), child: _page(selected)),
      )),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: destinations.map((item) => NavigationDestination(icon: Icon(item.icon), selectedIcon: Icon(item.icon, color: NexusTheme.violet), label: item.label)).toList(),
      ),
    );
  }

  Widget _page(int index) {
    if (index == 0) return _dashboard();
    if (_admin) {
      if (index == 1) return _customersPage();
      if (index == 2) return _teamPage();
      if (index == 3) return _financePage();
      return _assistantPage();
    }
    if (index == 1) return _workPage();
    if (index == 2) return _attendancePage();
    return _assistantPage();
  }

  Widget _dashboard() {
    final now = DateTime.now();
    final greeting = now.hour < 12 ? 'Good morning' : now.hour < 17 ? 'Good afternoon' : 'Good evening';
    final firstName = widget.profile.displayName.trim().split(' ').first;
    final issues = _complaints.where((item) => !_closed(item['status'])).length;
    final tasks = _tasks.where((item) => !_complete(item['status'])).length;
    final collection = _payments.fold<double>(0, (sum, item) => sum + _number(item['amount']));
    final date = _weekday(now.weekday) + ', ' + now.day.toString() + ' ' + _month(now.month) + ' ' + now.year.toString();

    return RefreshIndicator(
      onRefresh: _refresh,
      color: NexusTheme.violet,
      child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
        SliverPadding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 30), sliver: SliverList(delegate: SliverChildListDelegate([
          _topBar(),
          const SizedBox(height: 25),
          Text(date.toUpperCase(), style: const TextStyle(fontSize: 10, letterSpacing: 1.7, fontWeight: FontWeight.w900, color: NexusTheme.muted)),
          const SizedBox(height: 7),
          Text(greeting + ', ' + firstName, style: const TextStyle(fontSize: 27, height: 1.12, fontWeight: FontWeight.w900, letterSpacing: -.8)),
          const SizedBox(height: 7),
          Text(_admin ? 'Here is the pulse of your business today.' : 'Your workday, organised in one place.', style: const TextStyle(fontSize: 13, color: NexusTheme.muted)),
          const SizedBox(height: 21),
          _hero(now),
          const SizedBox(height: 27),
          _heading(_admin ? 'Business pulse' : 'Your work pulse', 'LIVE OVERVIEW', action: _refresh),
          const SizedBox(height: 13),
          if (_loading) const SizedBox(height: 110, child: Center(child: CircularProgressIndicator()))
          else if (_error != null) _errorPanel()
          else _metrics(issues, tasks, collection),
          const SizedBox(height: 27),
          _heading('Your shortcuts', 'QUICK ACCESS'),
          const SizedBox(height: 13),
          if (_admin) _shortcut(Icons.person_search_rounded, 'Find a customer', 'Search customer records', NexusTheme.cyan, () => _go(1)),
          _shortcut(Icons.route_rounded, _admin ? 'Team operations' : 'My assigned work', 'Tasks, shifts and field activity', NexusTheme.violet, () => _go(_admin ? 2 : 1)),
          if (_admin)
            _shortcut(Icons.receipt_long_rounded, 'Collections & finance', 'Payments and business records', NexusTheme.coral, () => _go(3))
          else
            _shortcut(Icons.calendar_month_rounded, 'Attendance history', 'Review your recorded check-ins', NexusTheme.cyan, () => _go(2)),
          _shortcut(Icons.auto_awesome_rounded, 'K&B AI assistant', 'Get help with daily operations', const Color(0xFF269B8C), () => _go(_destinations.length - 1)),
          const SizedBox(height: 27),
          _heading(_admin ? 'Recently added customers' : 'Latest assigned work', 'RECENT ACTIVITY'),
          const SizedBox(height: 13),
          _recentActivity(),
          const SizedBox(height: 24),
          _assistantBanner(),
          const SizedBox(height: 25),
          const Center(child: Text('K&B NET SERVICE  ·  © 2026', style: TextStyle(fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700, color: Color(0xFF9A9EB0)))),
        ]))),
      ]),
    );
  }

  Widget _topBar() => Row(children: [
    Container(width: 45, height: 45, decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [NexusTheme.violet, Color(0xFF8C7CFF)]), borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x332F267F), blurRadius: 13, offset: Offset(0, 6))]), child: const Icon(Icons.wifi_tethering_rounded, color: Colors.white, size: 25)),
    const SizedBox(width: 11),
    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('K&B NEXUS', style: TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w900, color: NexusTheme.violet)), Text('Management', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: -.3))])),
    _roundAction(Icons.notifications_none_rounded, () => _message('Notifications will appear here when the notification module is connected.')),
    const SizedBox(width: 8),
    _themeAction(),
    const SizedBox(width: 8),
    _roundAction(Icons.logout_rounded, widget.auth.signOut),
  ]);

  Widget _hero(DateTime now) => Container(
    height: 202,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(29), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF25264C), Color(0xFF5548C8), Color(0xFF8272F4)]), boxShadow: const [BoxShadow(color: Color(0x302F287F), blurRadius: 24, offset: Offset(0, 12))]),
    child: Stack(children: [
      Positioned(right: -48, top: -75, child: _glow(210, const Color(0x3374E2FF))),
      Positioned(right: 40, bottom: -95, child: _glow(190, const Color(0x22D5ED72))),
      Positioned(right: 22, top: 18, child: Icon(Icons.wifi_rounded, size: 92, color: Colors.white.withValues(alpha: .13))),
      Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .15), borderRadius: BorderRadius.circular(30)), child: Text(_admin ? 'ADMIN WORKSPACE' : 'STAFF WORKSPACE', style: const TextStyle(fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w900, color: Colors.white))),
          const Spacer(),
          const Icon(Icons.bolt_rounded, color: NexusTheme.lime, size: 18),
          const SizedBox(width: 4),
          const Text('NEXUS', style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w800)),
        ]),
        const Spacer(),
        const Text('Your network.\\nIn your control.', style: TextStyle(color: Colors.white, fontSize: 27, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: -.7)),
        const SizedBox(height: 8),
        Text('A clearer view of your business, every day.', style: TextStyle(color: Colors.white.withValues(alpha: .78), fontSize: 12)),
        const SizedBox(height: 13),
        Row(children: [const Icon(Icons.schedule_rounded, color: NexusTheme.lime, size: 14), const SizedBox(width: 6), Text(_two(now.hour) + ':' + _two(now.minute) + '  ·  ' + _weekday(now.weekday), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))]),
      ])),
    ]),
  );

  Widget _glow(double size, Color color) => Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color));

  Widget _metrics(int issues, int tasks, double collection) {
    final metrics = _admin
      ? [_Metric('CUSTOMERS', _customers.length.toString(), Icons.people_alt_rounded, NexusTheme.cyan), _Metric('OPEN ISSUES', issues.toString(), Icons.support_agent_rounded, NexusTheme.coral), _Metric('PENDING TASKS', tasks.toString(), Icons.bolt_rounded, NexusTheme.violet), _Metric('COLLECTED', _money(collection), Icons.currency_rupee_rounded, const Color(0xFF4E9B78))]
      : [_Metric('MY TASKS', tasks.toString(), Icons.task_alt_rounded, NexusTheme.violet), _Metric('OPEN ISSUES', issues.toString(), Icons.support_agent_rounded, NexusTheme.coral), _Metric('ATTENDANCE', _attendance.length.toString(), Icons.calendar_month_rounded, NexusTheme.cyan)];
    return SizedBox(height: 139, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: metrics.length, separatorBuilder: (_, __) => const SizedBox(width: 11), itemBuilder: (context, index) => _metricCard(metrics[index])));
  }

  Widget _metricCard(_Metric metric) => Container(width: 157, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(23), border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: .13))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Container(width: 32, height: 32, decoration: BoxDecoration(color: metric.color.withValues(alpha: .13), borderRadius: BorderRadius.circular(11)), child: Icon(metric.icon, color: metric.color, size: 18)), const Spacer(), Icon(Icons.north_east_rounded, size: 14, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .35))]),
    const Spacer(),
    Text(metric.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -.7)),
    const SizedBox(height: 3),
    Text(metric.label, style: const TextStyle(fontSize: 9, letterSpacing: 1.05, fontWeight: FontWeight.w900, color: NexusTheme.muted)),
  ]));

  Widget _shortcut(IconData icon, String title, String subtitle, Color accent, VoidCallback onTap) => Material(color: Colors.transparent, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(19), child: Padding(padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 3), child: Row(children: [
    Container(width: 45, height: 45, decoration: BoxDecoration(color: accent.withValues(alpha: .11), borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: accent, size: 22)),
    const SizedBox(width: 13),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(fontSize: 11, color: NexusTheme.muted))])),
    const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: NexusTheme.muted),
  ]))));

  Widget _recentActivity() {
    final list = _admin ? _customers.take(4).toList() : _tasks.take(4).toList();
    if (_loading) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()));
    if (list.isEmpty) return _empty('Nothing new yet', 'New activity will appear here as records are added.', Icons.inbox_outlined);
    return Column(children: list.map((item) {
      final title = (item[_admin ? 'name' : 'title'] ?? (_admin ? 'Customer' : 'Task')).toString();
      final detail = (item[_admin ? 'plan' : 'status'] ?? 'Details unavailable').toString();
      return _activity(title, detail, _admin ? Icons.wifi_rounded : Icons.assignment_outlined, _admin ? NexusTheme.cyan : NexusTheme.violet, () => _go(1));
    }).toList());
  }

  Widget _customersPage() {
    final query = _customerQuery.trim().toLowerCase();
    final filtered = _customers.where((item) => ['name', 'phone', 'address', 'plan'].map((key) => (item[key] ?? '').toString()).join(' ').toLowerCase().contains(query)).toList();
    return _listPage('Customers', 'Your connection directory', Icons.people_alt_rounded, NexusTheme.cyan, [
      TextField(onChanged: (value) => setState(() => _customerQuery = value), decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Search name, phone or plan', isDense: true)),
      const SizedBox(height: 15),
      Text(filtered.length.toString() + ' CUSTOMER RECORDS', style: const TextStyle(fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w900, color: NexusTheme.muted)),
      const SizedBox(height: 10),
      if (!_loading && filtered.isEmpty) _empty('No matching customers', 'Try another name, phone number or plan.', Icons.person_search_rounded),
      ...filtered.map(_customerTile),
    ]);
  }

  Widget _customerTile(Map<String, dynamic> item) {
    final name = (item['name'] ?? 'Customer').toString();
    final status = (item['status'] ?? 'Unknown').toString();
    return _surface(child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      leading: CircleAvatar(backgroundColor: NexusTheme.cyan.withValues(alpha: .13), child: Text(name.isEmpty ? 'C' : name[0].toUpperCase(), style: const TextStyle(color: NexusTheme.cyan, fontWeight: FontWeight.w900))),
      title: Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
      subtitle: Text((item['phone'] ?? 'No phone').toString() + '  ·  ' + (item['plan'] ?? 'No plan').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: NexusTheme.muted)),
      trailing: _status(status),
      onTap: () => _customerDetails(item),
    ));
  }

  void _customerDetails(Map<String, dynamic> item) {
    showModalBottomSheet<void>(context: context, isScrollControlled: true, backgroundColor: Theme.of(context).colorScheme.surface, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))), builder: (context) => SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(22, 16, 22, 25), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: NexusTheme.muted.withValues(alpha: .3), borderRadius: BorderRadius.circular(5)))),
      const SizedBox(height: 20),
      Text((item['name'] ?? 'Customer').toString(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 14),
      _detail('Phone', item['phone']),
      _detail('Address', item['address']),
      _detail('Plan', item['plan']),
      _detail('Monthly fee', _money(_number(item['monthlyFee']))),
      _detail('Status', item['status']),
      _detail('Due date', item['dueDate']),
    ]))));
  }

  Widget _teamPage() => _listPage('Team operations', 'People, tasks and daily coordination', Icons.groups_rounded, NexusTheme.violet, [
    _summary('TEAM MEMBERS', _staff.length.toString(), 'STAFF ACCOUNTS'),
    const SizedBox(height: 17),
    _heading('Your team', 'STAFF DIRECTORY'),
    const SizedBox(height: 10),
    if (_staff.isEmpty) _empty('No staff records to show', 'Staff accounts will appear here when available.', Icons.groups_outlined),
    ..._staff.map((item) => _activity((item['displayName'] ?? item['userId'] ?? 'Staff member').toString(), item['active'] == true ? 'Active account' : 'Inactive account', Icons.badge_outlined, NexusTheme.violet, () {})),
    const SizedBox(height: 18),
    _heading('Work queue', 'OPEN TASKS'),
    const SizedBox(height: 10),
    ..._tasks.where((item) => !_complete(item['status'])).take(12).map((item) => _activity((item['title'] ?? 'Task').toString(), (item['assignedToName'] ?? 'Unassigned').toString() + ' · ' + (item['status'] ?? 'Pending').toString(), Icons.assignment_outlined, NexusTheme.cyan, () {})),
  ]);

  Widget _workPage() => _listPage('My work', 'Your assignments and open issues', Icons.task_alt_rounded, NexusTheme.violet, [
    _summary('OPEN TASKS', _tasks.where((item) => !_complete(item['status'])).length.toString(), 'ASSIGNED WORK'),
    const SizedBox(height: 17),
    _heading('Assigned tasks', 'MY TASK LIST'),
    const SizedBox(height: 10),
    if (_tasks.isEmpty) _empty('No tasks assigned', 'New assignments will appear here.', Icons.task_alt_rounded),
    ..._tasks.map((item) => _activity((item['title'] ?? 'Task').toString(), (item['status'] ?? 'Pending').toString() + ' · Due ' + (item['dueDate'] ?? '—').toString(), Icons.assignment_outlined, NexusTheme.violet, () {})),
    const SizedBox(height: 18),
    _heading('Customer complaints', 'ISSUES'),
    const SizedBox(height: 10),
    ..._complaints.map((item) => _activity((item['subject'] ?? 'Complaint').toString(), (item['status'] ?? 'Open').toString() + ' · ' + (item['priority'] ?? 'Normal').toString() + ' priority', Icons.support_agent_rounded, NexusTheme.coral, () {})),
  ]);

  Widget _attendancePage() {
    final own = _attendance.where((item) => (item['userId'] ?? '').toString() == widget.profile.id || (item['userId'] ?? '').toString() == widget.profile.userId).toList();
    return _listPage('Attendance', 'Your recorded work history', Icons.calendar_month_rounded, NexusTheme.cyan, [
      _summary('RECORDED DAYS', own.length.toString(), 'ATTENDANCE ENTRIES'),
      const SizedBox(height: 16),
      if (own.isEmpty) _empty('No attendance entries found', 'Your recorded check-ins will appear here.', Icons.event_available_rounded),
      ...own.map((item) => _activity((item['workDate'] ?? 'Work date').toString(), 'Check-in ' + (item['checkInAt'] ?? '—').toString() + ' · Check-out ' + (item['checkOutAt'] ?? '—').toString(), Icons.access_time_rounded, NexusTheme.cyan, () {})),
      const SizedBox(height: 12),
      const Text('Attendance is displayed from saved records. This screen does not automatically mark anyone absent.', style: TextStyle(fontSize: 11, color: NexusTheme.muted, height: 1.5)),
    ]);
  }

  Widget _financePage() {
    final total = _payments.fold<double>(0, (sum, item) => sum + _number(item['amount']));
    return _listPage('Finance', 'Collections and payment history', Icons.account_balance_wallet_rounded, NexusTheme.coral, [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: const LinearGradient(colors: [Color(0xFF29264D), Color(0xFF6250C8)])), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('TOTAL RECORDED COLLECTIONS', style: TextStyle(color: Colors.white70, fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.w900)),
        const SizedBox(height: 9),
        Text(_money(total), style: const TextStyle(color: Colors.white, fontSize: 31, fontWeight: FontWeight.w900, letterSpacing: -.8)),
        const SizedBox(height: 5),
        Text(_payments.length.toString() + ' payment records', style: const TextStyle(color: Color(0xFFDCD7FF), fontSize: 11)),
      ])),
      const SizedBox(height: 22),
      _heading('Recent payments', 'PAYMENT LEDGER'),
      const SizedBox(height: 10),
      if (_payments.isEmpty) _empty('No payments recorded', 'New payment records will appear here.', Icons.receipt_long_rounded),
      ..._payments.take(30).map((item) => _activity((item['customerName'] ?? 'Customer').toString(), (item['paidAt'] ?? 'Date unavailable').toString() + ' · ' + (item['method'] ?? 'Payment').toString(), Icons.currency_rupee_rounded, NexusTheme.coral, () {}, trailing: _money(_number(item['amount'])))),
    ]);
  }

  Widget _assistantPage() => _listPage('K&B AI assistant', 'An operations companion for your team', Icons.auto_awesome_rounded, const Color(0xFF269B8C), [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF25264C), Color(0xFF5147BE), Color(0xFF287E91)])), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.auto_awesome_rounded, color: NexusTheme.lime, size: 28),
      SizedBox(height: 15),
      Text('Make every workday clearer.', style: TextStyle(color: Colors.white, fontSize: 23, height: 1.1, fontWeight: FontWeight.w900)),
      SizedBox(height: 9),
      Text('Get help understanding records, workflows and operational next steps. Responses will respect the signed-in account permissions.', style: TextStyle(color: Color(0xFFE0E2F7), fontSize: 12, height: 1.5)),
    ])),
    const SizedBox(height: 22),
    _heading('Suggested questions', 'QUICK PROMPTS'),
    const SizedBox(height: 10),
    ...( _admin ? ['Summarise today’s operations', 'What needs admin attention?', 'Explain pending complaints', 'Help me review collections'] : ['Summarise my assigned work', 'What should I complete next?', 'Show my attendance history']).map((prompt) => _activity(prompt, 'Suggested question', Icons.chat_bubble_outline_rounded, NexusTheme.violet, () => _message('The AI service endpoint is not connected yet. This is the native UI foundation, not a live AI response.'))),
    const SizedBox(height: 15),
    _surface(child: const Padding(padding: EdgeInsets.all(16), child: Text('Permission-first design: the assistant will only access information allowed for the signed-in role. It will not modify attendance, approve payments or change staff records without an authorised workflow.', style: TextStyle(color: NexusTheme.muted, fontSize: 11, height: 1.5)))),
  ]);

  Widget _listPage(String title, String subtitle, IconData icon, Color accent, List<Widget> content) => RefreshIndicator(
    onRefresh: _refresh,
    color: accent,
    child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.fromLTRB(20, 16, 20, 28), children: [
      Row(children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(color: accent.withValues(alpha: .13), borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: accent, size: 23)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -.5)), Text(subtitle, style: const TextStyle(fontSize: 11, color: NexusTheme.muted))])),
        _roundAction(Icons.refresh_rounded, _refresh),
        const SizedBox(width: 8),
        _roundAction(Icons.logout_rounded, widget.auth.signOut),
      ]),
      const SizedBox(height: 24),
      if (_loading) const LinearProgressIndicator(minHeight: 2),
      if (_error != null) _errorPanel(),
      ...content,
      const SizedBox(height: 18),
      const Center(child: Text('K&B NET SERVICE  ·  © 2026', style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: NexusTheme.muted))),
    ]),
  );

  Widget _heading(String title, String eyebrow, {VoidCallback? action}) => Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(eyebrow, style: const TextStyle(fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w900, color: NexusTheme.violet)),
      const SizedBox(height: 4),
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -.4)),
    ])),
    if (action != null) IconButton(onPressed: action, tooltip: 'Refresh data', icon: const Icon(Icons.refresh_rounded, color: NexusTheme.violet)),
  ]);

  Widget _summary(String label, String value, String footnote) => _surface(child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [
    Container(width: 4, height: 47, decoration: BoxDecoration(color: NexusTheme.violet, borderRadius: BorderRadius.circular(5))),
    const SizedBox(width: 14),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.w900, color: NexusTheme.muted)), Text(value, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: -.8))]),
    const Spacer(),
    Text(footnote, style: const TextStyle(fontSize: 9, color: NexusTheme.muted, fontWeight: FontWeight.w800)),
  ])));

  Widget _activity(String title, String subtitle, IconData icon, Color accent, VoidCallback onTap, {String? trailing}) => Material(color: Colors.transparent, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18), child: Padding(padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3), child: Row(children: [
    Container(width: 40, height: 40, decoration: BoxDecoration(color: accent.withValues(alpha: .11), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: accent, size: 19)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: NexusTheme.muted))])),
    if (trailing != null) Text(trailing, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
    const SizedBox(width: 4),
    const Icon(Icons.chevron_right_rounded, size: 18, color: NexusTheme.muted),
  ]))));

  Widget _surface({required Widget child}) => Container(margin: const EdgeInsets.only(bottom: 9), decoration: BoxDecoration(color: Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(21), border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: .14))), child: child);

  Widget _empty(String title, String description, IconData icon) => _surface(child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [
    Icon(icon, size: 30, color: NexusTheme.muted),
    const SizedBox(height: 10),
    Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
    const SizedBox(height: 5),
    Text(description, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: NexusTheme.muted, height: 1.45)),
  ])));

  Widget _errorPanel() => _surface(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Could not load live records', style: TextStyle(fontWeight: FontWeight.w900)),
    const SizedBox(height: 5),
    Text(_error ?? '', style: const TextStyle(fontSize: 11, color: NexusTheme.muted)),
    Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh_rounded), label: const Text('Try again'))),
  ])));

  Widget _assistantBanner() => Material(color: const Color(0xFFE9F7F5), borderRadius: BorderRadius.circular(23), child: InkWell(onTap: () => _go(_destinations.length - 1), borderRadius: BorderRadius.circular(23), child: Padding(padding: const EdgeInsets.all(17), child: Row(children: [
    Container(width: 42, height: 42, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF269B8C))),
    const SizedBox(width: 12),
    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('A little help goes a long way.', style: TextStyle(color: Color(0xFF1B4F4B), fontSize: 13, fontWeight: FontWeight.w900)), SizedBox(height: 3), Text('Explore the K&B operations assistant', style: TextStyle(color: Color(0xFF477A75), fontSize: 10))])),
    const Icon(Icons.arrow_forward_rounded, color: Color(0xFF269B8C)),
  ]))));

  Widget _status(String value) {
    final active = value.toLowerCase() == 'active';
    final color = active ? const Color(0xFF288B67) : NexusTheme.coral;
    return Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: color.withValues(alpha: .11), borderRadius: BorderRadius.circular(30)), child: Text(value, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: color)));
  }

  Widget _detail(String label, dynamic value) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    SizedBox(width: 105, child: Text(label, style: const TextStyle(fontSize: 11, color: NexusTheme.muted))),
    Expanded(child: Text((value ?? '—').toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
  ]));

  Widget _themeAction() => ValueListenableBuilder<ThemeMode>(
    valueListenable: NexusTheme.mode,
    builder: (context, mode, child) => _roundAction(
      mode == ThemeMode.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
      NexusTheme.toggleMode,
    ),
  );

  Widget _roundAction(IconData icon, VoidCallback onTap) => Material(color: Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: .18))), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14), child: SizedBox(width: 41, height: 41, child: Icon(icon, size: 19))));

  void _go(int index) => setState(() => _tab = index);
  void _message(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 3)));
  bool _closed(dynamic value) => const {'resolved', 'closed', 'completed'}.contains(value.toString().toLowerCase());
  bool _complete(dynamic value) => const {'completed', 'done', 'closed'}.contains(value.toString().toLowerCase());
  double _number(dynamic value) => value is num ? value.toDouble() : double.tryParse(value.toString()) ?? 0;
  String _money(double value) => '₹' + value.toStringAsFixed(value == value.roundToDouble() ? 0 : 2);
  String _two(int value) => value.toString().padLeft(2, '0');
  String _weekday(int day) => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day - 1];
  String _month(int month) => const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month - 1];
}

class _Destination {
  const _Destination(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _Metric {
  const _Metric(this.label, this.value, this.icon, this.color);
  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

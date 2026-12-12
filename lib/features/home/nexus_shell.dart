import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../auth/auth_service.dart';

const ink = Color(0xFF172033);
const muted = Color(0xFF718096);
const violet = Color(0xFF635BDB);
const cyan = Color(0xFF24B8C8);
const coral = Color(0xFFFF826D);

class NexusShell extends StatefulWidget {
  const NexusShell({super.key, required this.profile, required this.api, required this.auth});
  final KbUserProfile profile;
  final KbApiClient api;
  final KbAuthService auth;
  @override
  State<NexusShell> createState() => _NexusShellState();
}

class _NexusShellState extends State<NexusShell> {
  int tab = 0;
  bool loading = true;
  String? error;
  int customers = 0, complaints = 0, tasks = 0, payments = 0;
  List<Map<String,dynamic>> recent = [];

  @override
  void initState() { super.initState(); refresh(); }

  List<Map<String,dynamic>> items(Map<String,dynamic> response) {
    final root = response['data'] is Map ? response['data'] as Map : response;
    final list = root['items'];
    if (list is! List) return [];
    return list.whereType<Map>().map((e) => Map<String,dynamic>.from(e)).toList();
  }

  Future<void> refresh() async {
    setState(() { loading = true; error = null; });
    try {
      final result = await Future.wait([
        widget.api.get('/api/customers'), widget.api.get('/api/complaints'),
        widget.api.get('/api/tasks'), widget.api.get('/api/payments')
      ]);
      if (!mounted) return;
      final c=items(result[0]), q=items(result[1]), t=items(result[2]), p=items(result[3]);
      setState(() {
        customers=c.length;
        complaints=q.where((x)=>!['resolved','closed','completed'].contains('${x['status']}'.toLowerCase())).length;
        tasks=t.where((x)=>'${x['status']}'.toLowerCase()!='completed').length;
        payments=p.length; recent=c.take(4).toList(); loading=false;
      });
    } catch(e) { if(mounted) setState(() { error=e.toString(); loading=false; }); }
  }

  @override
  Widget build(BuildContext context) {
    final pages=[dashboard(), module('Customers','Customer profiles, plans and connection status.',Icons.people_alt_rounded,cyan),
      module(widget.profile.role=='admin'?'Team operations':'My work','Attendance, shifts, tasks, visits and team updates.',Icons.hub_rounded,violet),
      module('Finance','Collections, payments and business reports.',Icons.account_balance_wallet_rounded,coral),
      assistant()];
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: SafeArea(bottom:false, child: IndexedStack(index:tab,children:pages)),
      bottomNavigationBar: NavigationBar(
        height:72, selectedIndex:tab, backgroundColor:Colors.white,
        indicatorColor:const Color(0xFFEAE8FF),
        onDestinationSelected:(v)=>setState(()=>tab=v),
        destinations:const [
          NavigationDestination(icon:Icon(Icons.grid_view_rounded),label:'Home'),
          NavigationDestination(icon:Icon(Icons.people_alt_outlined),label:'Customers'),
          NavigationDestination(icon:Icon(Icons.hub_outlined),label:'Work'),
          NavigationDestination(icon:Icon(Icons.wallet_outlined),label:'Finance'),
          NavigationDestination(icon:Icon(Icons.auto_awesome_outlined),label:'AI help'),
        ]),
    );
  }

  Widget dashboard() => RefreshIndicator(
    onRefresh:refresh,
    child: ListView(padding:const EdgeInsets.fromLTRB(20,14,20,28),children:[
      Row(children:[
        Container(width:44,height:44,decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(15)),child:const Icon(Icons.wifi_tethering_rounded,color:violet,size:26)),
        const SizedBox(width:10),
        const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('K&B NEXUS',style:TextStyle(fontSize:10,letterSpacing:2,fontWeight:FontWeight.w900,color:muted)),
          Text('Management',style:TextStyle(fontSize:17,fontWeight:FontWeight.w800,color:ink))
        ])),
        iconButton(Icons.notifications_none_rounded,()=>message('Notifications will be connected during the feature migration.')),
        const SizedBox(width:8), iconButton(Icons.logout_rounded,widget.auth.signOut),
      ]),
      const SizedBox(height:25),
      Text('${greeting()}, ${widget.profile.displayName.split(' ').first}',style:const TextStyle(fontSize:25,fontWeight:FontWeight.w800,color:ink)),
      const SizedBox(height:5),
      Text(widget.profile.role=='admin'?'Your business at a glance.':'Your workday at a glance.',style:const TextStyle(color:muted)),
      const SizedBox(height:19),
      hero(),
      const SizedBox(height:23),
      Row(children:[const Expanded(child:Text('Live overview',style:TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:ink))),TextButton.icon(onPressed:refresh,icon:const Icon(Icons.refresh,size:17),label:const Text('Refresh'))]),
      if(loading) const Padding(padding:EdgeInsets.all(24),child:Center(child:CircularProgressIndicator()))
      else if(error!=null) card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Could not refresh data',style:TextStyle(fontWeight:FontWeight.bold)),Text(error!,style:const TextStyle(color:muted)),TextButton(onPressed:refresh,child:const Text('Try again'))]))
      else Column(children:[
        Row(children:[
          Expanded(child:statLine('CUSTOMERS','$customers',cyan)),
          Container(width:1,height:48,color:const Color(0xFFE1E5ED)),
          Expanded(child:statLine('OPEN ISSUES','$complaints',coral)),
        ]),
        const SizedBox(height:18),
        Row(children:[
          Expanded(child:statLine('PENDING WORK','$tasks',violet)),
          Container(width:1,height:48,color:const Color(0xFFE1E5ED)),
          Expanded(child:statLine('PAYMENTS','$payments',const Color(0xFF4D9B69))),
        ]),
      ]),
      const SizedBox(height:23),
      const Text('Quick actions',style:TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:ink)),
      const SizedBox(height:12),
      actionRow('Add or find a customer','Profiles, plans and connection details',Icons.person_search_rounded,cyan,1),
      actionRow('Team and shift activity','Attendance, assignments and visits',Icons.route_rounded,violet,2),
      actionRow('Review collections','Payments and business records',Icons.receipt_long_rounded,coral,3),
      actionRow('Ask K&B AI','Guidance for daily operations',Icons.auto_awesome_rounded,const Color(0xFF188C91),4),
      const SizedBox(height:23),
      const Text('Recent connections',style:TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:ink)),
      const SizedBox(height:10),
      card(recent.isEmpty?const Padding(padding:EdgeInsets.all(14),child:Text('No customer records to show yet.',style:TextStyle(color:muted))):Column(children:recent.asMap().entries.map((e){
        final name='${e.value['name']??'Customer'}';
        return ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:10),leading:CircleAvatar(backgroundColor:const Color(0xFFEAE8FF),child:Text(name.isEmpty?'C':name[0].toUpperCase(),style:const TextStyle(color:violet,fontWeight:FontWeight.bold))),title:Text(name,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text('${e.value['plan']??'Connection details'}',style:const TextStyle(color:muted,fontSize:12)),trailing:const Icon(Icons.chevron_right,color:muted),onTap:()=>setState(()=>tab=1));
      }).toList())),
      const SizedBox(height:18),
      InkWell(onTap:()=>setState(()=>tab=4),borderRadius:BorderRadius.circular(22),child:Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:const Color(0xFFE8F7F7),borderRadius:BorderRadius.circular(22)),child:const Row(children:[CircleAvatar(backgroundColor:Colors.white,child:Icon(Icons.auto_awesome,color:Color(0xFF188C91))),SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Meet your K&B AI assistant',style:TextStyle(fontWeight:FontWeight.w800,color:ink)),Text('A new way to get help with daily operations.',style:TextStyle(fontSize:11,color:muted))])),Icon(Icons.arrow_forward,color:Color(0xFF188C91))]))),
      const SizedBox(height:20),
      const Center(child:Text('K&B NET SERVICE  ·  © 2026',style:TextStyle(fontSize:10,letterSpacing:1.2,color:Color(0xFF9AA3B2),fontWeight:FontWeight.w700))),
    ]),
  );

  String greeting(){final h=DateTime.now().hour;return h<12?'Good morning':h<17?'Good afternoon':'Good evening';}

  Widget hero()=>Container(height:174,padding:const EdgeInsets.all(22),decoration:BoxDecoration(borderRadius:BorderRadius.circular(27),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF202448),Color(0xFF5147BE),Color(0xFF786AF0)]),boxShadow:const[BoxShadow(color:Color(0x332D286F),blurRadius:20,offset:Offset(0,10))]),child:Stack(children:[
    Positioned(right:-15,top:-45,child:Container(width:150,height:150,decoration:const BoxDecoration(shape:BoxShape.circle,color:Color(0x227FE8FF)))),
    Positioned(right:18,top:7,child:Icon(Icons.wifi_rounded,size:86,color:Colors.white.withValues(alpha:.18))),
    Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),decoration:BoxDecoration(color:Colors.white.withValues(alpha:.15),borderRadius:BorderRadius.circular(30)),child:Text(widget.profile.role.toUpperCase()+' WORKSPACE',style:const TextStyle(color:Colors.white,fontSize:9,letterSpacing:1.5,fontWeight:FontWeight.w800))),
      const Spacer(),
      const Text('Your network.\nIn your control.',style:TextStyle(color:Colors.white,fontSize:24,height:1.12,fontWeight:FontWeight.w800)),
      const SizedBox(height:7),const Text('One clear view of daily operations.',style:TextStyle(color:Color(0xFFDAD9FF),fontSize:12)),
    ]),
  ]));

  Widget statLine(String label,String value,Color accent)=>Padding(
    padding:const EdgeInsets.symmetric(horizontal:5,vertical:5),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label,style:const TextStyle(fontSize:9,letterSpacing:1.15,fontWeight:FontWeight.w800,color:muted)),
      const SizedBox(height:5),
      Row(children:[
        Container(width:5,height:23,decoration:BoxDecoration(color:accent,borderRadius:BorderRadius.circular(5))),
        const SizedBox(width:9),
        Text(value,style:const TextStyle(fontSize:27,fontWeight:FontWeight.w800,color:ink)),
      ]),
    ]),
  );

  Widget actionRow(String title,String subtitle,IconData icon,Color accent,int destination)=>InkWell(
    onTap:()=>setState(()=>tab=destination),
    child:Padding(padding:const EdgeInsets.symmetric(vertical:13),child:Row(children:[
      SizedBox(width:42,height:42,child:DecoratedBox(decoration:BoxDecoration(color:accent.withValues(alpha:.10),shape:BoxShape.circle),child:Icon(icon,color:accent,size:21))),
      const SizedBox(width:14),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w700,color:ink)),
        const SizedBox(height:3),
        Text(subtitle,style:const TextStyle(fontSize:11,color:muted)),
      ])),
      const Icon(Icons.arrow_forward_ios_rounded,size:14,color:Color(0xFF9AA3B2)),
    ])),
  );

  Widget module(String title,String description,IconData icon,Color color)=>ListView(padding:const EdgeInsets.all(22),children:[
    Row(children:[CircleAvatar(backgroundColor:color.withValues(alpha:.13),child:Icon(icon,color:color)),const SizedBox(width:12),Expanded(child:Text(title,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:ink))),iconButton(Icons.logout,widget.auth.signOut)]),
    const SizedBox(height:12),Text(description,style:const TextStyle(color:muted)),
    const SizedBox(height:24),
    card(const Padding(padding:EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Icon(Icons.construction_rounded,color:violet,size:28),SizedBox(height:12),
      Text('New native Android workspace',style:TextStyle(fontWeight:FontWeight.w800,fontSize:17,color:ink)),
      SizedBox(height:8),
      Text('This module is being rebuilt for Flutter. Existing business workflows and permissions will be connected in the migration stages; the old web layout is not being reused.',style:TextStyle(color:muted,height:1.45,fontSize:13)),
    ]))),
  ]);

  Widget assistant()=>ListView(padding:const EdgeInsets.all(20),children:[
    Row(children:[Container(width:46,height:46,decoration:BoxDecoration(gradient:const LinearGradient(colors:[violet,cyan]),borderRadius:BorderRadius.circular(15)),child:const Icon(Icons.auto_awesome,color:Colors.white)),const SizedBox(width:12),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('K&B AI assistant',style:TextStyle(fontSize:21,fontWeight:FontWeight.w800,color:ink)),Text('Your in-app operations guide',style:TextStyle(color:muted,fontSize:12))]))]),
    const SizedBox(height:22),
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(colors:[Color(0xFF202448),Color(0xFF5147BE)])),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.auto_awesome,color:Color(0xFFD6F36A),size:28),SizedBox(height:12),Text('A smarter way to manage your day.',style:TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w800)),SizedBox(height:8),Text('Get help understanding K&B workflows, records and next steps. Answers will respect your account permissions.',style:TextStyle(color:Color(0xFFDAD9FF),fontSize:12,height:1.45))])),
    const SizedBox(height:24),const Text('Suggested questions',style:TextStyle(fontSize:17,fontWeight:FontWeight.w800,color:ink)),
    const SizedBox(height:10),
    ...((widget.profile.role=='admin'?['Summarise today’s operations','What needs admin attention?','Explain pending complaints','Help me understand collections']:['Summarise my assigned work','What should I do next?','Explain my attendance status'])).map((q)=>Padding(padding:const EdgeInsets.only(bottom:9),child:card(ListTile(leading:const Icon(Icons.chat_bubble_outline,color:violet),title:Text(q,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600)),trailing:const Icon(Icons.arrow_outward,size:17,color:muted),onTap:()=>message('The secure K&B AI service endpoint is not connected yet. This assistant interface is ready for that integration.'))))),
    const SizedBox(height:10),
    card(const Padding(padding:EdgeInsets.all(15),child:Text('Safety by design: the assistant will only read information permitted for the signed-in role. It will not alter attendance, approve payments or change staff records without an authorised action.',style:TextStyle(color:muted,fontSize:11,height:1.45)))),
  ]);

  Widget card(Widget child)=>Container(margin:const EdgeInsets.only(bottom:1),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20),border:Border.all(color:const Color(0xFFE9EDF4))),child:child);
  Widget iconButton(IconData icon,VoidCallback action)=>Material(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14),side:const BorderSide(color:Color(0xFFE9EDF4))),child:InkWell(onTap:action,borderRadius:BorderRadius.circular(14),child:SizedBox(width:42,height:42,child:Icon(icon,color:ink,size:20))));
  void message(String value)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value),behavior:SnackBarBehavior.floating));
}

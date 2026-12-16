import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const NexusPreviewApp());

abstract final class P {
  static const violet=Color(0xFF6752E8), deep=Color(0xFF34286F), ink=Color(0xFF24243D);
  static const muted=Color(0xFF85849B), canvas=Color(0xFFF6F5FA), cyan=Color(0xFF36BBD0);
  static const coral=Color(0xFFF27969), lime=Color(0xFFC4E36B), amber=Color(0xFFD99B36);
  static const teal=Color(0xFF169B88), lilac=Color(0xFFECE8FF), mint=Color(0xFFE0F4EE);
  static const peach=Color(0xFFFFE8E2), butter=Color(0xFFFFF1D4), dark=Color(0xFF11111E);
  static const darkSurface=Color(0xFF1D1D2D);
}
class NexusPreviewApp extends StatefulWidget {
  const NexusPreviewApp({super.key});
  @override State<NexusPreviewApp> createState()=>_NexusPreviewAppState();
}
class _NexusPreviewAppState extends State<NexusPreviewApp>{
  final GlobalKey<NavigatorState> navigatorKey=GlobalKey<NavigatorState>();
  ThemeMode mode=ThemeMode.light;
  ThemeData buildTheme(Brightness brightness){
    final dark=brightness==Brightness.dark;
    final scheme=ColorScheme.fromSeed(seedColor:P.violet,brightness:brightness).copyWith(primary:P.violet,secondary:P.cyan,surface:dark?P.darkSurface:Colors.white);
    return ThemeData(
      useMaterial3:true,brightness:brightness,colorScheme:scheme,
      scaffoldBackgroundColor:dark?P.dark:P.canvas,dividerColor:dark?Colors.white12:const Color(0xFFEAE8F1),
      splashFactory:InkSparkle.splashFactory,
      cardTheme:CardThemeData(color:dark?P.darkSurface:Colors.white,elevation:0,margin:EdgeInsets.zero),
      inputDecorationTheme:InputDecorationTheme(
        filled:true,fillColor:dark?const Color(0xFF29283B):Colors.white,
        hintStyle:const TextStyle(color:P.muted,fontSize:12),
        contentPadding:const EdgeInsets.symmetric(horizontal:15,vertical:13),
        border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:BorderSide.none),
        enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:BorderSide.none),
        focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:P.violet,width:1.4)),
      ),
      navigationBarTheme:NavigationBarThemeData(
        height:69,backgroundColor:dark?P.darkSurface:Colors.white,
        indicatorColor:dark?P.violet.withValues(alpha:.25):P.lilac,
        labelTextStyle:WidgetStateProperty.resolveWith((s)=>TextStyle(fontSize:9,fontWeight:s.contains(WidgetState.selected)?FontWeight.w900:FontWeight.w600)),
      ),
    );
  }
  @override Widget build(BuildContext context)=>MaterialApp(
    title:'K&B Management Nexus',debugShowCheckedModeBanner:false,
    navigatorKey:navigatorKey,
    theme:buildTheme(Brightness.light),darkTheme:buildTheme(Brightness.dark),themeMode:mode,
    home:NexusSignIn(onEnter:(name,role)=>navigatorKey.currentState!.pushReplacement(PageRouteBuilder<void>(
      transitionDuration:const Duration(milliseconds:430),
      pageBuilder:(_,animation,__)=>FadeTransition(opacity:animation,child:NexusShell(name:name,role:role,onTheme:()=>setState(()=>mode=mode==ThemeMode.dark?ThemeMode.light:ThemeMode.dark))),
    ))),
  );
}
class NexusSignIn extends StatefulWidget {
  const NexusSignIn({super.key,required this.onEnter});
  final void Function(String,String) onEnter;
  @override State<NexusSignIn> createState()=>_NexusSignInState();
}
class _NexusSignInState extends State<NexusSignIn>{
  final user=TextEditingController(text:'Brajraj'),password=TextEditingController(text:'preview-only');
  String role='admin';bool visible=false,remember=true;
  @override void dispose(){user.dispose();password.dispose();super.dispose();}
  void enter(){
    if(user.text.trim().isEmpty||password.text.isEmpty){snack(context,'Enter a preview name and password.');return;}
    widget.onEnter(user.text.trim(),role);
  }
  @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:LayoutBuilder(builder:(context,box)=>SingleChildScrollView(
    padding:const EdgeInsets.fromLTRB(24,17,24,24),
    child:ConstrainedBox(constraints:BoxConstraints(minHeight:box.maxHeight-40),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[const NexusLogo(size:46),const SizedBox(width:11),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('K&B NEXUS',style:TextStyle(color:ink(context),fontSize:14,fontWeight:FontWeight.w900,letterSpacing:.8)),
        const Text('MANAGEMENT SYSTEM',style:TextStyle(color:P.muted,fontSize:8,fontWeight:FontWeight.w900,letterSpacing:1)),
      ])]),
      const SizedBox(height:27),const _SignArtwork(),const SizedBox(height:24),
      Text('Welcome back.',style:TextStyle(color:ink(context),fontSize:31,height:1.05,letterSpacing:-1.2,fontWeight:FontWeight.w900)),
      const SizedBox(height:7),const Text('One clear place for every K&B connection.',style:TextStyle(color:P.muted,fontSize:12)),
      const SizedBox(height:21),const _FieldLabel('ACCOUNT TYPE'),const SizedBox(height:8),
      Row(children:[
        _RoleCard(label:'Administrator',sub:'Manage the business',icon:Icons.admin_panel_settings_rounded,selected:role=='admin',onTap:()=>setState(()=>role='admin')),
        const SizedBox(width:9),
        _RoleCard(label:'Staff member',sub:'Your daily workspace',icon:Icons.badge_rounded,selected:role=='staff',onTap:()=>setState(()=>role='staff')),
      ]),
      const SizedBox(height:17),const _FieldLabel('USER ID'),const SizedBox(height:7),
      TextField(controller:user,textInputAction:TextInputAction.next,decoration:const InputDecoration(prefixIcon:Icon(Icons.person_outline_rounded,color:P.violet),hintText:'Enter your K&B user ID')),
      const SizedBox(height:13),const _FieldLabel('PASSWORD'),const SizedBox(height:7),
      TextField(controller:password,obscureText:!visible,onSubmitted:(_)=>enter(),decoration:InputDecoration(
        prefixIcon:const Icon(Icons.lock_outline_rounded,color:P.violet),hintText:'Enter your password',
        suffixIcon:IconButton(onPressed:()=>setState(()=>visible=!visible),icon:Icon(visible?Icons.visibility_off_rounded:Icons.visibility_rounded)),
      )),
      Row(children:[
        Checkbox(value:remember,activeColor:P.violet,visualDensity:VisualDensity.compact,onChanged:(v)=>setState(()=>remember=v??false)),
        const Text('Keep me signed in',style:TextStyle(color:P.muted,fontSize:10)),const Spacer(),
        TextButton(onPressed:()=>snack(context,'Account help will be connected after the design phase.'),child:const Text('Need help?',style:TextStyle(fontSize:10))),
      ]),
      const SizedBox(height:7),SizedBox(width:double.infinity,height:52,child:FilledButton(
        onPressed:enter,style:FilledButton.styleFrom(backgroundColor:P.violet,foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),elevation:3),
        child:const Row(mainAxisAlignment:MainAxisAlignment.center,children:[Text('Enter workspace',style:TextStyle(fontWeight:FontWeight.w900,fontSize:13)),SizedBox(width:9),Icon(Icons.arrow_forward_rounded,size:17)]),
      )),
      const SizedBox(height:13),Container(padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:P.lilac.withValues(alpha:.65),borderRadius:BorderRadius.circular(13)),child:const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Icon(Icons.info_outline_rounded,color:P.violet,size:15),SizedBox(width:8),
        Expanded(child:Text('DESIGN PREVIEW ONLY · This sample sign-in opens local demo data. No account is authenticated and Firebase is not connected.',style:TextStyle(color:P.muted,fontSize:8.5,height:1.45,fontWeight:FontWeight.w700))),
      ])),
      const SizedBox(height:18),const Center(child:Text('K&B NET SERVICE  ·  © 2026',style:TextStyle(color:P.muted,fontSize:8.5,letterSpacing:1.1,fontWeight:FontWeight.w800))),
    ])),
  ))));
}
class _SignArtwork extends StatelessWidget {
  const _SignArtwork();
  @override Widget build(BuildContext context)=>Container(
    height:140,width:double.infinity,clipBehavior:Clip.antiAlias,
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(25),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF29214F),Color(0xFF5948C0),Color(0xFF8974EC)])),
    child:Stack(children:[
      Positioned.fill(child:CustomPaint(painter:_NetworkPainter())),
      const Positioned(left:18,top:21,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('CONNECTED.',style:TextStyle(color:P.lime,fontSize:8,fontWeight:FontWeight.w900,letterSpacing:2)),
        SizedBox(height:8),Text('Clarity across\\nevery connection.',style:TextStyle(color:Colors.white,fontSize:22,height:1.05,letterSpacing:-.6,fontWeight:FontWeight.w900)),
        SizedBox(height:7),Text('PEOPLE  ·  PLANS  ·  PAYMENTS  ·  SERVICE',style:TextStyle(color:Colors.white70,fontSize:7.5)),
      ])),
      const Positioned(right:36,bottom:29,child:Icon(Icons.hub_rounded,color:Colors.white,size:37)),
    ]),
  );
}
class _NetworkPainter extends CustomPainter{
  @override void paint(Canvas canvas,Size size){
    final paint=Paint()..color=Colors.white.withValues(alpha:.12)..style=PaintingStyle.stroke;
    for(var i=0;i<5;i++){final path=Path()..moveTo(size.width*.48,size.height*i/6)..cubicTo(size.width*.65,size.height*.2,size.width*.75,size.height*.8,size.width,size.height*i/6);canvas.drawPath(path,paint);}
    for(final point in [Offset(size.width*.56,size.height*.25),Offset(size.width*.75,size.height*.7),Offset(size.width*.91,size.height*.4)]){canvas.drawCircle(point,3,Paint()..color=P.cyan);}
  }
  @override bool shouldRepaint(covariant _NetworkPainter oldDelegate)=>false;
}
class _FieldLabel extends StatelessWidget{const _FieldLabel(this.text);final String text;@override Widget build(BuildContext context)=>Text(text,style:const TextStyle(color:P.muted,fontSize:8.5,fontWeight:FontWeight.w900,letterSpacing:1.1));}
class _RoleCard extends StatelessWidget{
  const _RoleCard({required this.label,required this.sub,required this.icon,required this.selected,required this.onTap});
  final String label,sub;final IconData icon;final bool selected;final VoidCallback onTap;
  @override Widget build(BuildContext context)=>Expanded(child:Material(
    color:selected?P.lilac:Theme.of(context).colorScheme.surface,borderRadius:BorderRadius.circular(15),
    child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(15),child:Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(borderRadius:BorderRadius.circular(15),border:Border.all(color:selected?P.violet:Theme.of(context).dividerColor,width:selected?1.3:1)),child:Row(children:[
      Icon(icon,color:P.violet,size:19),const SizedBox(width:7),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(label,maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(color:selected?P.deep:ink(context),fontSize:9,fontWeight:FontWeight.w900)),
        const SizedBox(height:2),Text(sub,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:P.muted,fontSize:7)),
      ])),if(selected)const Icon(Icons.check_circle_rounded,color:P.violet,size:14),
    ]))),
  ));
}
class NexusLogo extends StatelessWidget{
  const NexusLogo({super.key,this.size=42});final double size;
  @override Widget build(BuildContext context)=>Container(width:size,height:size,decoration:BoxDecoration(
    gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[P.deep,P.violet,P.cyan]),
    borderRadius:BorderRadius.circular(size*.31),boxShadow:[BoxShadow(color:P.violet.withValues(alpha:.2),blurRadius:size*.3,offset:Offset(0,size*.1))],
  ),child:CustomPaint(painter:_LogoPainter()));
}
class _LogoPainter extends CustomPainter{
  @override void paint(Canvas canvas,Size size){
    final line=Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=size.width*.065..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
    final path=Path()..moveTo(size.width*.25,size.height*.34)..cubicTo(size.width*.33,size.height*.19,size.width*.62,size.height*.18,size.width*.72,size.height*.33)..cubicTo(size.width*.81,size.height*.47,size.width*.67,size.height*.56,size.width*.42,size.height*.73)..cubicTo(size.width*.3,size.height*.82,size.width*.23,size.height*.73,size.width*.31,size.height*.62)..cubicTo(size.width*.4,size.height*.5,size.width*.64,size.height*.51,size.width*.75,size.height*.68);
    canvas.drawPath(path,line);canvas.drawCircle(Offset(size.width*.75,size.height*.68),size.width*.06,Paint()..color=P.lime);
  }
  @override bool shouldRepaint(covariant _LogoPainter oldDelegate)=>false;
}

class Dest{const Dest(this.id,this.label,this.group,this.icon,this.description,{this.adminOnly=false});final String id,label,group,description;final IconData icon;final bool adminOnly;}
const destinations=<Dest>[
  Dest('overview','Overview','HOME',Icons.space_dashboard_rounded,'Business pulse and next actions'),
  Dest('customers','Customers','DIRECTORY',Icons.people_alt_rounded,'Connections, accounts and customer history'),
  Dest('staff','Staff & admins','DIRECTORY',Icons.groups_rounded,'People, access and staff profiles',adminOnly:true),
  Dest('plans','Plans & pricing','DIRECTORY',Icons.wifi_rounded,'Internet plans, providers and pricing',adminOnly:true),
  Dest('complaints','Complaints','SERVICE DESK',Icons.support_agent_rounded,'Tickets, priority and resolution'),
  Dest('tasks','Tasks & assignments','SERVICE DESK',Icons.task_alt_rounded,'Work queue, assignees and due dates'),
  Dest('installations','Installations','SERVICE DESK',Icons.home_repair_service_rounded,'New connections, upgrades and repairs'),
  Dest('inventory','Inventory','SERVICE DESK',Icons.inventory_2_rounded,'Routers, cables and stock movements',adminOnly:true),
  Dest('visits','Field visits','SERVICE DESK',Icons.route_rounded,'Scheduled and completed field work'),
  Dest('map','Staff location map','SERVICE DESK',Icons.map_rounded,'Shift-scoped location overview',adminOnly:true),
  Dest('payments','Payments','FINANCE',Icons.currency_rupee_rounded,'Collections and payment ledger'),
  Dest('subscriptions','Subscriptions','FINANCE',Icons.autorenew_rounded,'Renewals, periods and due dates'),
  Dest('invoices','Invoices','FINANCE',Icons.receipt_long_rounded,'Invoices, balances and status',adminOnly:true),
  Dest('expenses','Expenses & reports','FINANCE',Icons.query_stats_rounded,'Outgoings and finance reports',adminOnly:true),
  Dest('attendance','Attendance & shifts','WORKPLACE',Icons.calendar_month_rounded,'Check-ins, check-outs and corrections'),
  Dest('calendar','Calendar','WORKPLACE',Icons.event_note_rounded,'Tasks, visits and attendance by date'),
  Dest('announcements','Announcements','WORKPLACE',Icons.campaign_rounded,'Official team updates'),
  Dest('messages','Messages & groups','WORKPLACE',Icons.forum_rounded,'Direct conversations and group chat'),
  Dest('notifications','Notifications','SYSTEM',Icons.notifications_rounded,'Approvals, reminders and updates'),
  Dest('audit','Activity & audit trail','SYSTEM',Icons.history_rounded,'Who changed what and when',adminOnly:true),
  Dest('data','Data centre','SYSTEM',Icons.account_tree_rounded,'How customer, staff, plans and money records connect',adminOnly:true),
  Dest('settings','Settings','SYSTEM',Icons.settings_rounded,'Account, language and appearance'),
  Dest('assistant','Nexus AI assistant','ASSISTANT',Icons.auto_awesome_rounded,'Help with daily operations'),
];
class DemoRecord{
  const DemoRecord({required this.id,required this.title,required this.subtitle,required this.status,required this.icon,required this.color,required this.fields,this.amount});
  final String id,title,subtitle,status;final IconData icon;final Color color;final Map<String,String> fields;final int? amount;
}
DemoRecord rec(String id,String title,String subtitle,String status,IconData icon,Color color,Map<String,String> fields,{int? amount})=>DemoRecord(id:id,title:title,subtitle:subtitle,status:status,icon:icon,color:color,fields:fields,amount:amount);

abstract final class Demo{
  static final customers=<DemoRecord>[
    rec('KB-2048','Ravi Patel','Naroda · 98765 43210','Active',Icons.wifi_rounded,P.cyan,{'Customer ID':'KB-2048','Mobile':'98765 43210','Area':'Naroda, Ahmedabad','Plan':'Home Fibre 30 Mbps','Monthly fee':'₹ 549','Due date':'18 Dec 2026','Assigned staff':'Kunal Patel','Connection':'RailWire Fibre','Joined':'12 Feb 2024','Last payment':'₹ 549 · 12 Dec 2026'}),
    rec('KB-2041','Nisha Shah','Nikol · 98250 11820','Active',Icons.wifi_rounded,P.teal,{'Customer ID':'KB-2041','Mobile':'98250 11820','Area':'Nikol, Ahmedabad','Plan':'Fibre Plus 50 Mbps','Monthly fee':'₹ 749','Due date':'22 Dec 2026','Assigned staff':'Dhruv Shah','Connection':'BSNL Fibre'},amount:749),
    rec('KB-2037','Amit Prajapati','Kathwada · 99091 22018','Payment due',Icons.currency_rupee_rounded,P.coral,{'Customer ID':'KB-2037','Mobile':'99091 22018','Area':'Kathwada, Ahmedabad','Plan':'Home Fibre 30 Mbps','Monthly fee':'₹ 549','Due date':'12 Dec 2026','Assigned staff':'Rohit Parmar'},amount:549),
    rec('KB-2029','Mehul Parmar','Haridarshan · 98980 77124','Complaint open',Icons.support_agent_rounded,P.amber,{'Customer ID':'KB-2029','Mobile':'98980 77124','Area':'Haridarshan, Ahmedabad','Plan':'Fibre Max 100 Mbps','Monthly fee':'₹ 999','Due date':'25 Dec 2026','Assigned staff':'Kunal Patel','Open issue':'Internet speed fluctuation'},amount:999),
    rec('KB-2018','Kavita Joshi','Vastral · 97244 11823','Active',Icons.wifi_rounded,P.violet,{'Customer ID':'KB-2018','Mobile':'97244 11823','Area':'Vastral, Ahmedabad','Plan':'Internet + IPTV 50 Mbps','Monthly fee':'₹ 899','Due date':'28 Dec 2026','Assigned staff':'Dhruv Shah'},amount:899),
  ];
  static final staff=<DemoRecord>[
    rec('ST-001','Kunal Patel','Field technician · Naroda','On field',Icons.person_pin_circle_rounded,P.teal,{'Staff ID':'ST-001','Role':'Field Technician','Phone':'98790 12010','Zone':'Naroda / Kathwada','Shift':'08:00 AM – 07:00 PM','Today tasks':'4','Attendance':'Present · 08:04 AM','Collection recorded':'₹ 3,450','Account':'Active'}),
    rec('ST-002','Dhruv Shah','Support executive · Office','Available',Icons.support_agent_rounded,P.violet,{'Staff ID':'ST-002','Role':'Support Executive','Phone':'98240 61182','Zone':'Office / Remote support','Shift':'08:00 AM – 07:00 PM','Today tasks':'3','Attendance':'Present · 08:16 AM','Collection recorded':'₹ 2,100','Account':'Active'}),
    rec('ST-003','Rohit Parmar','Installation team · Nikol','On field',Icons.home_repair_service_rounded,P.cyan,{'Staff ID':'ST-003','Role':'Installation Team','Phone':'99788 14216','Zone':'Nikol / Odhav','Shift':'08:00 AM – 07:00 PM','Today tasks':'2','Attendance':'Present · 08:31 AM','Account':'Active'}),
    rec('ST-004','Amit Desai','Service executive · Ahmedabad','Awaiting check-in',Icons.badge_rounded,P.amber,{'Staff ID':'ST-004','Role':'Service Executive','Phone':'98980 50124','Zone':'Vastral / Bapunagar','Shift':'08:00 AM – 07:00 PM','Today tasks':'1','Attendance':'No check-in record yet','Account':'Active'}),
  ];
  static final plans=<DemoRecord>[
    rec('PL-030','Home Fibre 30','RailWire · Broadband only','Active',Icons.wifi_rounded,P.cyan,{'Plan code':'PL-030','Provider':'RailWire','Speed':'30 Mbps','Monthly data':'1.5 TB','Price':'₹ 549 / month','Service':'Internet','Connection':'Fibre','GST':'Included','Customers using':'428'},amount:549),
    rec('PL-050','Fibre Plus 50','BSNL · Broadband','Active',Icons.speed_rounded,P.violet,{'Plan code':'PL-050','Provider':'BSNL','Speed':'50 Mbps','Monthly data':'2 TB','Price':'₹ 749 / month','Service':'Internet','Connection':'Fibre','Customers using':'316'},amount:749),
    rec('PL-100','Fibre Max 100','One Broadband · Premium','Active',Icons.bolt_rounded,P.coral,{'Plan code':'PL-100','Provider':'One Broadband','Speed':'100 Mbps','Monthly data':'Unlimited*','Price':'₹ 999 / month','Service':'Internet','Connection':'Fibre','Customers using':'184'},amount:999),
    rec('PL-IPTV','Internet + IPTV','RailWire · Internet + TV','Active',Icons.live_tv_rounded,P.teal,{'Plan code':'PL-IPTV','Provider':'RailWire','Speed':'50 Mbps','Monthly data':'2 TB','Price':'₹ 899 / month','Channels':'400+','Service':'Internet + IPTV'},amount:899),
    rec('PL-AIR','Air Fibre 30','Tikona · Wireless access','Archived',Icons.cell_tower_rounded,P.amber,{'Plan code':'PL-AIR','Provider':'Tikona','Speed':'30 Mbps','Monthly data':'1 TB','Price':'₹ 649 / month','Connection':'Air Fibre'},amount:649),
  ];
  static final complaints=<DemoRecord>[
    rec('TK-7712','Internet speed fluctuation','Mehul Parmar · KB-2029','Open · High',Icons.speed_rounded,P.coral,{'Ticket':'TK-7712','Customer':'Mehul Parmar · KB-2029','Issue':'Internet speed fluctuation','Priority':'High','Assigned to':'Kunal Patel','Created':'16 Dec 2026 · 09:18 AM','Next step':'Signal quality inspection'}),
    rec('TK-7709','Router not powering on','Ravi Patel · KB-2048','In progress',Icons.router_rounded,P.violet,{'Ticket':'TK-7709','Customer':'Ravi Patel · KB-2048','Priority':'Normal','Assigned to':'Rohit Parmar','Created':'16 Dec 2026 · 08:42 AM'}),
    rec('TK-7688','Connection restored','Kavita Joshi · KB-2018','Resolved',Icons.check_circle_rounded,P.teal,{'Ticket':'TK-7688','Customer':'Kavita Joshi · KB-2018','Priority':'Low','Assigned to':'Dhruv Shah','Resolved':'15 Dec 2026 · 04:22 PM','Resolution':'Fibre connector cleaned'}),
  ];
  static final tasks=<DemoRecord>[
    rec('TS-3201','Inspect signal levels','Mehul Parmar · Naroda','In progress',Icons.network_check_rounded,P.violet,{'Task ID':'TS-3201','Customer':'Mehul Parmar · KB-2029','Assigned to':'Kunal Patel','Priority':'High','Due':'Today · 11:30 AM','Checklist':'Signal check · Router test · Customer confirmation'}),
    rec('TS-3202','Collect monthly payment','Amit Prajapati · Kathwada','Pending',Icons.currency_rupee_rounded,P.coral,{'Task ID':'TS-3202','Customer':'Amit Prajapati · KB-2037','Assigned to':'Rohit Parmar','Priority':'Normal','Due':'Today · 02:00 PM','Checklist':'Contact customer · Confirm payment · Record receipt'}),
    rec('TS-3203','Complete new installation','New connection · Nikol','Completed',Icons.home_repair_service_rounded,P.teal,{'Task ID':'TS-3203','Customer':'New connection · Nikol','Assigned to':'Rohit Parmar','Due':'Today · 10:00 AM'}),
  ];
  static final payments=<DemoRecord>[
    rec('PY-88041','Ravi Patel','UPI · Plan renewal · 12:04 PM','Received',Icons.currency_rupee_rounded,P.teal,{'Receipt':'PY-88041','Customer':'Ravi Patel · KB-2048','Amount':'₹ 549','Method':'UPI','Reference':'UPI-7612-8841','Recorded by':'Dhruv Shah','Date':'16 Dec 2026 · 12:04 PM','For period':'Dec 2026'},amount:549),
    rec('PY-88040','Nisha Shah','Cash · Fibre Plus · 10:32 AM','Received',Icons.currency_rupee_rounded,P.teal,{'Receipt':'PY-88040','Customer':'Nisha Shah · KB-2041','Amount':'₹ 749','Method':'Cash','Recorded by':'Brajraj','Date':'16 Dec 2026 · 10:32 AM'},amount:749),
    rec('PY-88031','Amit Prajapati','Payment due · Nov renewal','Pending',Icons.schedule_rounded,P.coral,{'Receipt':'PY-88031','Customer':'Amit Prajapati · KB-2037','Amount':'₹ 549','Method':'—','Recorded by':'—','Due date':'12 Dec 2026'},amount:549),
  ];
  static final subscriptions=<DemoRecord>[
    rec('SU-2048','Ravi Patel','Home Fibre 30 Mbps · Renews 18 Jan','Active',Icons.autorenew_rounded,P.teal,{'Subscription':'SU-2048','Customer':'Ravi Patel · KB-2048','Plan':'Home Fibre 30 Mbps','Start':'19 Dec 2026','End':'18 Jan 2027','Amount':'₹ 549','Payment':'Paid'}),
    rec('SU-2037','Amit Prajapati','Home Fibre 30 Mbps · Renewal due','Payment due',Icons.event_busy_rounded,P.coral,{'Subscription':'SU-2037','Customer':'Amit Prajapati · KB-2037','Plan':'Home Fibre 30 Mbps','Start':'13 Nov 2026','End':'12 Dec 2026','Amount':'₹ 549','Payment':'Pending'}),
  ];
  static final invoices=<DemoRecord>[
    rec('INV-88041','Ravi Patel','December 2026 · ₹ 549','Paid',Icons.receipt_long_rounded,P.teal,{'Invoice':'INV-88041','Customer':'Ravi Patel · KB-2048','Period':'Dec 2026','Subtotal':'₹ 465.25','CGST 9%':'₹ 41.87','SGST 9%':'₹ 41.87','Total':'₹ 549','Paid':'₹ 549','Balance':'₹ 0'}),
    rec('INV-88031','Amit Prajapati','November 2026 · ₹ 549','Overdue',Icons.receipt_long_rounded,P.coral,{'Invoice':'INV-88031','Customer':'Amit Prajapati · KB-2037','Period':'Nov 2026','Total':'₹ 549','Paid':'₹ 0','Balance':'₹ 549','Due date':'12 Dec 2026'}),
  ];
  static final expenses=<DemoRecord>[
    rec('EX-1182','Fibre cable purchase','Network materials · 16 Dec','Recorded',Icons.cable_rounded,P.violet,{'Expense ID':'EX-1182','Category':'Network materials','Amount':'₹ 4,800','Paid by':'Brajraj','Method':'UPI','Date':'16 Dec 2026'},amount:4800),
    rec('EX-1178','Technician travel','Field operations · 15 Dec','Recorded',Icons.directions_car_rounded,P.cyan,{'Expense ID':'EX-1178','Category':'Travel','Amount':'₹ 650','Paid by':'Kunal Patel','Method':'Cash','Date':'15 Dec 2026'},amount:650),
  ];
  static final installations=<DemoRecord>[
    rec('IN-4102','New fibre connection','Harsh Solanki · Odhav','Scheduled',Icons.home_repair_service_rounded,P.cyan,{'Job':'IN-4102','Customer':'Harsh Solanki','Area':'Odhav','Assigned to':'Rohit Parmar','Date':'17 Dec 2026 · 10:00 AM','Type':'New installation','Equipment':'ONT + Router'}),
    rec('IN-4098','Router replacement','Ravi Patel · Naroda','In progress',Icons.router_rounded,P.violet,{'Job':'IN-4098','Customer':'Ravi Patel','Area':'Naroda','Assigned to':'Kunal Patel','Date':'16 Dec 2026 · 01:30 PM','Type':'Repair'}),
  ];
  static final inventory=<DemoRecord>[
    rec('EQ-001','Dual-band Wi-Fi router','Network equipment · 18 in stock','In stock',Icons.router_rounded,P.teal,{'SKU':'EQ-001','Item':'Dual-band Wi-Fi router','Category':'Customer equipment','Available':'18','Assigned':'4','Reorder at':'6','Unit cost':'₹ 750'}),
    rec('EQ-002','Fibre ONT device','Network equipment · 7 in stock','Low stock',Icons.devices_rounded,P.coral,{'SKU':'EQ-002','Item':'Fibre ONT device','Available':'7','Assigned':'3','Reorder at':'10','Unit cost':'₹ 1,250'},amount:1250),
  ];
  static final visits=<DemoRecord>[
    rec('VS-661','Signal inspection','Kunal Patel · Mehul Parmar','Scheduled',Icons.route_rounded,P.violet,{'Visit':'VS-661','Staff':'Kunal Patel','Customer':'Mehul Parmar · KB-2029','Area':'Naroda','Scheduled':'16 Dec 2026 · 11:30 AM','Reason':'Speed complaint'}),
    rec('VS-660','Installation handover','Rohit Parmar · Harsh Solanki','Completed',Icons.check_circle_rounded,P.teal,{'Visit':'VS-660','Staff':'Rohit Parmar','Customer':'Harsh Solanki','Area':'Odhav','Completed':'16 Dec 2026 · 09:45 AM'}),
  ];
  static final attendance=<DemoRecord>[
    rec('AT-1601','Kunal Patel','Check-in 08:04 AM · Naroda','Present',Icons.access_time_rounded,P.teal,{'Staff':'Kunal Patel · ST-001','Date':'16 Dec 2026','Check-in':'08:04 AM','Check-out':'—','Shift':'08:00 AM – 07:00 PM','Location':'Last update 10:42 AM'}),
    rec('AT-1602','Dhruv Shah','Check-in 08:16 AM · Office','Present',Icons.access_time_rounded,P.teal,{'Staff':'Dhruv Shah · ST-002','Date':'16 Dec 2026','Check-in':'08:16 AM','Check-out':'—','Shift':'08:00 AM – 07:00 PM'}),
    rec('AT-1604','Amit Desai','No check-in record yet','Pending',Icons.schedule_rounded,P.amber,{'Staff':'Amit Desai · ST-004','Date':'16 Dec 2026','Check-in':'—','Shift':'08:00 AM – 07:00 PM','Note':'Pending record only. No automatic Absent mark.'}),
  ];
  static final calendar=<DemoRecord>[
    rec('16 DEC','Today · Wednesday','2 tasks · 1 installation · 4 attendance records','Today',Icons.calendar_today_rounded,P.violet,{'Date':'16 Dec 2026','Tasks due':'2','Installations':'1','Attendance':'4'}),
    rec('17 DEC','Tomorrow · Thursday','1 new connection · 2 follow-ups','Upcoming',Icons.event_rounded,P.cyan,{'Date':'17 Dec 2026','Tasks due':'2','Installations':'1'}),
  ];
  static final announcements=<DemoRecord>[
    rec('AN-028','Holiday working schedule','Admin announcement · 15 Dec','Pinned',Icons.campaign_rounded,P.violet,{'Announcement':'AN-028','By':'Brajraj','Published':'15 Dec 2026','Message':'Check the updated team schedule before planning field visits.'}),
    rec('AN-027','December service review','Admin announcement · 12 Dec','Read',Icons.campaign_rounded,P.cyan,{'Announcement':'AN-027','By':'Brajraj','Published':'12 Dec 2026','Message':'Review open issues and customer follow-ups.'}),
  ];
  static final messages=<DemoRecord>[
    rec('DM-021','Brajraj Rajput','Please update today’s pending visits.','Unread',Icons.person_rounded,P.violet,{'Conversation':'DM-021','With':'Brajraj Rajput','Last message':'Please update today’s pending visits.','Updated':'10:42 AM','Messages':'8'}),
    rec('DM-018','Support team','Customer KB-2029 needs a callback.','Unread',Icons.forum_rounded,P.cyan,{'Conversation':'DM-018','Group':'Support team','Last message':'Customer KB-2029 needs a callback.','Updated':'09:30 AM','Messages':'24'}),
  ];
  static final notifications=<DemoRecord>[
    rec('NT-551','Payment follow-up needed','Amit Prajapati · KB-2037','Unread',Icons.notifications_active_rounded,P.coral,{'Notification':'NT-551','Type':'Payment reminder','Customer':'Amit Prajapati','Created':'16 Dec 2026 · 09:00 AM'}),
    rec('NT-548','New installation assigned','Rohit Parmar · IN-4102','Unread',Icons.notifications_active_rounded,P.violet,{'Notification':'NT-548','Type':'Task assignment','Staff':'Rohit Parmar','Created':'16 Dec 2026 · 08:48 AM'}),
  ];
  static final audit=<DemoRecord>[
    rec('AU-0921','Payment receipt recorded','Dhruv Shah · PY-88041','Logged',Icons.history_rounded,P.teal,{'Event':'AU-0921','Action':'Payment recorded','Actor':'Dhruv Shah','Record':'PY-88041','Time':'16 Dec 2026 · 12:04 PM'}),
    rec('AU-0918','Task assigned','Brajraj · TS-3201','Logged',Icons.history_rounded,P.violet,{'Event':'AU-0918','Action':'Task assigned','Actor':'Brajraj','Record':'TS-3201','Time':'16 Dec 2026 · 09:20 AM'}),
  ];
  static final admins=<DemoRecord>[
    rec('AD-001','Brajraj Rajput','Super Admin · Primary owner','Active',Icons.admin_panel_settings_rounded,P.violet,{'Admin ID':'AD-001','Name':'Brajraj Rajput','Permission':'Super Admin','Can manage admins':'Yes','Status':'Active'}),
  ];
  static final all=<String,List<DemoRecord>>{
    'customers':customers,'staff':staff,'plans':plans,'complaints':complaints,'tasks':tasks,'payments':payments,
    'subscriptions':subscriptions,'invoices':invoices,'expenses':expenses,'installations':installations,'inventory':inventory,
    'visits':visits,'attendance':attendance,'calendar':calendar,'announcements':announcements,'messages':messages,
    'notifications':notifications,'audit':audit,'admins':admins,'map':staff,
  };
}

class NexusShell extends StatefulWidget{
  const NexusShell({super.key,required this.name,required this.role,required this.onTheme});
  final String name,role;final VoidCallback onTheme;
  @override State<NexusShell> createState()=>_NexusShellState();
}
class _NexusShellState extends State<NexusShell>{
  String page='overview';
  bool get admin=>widget.role=='admin';
  List<Dest> get visible=>destinations.where((item)=>!item.adminOnly||admin).toList();
  void select(String id)=>setState(()=>page=id);
  void openMenu()=>showModalBottomSheet<void>(
    context:context,isScrollControlled:true,useSafeArea:true,backgroundColor:Colors.transparent,
    builder:(sheet)=>_MenuSheet(selected:page,items:visible,name:widget.name,role:widget.role,onSelected:(id){Navigator.pop(sheet);select(id);},onSignOut:(){Navigator.pop(sheet);Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder:(routeContext)=>NexusSignIn(onEnter:(name,role){Navigator.of(routeContext).pushReplacement(PageRouteBuilder<void>(transitionDuration:const Duration(milliseconds:430),pageBuilder:(_,animation,__)=>FadeTransition(opacity:animation,child:NexusShell(name:name,role:role,onTheme:widget.onTheme))));})),(route)=>false);}),
  );
  void openSearch()=>showModalBottomSheet<void>(
    context:context,isScrollControlled:true,useSafeArea:true,backgroundColor:Colors.transparent,
    builder:(sheet)=>_SearchSheet(role:widget.role,onSelect:(id){Navigator.pop(sheet);select(id);}),
  );
  @override Widget build(BuildContext context){
    const bottom=['overview','customers','tasks','payments'];final nav=bottom.indexOf(page);
    return Scaffold(
      body:SafeArea(bottom:false,child:Column(children:[
        _TopBar(name:widget.name,role:widget.role,onMenu:openMenu,onSearch:openSearch,onNotifications:()=>select('notifications'),onProfile:()=>select('settings'),onTheme:widget.onTheme),
        Expanded(child:AnimatedSwitcher(
          duration:const Duration(milliseconds:310),switchInCurve:Curves.easeOutCubic,
          transitionBuilder:(child,animation)=>FadeTransition(opacity:animation,child:SlideTransition(position:Tween<Offset>(begin:const Offset(.025,.01),end:Offset.zero).animate(CurvedAnimation(parent:animation,curve:Curves.easeOutCubic)),child:child)),
          child:page=='overview'?NexusDashboard(key:const ValueKey('overview'),name:widget.name,role:widget.role,onNavigate:select):NexusModulePage(key:ValueKey(page),page:page,role:widget.role,onMenu:openMenu),
        )),
      ])),
      bottomNavigationBar:NavigationBar(
        selectedIndex:nav<0?0:nav,onDestinationSelected:(i)=>select(bottom[i]),
        destinations:const[
          NavigationDestination(icon:Icon(Icons.space_dashboard_outlined),selectedIcon:Icon(Icons.space_dashboard_rounded),label:'Home'),
          NavigationDestination(icon:Icon(Icons.people_alt_outlined),selectedIcon:Icon(Icons.people_alt_rounded),label:'Customers'),
          NavigationDestination(icon:Icon(Icons.task_alt_outlined),selectedIcon:Icon(Icons.task_alt_rounded),label:'Work'),
          NavigationDestination(icon:Icon(Icons.currency_rupee_rounded),selectedIcon:Icon(Icons.currency_rupee_rounded),label:'Finance'),
        ],
      ),
      floatingActionButton:page=='overview'?FloatingActionButton.extended(
        heroTag:'nexus-ai-fab',onPressed:()=>select('assistant'),backgroundColor:P.violet,foregroundColor:Colors.white,
        icon:const Icon(Icons.auto_awesome_rounded,size:17),label:const Text('Nexus AI',style:TextStyle(fontWeight:FontWeight.w900,fontSize:10)),
      ):null,
    );
  }
}
class _TopBar extends StatelessWidget{
  const _TopBar({required this.name,required this.role,required this.onMenu,required this.onSearch,required this.onNotifications,required this.onProfile,required this.onTheme});
  final String name,role;final VoidCallback onMenu,onSearch,onNotifications,onProfile,onTheme;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.fromLTRB(14,8,14,8),child:Row(children:[
    IconButton(key:const ValueKey('open-nexus-menu'),tooltip:'Open app menu',onPressed:onMenu,style:IconButton.styleFrom(backgroundColor:Theme.of(context).colorScheme.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(13))),icon:const Icon(Icons.menu_rounded,size:23)),
    const SizedBox(width:7),const NexusLogo(size:38),const SizedBox(width:9),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('K&B NEXUS',style:TextStyle(color:ink(context),fontSize:12,fontWeight:FontWeight.w900,letterSpacing:.65)),
      Text(role=='admin'?'ADMIN WORKSPACE':'STAFF WORKSPACE',style:const TextStyle(color:P.muted,fontSize:7,letterSpacing:.75,fontWeight:FontWeight.w900)),
    ])),
    _TopButton(icon:Icons.search_rounded,tip:'Search all records',tap:onSearch),
    const SizedBox(width:4),_TopButton(icon:Theme.of(context).brightness==Brightness.dark?Icons.light_mode_rounded:Icons.dark_mode_rounded,tip:'Switch appearance',tap:onTheme),
    const SizedBox(width:4),_TopButton(icon:Icons.notifications_none_rounded,tip:'Notifications',tap:onNotifications),
    const SizedBox(width:6),InkWell(key:const ValueKey('profile-settings'),onTap:onProfile,borderRadius:BorderRadius.circular(30),child:Container(width:36,height:36,decoration:const BoxDecoration(color:P.lilac,shape:BoxShape.circle),alignment:Alignment.center,child:Text(initials(name),style:const TextStyle(color:P.deep,fontSize:10,fontWeight:FontWeight.w900)))),
  ]));
}
class _TopButton extends StatelessWidget{const _TopButton({required this.icon,required this.tip,required this.tap});final IconData icon;final String tip;final VoidCallback tap;@override Widget build(BuildContext context)=>IconButton(tooltip:tip,onPressed:tap,style:IconButton.styleFrom(fixedSize:const Size(37,37),padding:EdgeInsets.zero,backgroundColor:Theme.of(context).colorScheme.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(13))),icon:Icon(icon,size:19));}

class _MenuSheet extends StatefulWidget{
  const _MenuSheet({required this.selected,required this.items,required this.name,required this.role,required this.onSelected,required this.onSignOut});
  final String selected,name,role;final List<Dest> items;final ValueChanged<String> onSelected;final VoidCallback onSignOut;
  @override State<_MenuSheet> createState()=>_MenuSheetState();
}
class _MenuSheetState extends State<_MenuSheet>{
  String query='';
  @override Widget build(BuildContext context){
    final filtered=widget.items.where((item)=>(item.label+' '+item.group+' '+item.description).toLowerCase().contains(query.toLowerCase())).toList();
    final groups=filtered.map((item)=>item.group).toSet().toList();
    return Container(
      height:MediaQuery.sizeOf(context).height*.88,
      decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface,borderRadius:const BorderRadius.vertical(top:Radius.circular(27))),
      child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(19,17,17,12),child:Row(children:[
          const NexusLogo(size:41),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Your K&B workspace',style:TextStyle(color:ink(context),fontSize:16,fontWeight:FontWeight.w900)),
            Text(widget.name+'  ·  '+widget.role.toUpperCase(),style:const TextStyle(color:P.muted,fontSize:8,fontWeight:FontWeight.w800,letterSpacing:.5)),
          ])),IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close_rounded)),
        ])),
        Padding(padding:const EdgeInsets.fromLTRB(17,0,17,10),child:TextField(onChanged:(value)=>setState(()=>query=value),decoration:const InputDecoration(prefixIcon:Icon(Icons.search_rounded,color:P.violet),hintText:'Find a feature or workspace',isDense:true))),
        Expanded(child:ListView(padding:const EdgeInsets.fromLTRB(17,0,17,16),children:[
          for(final group in groups)...[
            Padding(padding:const EdgeInsets.fromLTRB(5,15,5,7),child:Text(group,style:const TextStyle(color:P.muted,fontSize:8,letterSpacing:1.3,fontWeight:FontWeight.w900))),
            ...filtered.where((item)=>item.group==group).map((item){
              final chosen=item.id==widget.selected;
              return Padding(padding:const EdgeInsets.only(bottom:4),child:Material(color:chosen?P.lilac:Colors.transparent,borderRadius:BorderRadius.circular(14),child:InkWell(
                onTap:()=>widget.onSelected(item.id),borderRadius:BorderRadius.circular(14),
                child:Padding(padding:const EdgeInsets.symmetric(horizontal:11,vertical:10),child:Row(children:[
                  Container(width:34,height:34,decoration:BoxDecoration(color:chosen?Colors.white:P.lilac.withValues(alpha:.7),borderRadius:BorderRadius.circular(11)),child:Icon(item.icon,color:P.violet,size:17)),
                  const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                    Text(item.label,style:TextStyle(color:chosen?P.deep:ink(context),fontSize:10,fontWeight:FontWeight.w900)),
                    const SizedBox(height:2),Text(item.description,style:const TextStyle(color:P.muted,fontSize:7.8),maxLines:1,overflow:TextOverflow.ellipsis),
                  ])),if(chosen)const Icon(Icons.check_circle_rounded,color:P.violet,size:16)else const Icon(Icons.chevron_right_rounded,color:P.muted,size:17),
                ]))),
              ));
            }),
          ],
          if(filtered.isEmpty)const Padding(padding:EdgeInsets.all(25),child:Text('No feature matches that search.',textAlign:TextAlign.center,style:TextStyle(color:P.muted))),
          const Divider(height:22),
          ListTile(leading:const Icon(Icons.settings_rounded,color:P.violet),title:const Text('Settings',style:TextStyle(fontSize:10,fontWeight:FontWeight.w800)),onTap:()=>widget.onSelected('settings')),
          ListTile(leading:const Icon(Icons.logout_rounded,color:P.coral),title:const Text('Sign out',style:TextStyle(fontSize:10,fontWeight:FontWeight.w800)),onTap:widget.onSignOut),
        ])),
      ]),
    );
  }
}
class _SearchSheet extends StatefulWidget{const _SearchSheet({required this.role,required this.onSelect});final String role;final ValueChanged<String> onSelect;@override State<_SearchSheet> createState()=>_SearchSheetState();}
class _SearchSheetState extends State<_SearchSheet>{
  String query='';
  @override Widget build(BuildContext context){
    final results=<({String page,DemoRecord item})>[];
    if(query.trim().length>=2){
      for(final entry in Demo.all.entries){
        if(widget.role!='admin'&&{'staff','plans','inventory','map','invoices','expenses','audit','admins'}.contains(entry.key))continue;
        for(final item in entry.value){
          final hay=item.id+' '+item.title+' '+item.subtitle+' '+item.fields.values.join(' ');
          if(hay.toLowerCase().contains(query.toLowerCase()))results.add((page:entry.key,item:item));
        }
      }
    }
    return Container(height:MediaQuery.sizeOf(context).height*.82,decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface,borderRadius:const BorderRadius.vertical(top:Radius.circular(26))),child:Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(19,16,17,12),child:Row(children:[const Icon(Icons.travel_explore_rounded,color:P.violet,size:22),const SizedBox(width:9),Expanded(child:Text('Search across Nexus',style:TextStyle(color:ink(context),fontSize:15,fontWeight:FontWeight.w900))),IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close_rounded))])),
      Padding(padding:const EdgeInsets.fromLTRB(17,0,17,11),child:TextField(autofocus:true,onChanged:(value)=>setState(()=>query=value),decoration:const InputDecoration(prefixIcon:Icon(Icons.search_rounded,color:P.violet),hintText:'Customer, staff, plan, receipt, ticket…'))),
      Expanded(child:query.length<2?const Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.manage_search_rounded,size:37,color:P.violet),SizedBox(height:10),Text('One search. Every record.',style:TextStyle(fontSize:12,fontWeight:FontWeight.w900)),SizedBox(height:4),Text('Enter at least two letters or digits.',style:TextStyle(color:P.muted,fontSize:9))])):results.isEmpty?const Center(child:Text('No matching records',style:TextStyle(color:P.muted,fontSize:11))):ListView.builder(padding:const EdgeInsets.fromLTRB(16,0,16,15),itemCount:results.length,itemBuilder:(context,index){
        final entry=results[index];final item=entry.item;
        return ListTile(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(13)),leading:CircleAvatar(backgroundColor:item.color.withValues(alpha:.13),child:Icon(item.icon,color:item.color,size:17)),title:Text(item.title,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w900)),subtitle:Text(item.id+'  ·  '+item.subtitle,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:8,color:P.muted)),trailing:const Icon(Icons.arrow_outward_rounded,size:14),onTap:()=>widget.onSelect(entry.page));
      })),
    ]));
  }
}

class NexusDashboard extends StatefulWidget{const NexusDashboard({super.key,required this.name,required this.role,required this.onNavigate});final String name,role;final ValueChanged<String> onNavigate;@override State<NexusDashboard> createState()=>_NexusDashboardState();}
class _NexusDashboardState extends State<NexusDashboard> with SingleTickerProviderStateMixin{
  late final AnimationController motion;@override void initState(){super.initState();motion=AnimationController(vsync:this,duration:const Duration(seconds:10))..repeat();}@override void dispose(){motion.dispose();super.dispose();}
  bool get admin=>widget.role=='admin';
  @override Widget build(BuildContext context){
    final hour=DateTime.now().hour;final greeting=hour<12?'Good morning':hour<17?'Good afternoon':'Good evening';final amount=Demo.payments.where((r)=>r.status=='Received').fold<int>(0,(sum,item)=>sum+(item.amount??0));
    return ListView(padding:const EdgeInsets.fromLTRB(19,10,19,102),children:[
      Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(dateLabel(DateTime.now()),style:const TextStyle(color:P.muted,fontSize:8,letterSpacing:1.1,fontWeight:FontWeight.w900)),
        const SizedBox(height:6),Text(greeting+', '+widget.name.split(' ').first,style:TextStyle(color:ink(context),fontSize:24,letterSpacing:-.8,fontWeight:FontWeight.w900)),
        const SizedBox(height:4),Text(admin?'Your complete business, brought into focus.':'Your work and priorities, in one place.',style:const TextStyle(color:P.muted,fontSize:10)),
      ])),Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:6),decoration:BoxDecoration(color:P.lilac,borderRadius:BorderRadius.circular(30)),child:const Row(children:[Icon(Icons.science_outlined,color:P.violet,size:10),SizedBox(width:4),Text('DESIGN LAB',style:TextStyle(color:P.deep,fontSize:7,fontWeight:FontWeight.w900))]))]),
      const SizedBox(height:16),_CommandCard(controller:motion,role:widget.role,amount:amount,onTap:()=>widget.onNavigate('payments')),
      const SizedBox(height:21),const _Section(kicker:'MAKE SENSE OF THE DATA',title:'Business at a glance',tail:'SAMPLE'),const SizedBox(height:9),_BusinessMetrics(admin:admin),
      const SizedBox(height:21),Row(children:[const Expanded(child:_Section(kicker:'FIRST THINGS FIRST',title:'Action inbox',tail:'DEMO')),TextButton(onPressed:()=>widget.onNavigate('complaints'),child:const Text('Open queue',style:TextStyle(fontSize:9,fontWeight:FontWeight.w900)))]),
      _Inbox(onNavigate:widget.onNavigate),
      const SizedBox(height:21),const _Section(kicker:'LESS HUNTING, MORE DOING',title:'Workspaces',tail:'QUICK ACCESS'),const SizedBox(height:9),_Shortcuts(admin:admin,onNavigate:widget.onNavigate),
      const SizedBox(height:21),const _Section(kicker:'RECENT CHANGES',title:'Activity stream',tail:'SAMPLE'),const SizedBox(height:6),...Demo.audit.map((item)=>_ActivityRow(item:item)),
      const SizedBox(height:12),const _PreviewNote(),
    ]);
  }
}
class _CommandCard extends StatelessWidget{
  const _CommandCard({required this.controller,required this.role,required this.amount,required this.onTap});final AnimationController controller;final String role;final int amount;final VoidCallback onTap;
  @override Widget build(BuildContext context)=>Material(color:P.deep,borderRadius:BorderRadius.circular(25),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(25),child:Container(height:204,clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(25),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF29214F),Color(0xFF5646B9),Color(0xFF8169EB)])),child:Stack(children:[
    Positioned.fill(child:AnimatedBuilder(animation:controller,builder:(context,_)=>CustomPaint(painter:_OrbitalPainter(controller.value)))),
    Positioned(right:-34,top:-54,child:Container(width:170,height:170,decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:Colors.white.withValues(alpha:.11))))),
    Padding(padding:const EdgeInsets.fromLTRB(18,16,18,15),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:Colors.white.withValues(alpha:.13),borderRadius:BorderRadius.circular(25)),child:Row(children:[const Icon(Icons.bolt_rounded,color:P.lime,size:12),const SizedBox(width:4),Text(role=='admin'?'BUSINESS CONTROL':'MY WORKSPACE',style:const TextStyle(color:Colors.white,fontSize:7.5,fontWeight:FontWeight.w900,letterSpacing:.85))])),const Spacer(),const Text('K&B  ·  NEXUS',style:TextStyle(color:Colors.white60,fontSize:7.5,fontWeight:FontWeight.w900,letterSpacing:.7))]),
      const Spacer(),Text(role=='admin'?'₹ '+digitGroups(amount):'04 ACTIVE TASKS',style:const TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.w900,letterSpacing:-1.1)),
      const SizedBox(height:4),Text(role=='admin'?'Received in this sample payment ledger':'Across your assigned work queue',style:const TextStyle(color:Colors.white70,fontSize:9)),
      const SizedBox(height:14),Row(children:[_CardStat(value:role=='admin'?'1,284':'04',label:role=='admin'?'CONNECTIONS':'TASKS'),const SizedBox(width:18),Container(width:1,height:27,color:Colors.white24),const SizedBox(width:18),_CardStat(value:role=='admin'?'08':'02',label:role=='admin'?'OPEN ISSUES':'FIELD VISITS'),const Spacer(),const Icon(Icons.arrow_outward_rounded,color:P.lime,size:19)]),
    ])),
  ]))));
}
class _CardStat extends StatelessWidget{const _CardStat({required this.value,required this.label});final String value,label;@override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w900)),Text(label,style:const TextStyle(color:Colors.white60,fontSize:6.5,fontWeight:FontWeight.w900,letterSpacing:.7))]);}
class _OrbitalPainter extends CustomPainter{_OrbitalPainter(this.value);final double value;@override void paint(Canvas canvas,Size size){final c=Offset(size.width*.87,size.height*.3);final ring=Paint()..color=Colors.white.withValues(alpha:.14)..style=PaintingStyle.stroke;for(final r in [33.0,52.0,71.0])canvas.drawCircle(c,r,ring);final a=value*math.pi*2;canvas.drawCircle(Offset(c.dx+math.cos(a)*71,c.dy+math.sin(a)*71),4,Paint()..color=P.lime);final path=Path()..moveTo(size.width*.4,size.height*.88)..cubicTo(size.width*.63,size.height*.65,size.width*.77,size.height*1.02,size.width*1.03,size.height*.73);canvas.drawPath(path,Paint()..color=Colors.white.withValues(alpha:.12)..style=PaintingStyle.stroke..strokeWidth=1.2);}@override bool shouldRepaint(covariant _OrbitalPainter old)=>old.value!=value;}
class _Section extends StatelessWidget{const _Section({required this.kicker,required this.title,required this.tail});final String kicker,title,tail;@override Widget build(BuildContext context)=>Row(crossAxisAlignment:CrossAxisAlignment.end,children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(kicker,style:const TextStyle(color:P.muted,fontSize:7,letterSpacing:1.2,fontWeight:FontWeight.w900)),const SizedBox(height:4),Text(title,style:TextStyle(color:ink(context),fontSize:15,fontWeight:FontWeight.w900,letterSpacing:-.3))])),Text(tail,style:const TextStyle(color:P.muted,fontSize:7,fontWeight:FontWeight.w900,letterSpacing:.8))]);}
class _BusinessMetrics extends StatelessWidget{const _BusinessMetrics({required this.admin});final bool admin;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(vertical:13,horizontal:10),decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface,borderRadius:BorderRadius.circular(18),border:Border.all(color:Theme.of(context).dividerColor)),child:Row(children:[_MetricNumber(value:'1,206',label:'ACTIVE',color:P.teal),_MetricDivider(),_MetricNumber(value:'08',label:'ISSUES',color:P.coral),_MetricDivider(),_MetricNumber(value:admin?'12/14':'04',label:admin?'PRESENT':'TASKS',color:P.violet),_MetricDivider(),_MetricNumber(value:'03',label:'DUE SOON',color:P.amber)]));}
class _MetricNumber extends StatelessWidget{const _MetricNumber({required this.value,required this.label,required this.color});final String value,label;final Color color;@override Widget build(BuildContext context)=>Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(width:5,height:5,decoration:BoxDecoration(color:color,shape:BoxShape.circle)),const SizedBox(height:8),FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(value,style:TextStyle(color:ink(context),fontSize:14,fontWeight:FontWeight.w900,letterSpacing:-.5))),const SizedBox(height:3),FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(label,style:const TextStyle(color:P.muted,fontSize:6,fontWeight:FontWeight.w900,letterSpacing:.4)))]));}
class _MetricDivider extends StatelessWidget{const _MetricDivider();@override Widget build(BuildContext context)=>Container(width:1,height:37,margin:const EdgeInsets.symmetric(horizontal:5),color:Theme.of(context).dividerColor);}
class _Inbox extends StatelessWidget{const _Inbox({required this.onNavigate});final ValueChanged<String> onNavigate;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:4),decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface,borderRadius:BorderRadius.circular(18),border:Border.all(color:Theme.of(context).dividerColor)),child:Column(children:[
  _InboxRow(icon:Icons.currency_rupee_rounded,color:P.coral,title:'Payment needs follow-up',sub:'Amit Prajapati · KB-2037',trailing:'₹ 549',onTap:()=>onNavigate('payments')),
  Divider(height:1,color:Theme.of(context).dividerColor),
  _InboxRow(icon:Icons.support_agent_rounded,color:P.amber,title:'High-priority service ticket',sub:'Mehul Parmar · TK-7712',trailing:'HIGH',onTap:()=>onNavigate('complaints')),
  Divider(height:1,color:Theme.of(context).dividerColor),
  _InboxRow(icon:Icons.home_repair_service_rounded,color:P.violet,title:'Installation scheduled',sub:'Harsh Solanki · tomorrow',trailing:'17 DEC',onTap:()=>onNavigate('installations')),
]));}
class _InboxRow extends StatelessWidget{const _InboxRow({required this.icon,required this.color,required this.title,required this.sub,required this.trailing,required this.onTap});final IconData icon;final Color color;final String title,sub,trailing;final VoidCallback onTap;@override Widget build(BuildContext context)=>InkWell(onTap:onTap,child:Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Row(children:[Container(width:33,height:33,decoration:BoxDecoration(color:color.withValues(alpha:.12),borderRadius:BorderRadius.circular(10)),child:Icon(icon,color:color,size:16)),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:TextStyle(color:ink(context),fontSize:9,fontWeight:FontWeight.w900)),const SizedBox(height:2),Text(sub,style:const TextStyle(color:P.muted,fontSize:7.5))])),Text(trailing,style:TextStyle(color:color,fontSize:7.5,fontWeight:FontWeight.w900))])));}
class _Shortcuts extends StatelessWidget{const _Shortcuts({required this.admin,required this.onNavigate});final bool admin;final ValueChanged<String> onNavigate;@override Widget build(BuildContext context){final data=[('customers','Customer directory','People and account history',Icons.people_alt_rounded,P.cyan),if(admin)('staff','Team management','People and responsibilities',Icons.groups_rounded,P.violet),('plans','Plans & pricing','Providers and service packages',Icons.wifi_rounded,P.teal),('payments','Payment ledger','Receipts and customer dues',Icons.receipt_long_rounded,P.coral),('complaints','Service desk','Issues and resolution queue',Icons.support_agent_rounded,P.amber),('calendar','Work calendar','Tasks, visits and shifts',Icons.event_note_rounded,P.violet)];return Wrap(spacing:8,runSpacing:8,children:data.map((item)=>SizedBox(width:(MediaQuery.sizeOf(context).width-47)/2,child:Material(color:Theme.of(context).colorScheme.surface,borderRadius:BorderRadius.circular(15),child:InkWell(onTap:()=>onNavigate(item.$1),borderRadius:BorderRadius.circular(15),child:Padding(padding:const EdgeInsets.all(10),child:Row(children:[Container(width:32,height:32,decoration:BoxDecoration(color:item.$5.withValues(alpha:.12),borderRadius:BorderRadius.circular(10)),child:Icon(item.$4,color:item.$5,size:16)),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(item.$2,style:TextStyle(color:ink(context),fontSize:8.5,fontWeight:FontWeight.w900),maxLines:1,overflow:TextOverflow.ellipsis),Text(item.$3,style:const TextStyle(color:P.muted,fontSize:7),maxLines:1,overflow:TextOverflow.ellipsis)]))])))))).toList());}}
class _ActivityRow extends StatelessWidget{const _ActivityRow({required this.item});final DemoRecord item;@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Row(children:[Container(width:30,height:30,decoration:BoxDecoration(color:item.color.withValues(alpha:.12),borderRadius:BorderRadius.circular(9)),child:Icon(item.icon,color:item.color,size:14)),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(item.title,style:TextStyle(color:ink(context),fontSize:9,fontWeight:FontWeight.w900)),Text(item.subtitle,style:const TextStyle(color:P.muted,fontSize:7.5))])),Text(item.id,style:const TextStyle(color:P.muted,fontSize:7))]));}

class NexusModulePage extends StatefulWidget{const NexusModulePage({super.key,required this.page,required this.role,required this.onMenu});final String page,role;final VoidCallback onMenu;@override State<NexusModulePage> createState()=>_NexusModulePageState();}
class _NexusModulePageState extends State<NexusModulePage>{
  final search=TextEditingController();String filter='All';
  @override void dispose(){search.dispose();super.dispose();}
  bool get admin=>widget.role=='admin';
  Dest get dest=>destinations.firstWhere((item)=>item.id==widget.page,orElse:()=>destinations.first);
  List<DemoRecord> get records=>Demo.all[widget.page]??[];
  @override Widget build(BuildContext context){
    if(widget.page=='assistant')return const _AssistantPage();
    if(widget.page=='settings')return const _SettingsPage();
    if(widget.page=='data')return const _DataCentrePage();
    if(widget.page=='map')return _MapPage(records:Demo.staff);
    final q=search.text.trim().toLowerCase();
    final visible=records.where((item){
      final hay=(item.id+' '+item.title+' '+item.subtitle+' '+item.status+' '+item.fields.values.join(' ')).toLowerCase();
      final state=item.status.toLowerCase();
      final matchFilter=filter=='All'||(filter=='Active'&&(state.contains('active')||state=='present'||state=='received'||state=='completed'||state=='resolved'||state=='paid'||state=='in stock'))||(filter=='Attention'&&(state.contains('pending')||state.contains('due')||state.contains('open')||state.contains('high')||state.contains('overdue')||state.contains('unread')||state.contains('low stock')));
      return hay.contains(q)&&matchFilter;
    }).toList();
    final total=records.fold<int>(0,(sum,item)=>sum+(item.amount??0));
    final ledger={'payments','expenses','invoices'}.contains(widget.page);
    return ListView(key:PageStorageKey(widget.page),padding:const EdgeInsets.fromLTRB(18,10,18,31),children:[
      Row(children:[
        Container(width:40,height:40,decoration:BoxDecoration(color:accent(widget.page).withValues(alpha:.13),borderRadius:BorderRadius.circular(13)),child:Icon(dest.icon,color:accent(widget.page),size:20)),
        const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(dest.group,style:const TextStyle(color:P.muted,fontSize:7,letterSpacing:1.1,fontWeight:FontWeight.w900)),Text(dest.label,style:TextStyle(color:ink(context),fontSize:19,fontWeight:FontWeight.w900,letterSpacing:-.45))])),
        IconButton(onPressed:widget.onMenu,tooltip:'Open all features',icon:const Icon(Icons.apps_rounded,color:P.violet)),
      ]),
      const SizedBox(height:4),Text(dest.description,style:const TextStyle(color:P.muted,fontSize:9)),
      const SizedBox(height:14),Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:P.deep,borderRadius:BorderRadius.circular(17)),child:Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(widget.page=='customers'?'CUSTOMER BASE':widget.page=='payments'?'PAYMENT LEDGER':widget.page=='staff'?'TEAM OVERVIEW':widget.page=='plans'?'PLAN CATALOG':'WORKSPACE SNAPSHOT',style:const TextStyle(color:Colors.white60,fontSize:7,letterSpacing:1,fontWeight:FontWeight.w900)),
          const SizedBox(height:6),Text(ledger&&total>0?'₹ '+digitGroups(total):records.length.toString(),style:const TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w900,letterSpacing:-.7)),
          const SizedBox(height:2),Text(ledger?'AMOUNT IN SAMPLE RECORDS':'TOTAL RECORDS',style:const TextStyle(color:Colors.white60,fontSize:6.5)),
        ])),
        Container(width:1,height:43,color:Colors.white24,margin:const EdgeInsets.symmetric(horizontal:13)),
        Column(crossAxisAlignment:CrossAxisAlignment.end,children:[
          const Text('MATCHING',style:TextStyle(color:Colors.white60,fontSize:6.5,fontWeight:FontWeight.w900,letterSpacing:.8)),
          const SizedBox(height:4),Text(visible.length.toString()+' / '+records.length.toString(),style:const TextStyle(color:P.lime,fontSize:18,fontWeight:FontWeight.w900)),
          const Text('FILTERED VIEW',style:TextStyle(color:Colors.white60,fontSize:6)),
        ]),
      ])),
      const SizedBox(height:12),TextField(controller:search,onChanged:(_)=>setState((){}),decoration:InputDecoration(
        prefixIcon:const Icon(Icons.search_rounded,color:P.violet),hintText:searchHint(widget.page),
        suffixIcon:search.text.isEmpty?null:IconButton(onPressed:(){search.clear();setState((){});},icon:const Icon(Icons.close_rounded)),
      )),
      const SizedBox(height:9),SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[
        for(final label in ['All','Active','Attention'])
          Padding(padding:const EdgeInsets.only(right:7),child:ChoiceChip(label:Text(label,style:TextStyle(color:filter==label?Colors.white:ink(context),fontSize:8.5,fontWeight:FontWeight.w800)),selected:filter==label,onSelected:(_)=>setState(()=>filter=label),selectedColor:P.violet,backgroundColor:Theme.of(context).colorScheme.surface,side:BorderSide(color:filter==label?P.violet:Theme.of(context).dividerColor),showCheckmark:false)),
      ])),
      const SizedBox(height:12),Row(children:[
        Expanded(child:Text(visible.length.toString().padLeft(2,'0')+' RECORDS',style:const TextStyle(color:P.muted,fontSize:7.5,fontWeight:FontWeight.w900,letterSpacing:.8))),
        if(admin&&{'customers','staff','plans','complaints','tasks','payments','subscriptions','invoices','expenses','installations','inventory'}.contains(widget.page))
          TextButton.icon(onPressed:()=>previewAction(context,'Add new '+dest.label.toLowerCase()),icon:const Icon(Icons.add_rounded,size:14),label:const Text('Add new',style:TextStyle(fontSize:8.5,fontWeight:FontWeight.w900))),
      ]),
      if(visible.isEmpty)_EmptyList(query:q)else ...visible.map((item)=>_RecordTile(item:item,onTap:()=>showDetail(context,item))),
      const SizedBox(height:10),_DataNote(page:widget.page),
    ]);
  }
  void showDetail(BuildContext context,DemoRecord item)=>showModalBottomSheet<void>(
    context:context,isScrollControlled:true,useSafeArea:true,backgroundColor:Colors.transparent,
    builder:(sheet)=>_RecordDetail(item:item,page:widget.page,onAction:(value){Navigator.pop(sheet);previewAction(context,value);}),
  );
}
class _RecordTile extends StatelessWidget{
  const _RecordTile({required this.item,required this.onTap});final DemoRecord item;final VoidCallback onTap;
  @override Widget build(BuildContext context){final color=statusColor(item.status);return Container(
    margin:const EdgeInsets.only(bottom:7),decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface,borderRadius:BorderRadius.circular(15),border:Border.all(color:Theme.of(context).dividerColor)),
    child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(15),child:Padding(padding:const EdgeInsets.all(10),child:Row(children:[
      Container(width:37,height:37,decoration:BoxDecoration(color:item.color.withValues(alpha:.13),borderRadius:BorderRadius.circular(12)),child:Icon(item.icon,color:item.color,size:17)),
      const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(item.title,style:TextStyle(color:ink(context),fontSize:10,fontWeight:FontWeight.w900),maxLines:1,overflow:TextOverflow.ellipsis),
        const SizedBox(height:3),Text(item.id+'  ·  '+item.subtitle,style:const TextStyle(color:P.muted,fontSize:7.7),maxLines:1,overflow:TextOverflow.ellipsis),
        const SizedBox(height:5),Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:3),decoration:BoxDecoration(color:color.withValues(alpha:.12),borderRadius:BorderRadius.circular(20)),child:Text(item.status.toUpperCase(),style:TextStyle(color:color,fontSize:6.4,fontWeight:FontWeight.w900,letterSpacing:.3))),
      ])),
      if(item.amount!=null)Padding(padding:const EdgeInsets.only(left:5),child:Text('₹ '+digitGroups(item.amount!),style:TextStyle(color:ink(context),fontSize:9,fontWeight:FontWeight.w900))),
      const Icon(Icons.chevron_right_rounded,color:P.muted,size:17),
    ]))));
  }
}
class _RecordDetail extends StatelessWidget{
  const _RecordDetail({required this.item,required this.page,required this.onAction});final DemoRecord item;final String page;final ValueChanged<String> onAction;
  @override Widget build(BuildContext context){final fields=item.fields.entries.toList();return Container(
    height:MediaQuery.sizeOf(context).height*.82,
    decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface,borderRadius:const BorderRadius.vertical(top:Radius.circular(26))),
    child:Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(18,13,14,10),child:Row(children:[
        Container(width:40,height:40,decoration:BoxDecoration(color:item.color.withValues(alpha:.13),borderRadius:BorderRadius.circular(13)),child:Icon(item.icon,color:item.color,size:18)),
        const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(detailType(page),style:const TextStyle(color:P.muted,fontSize:7.2,fontWeight:FontWeight.w900,letterSpacing:.8)),Text(item.title,style:TextStyle(color:ink(context),fontSize:14,fontWeight:FontWeight.w900),maxLines:1,overflow:TextOverflow.ellipsis)])),
        IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close_rounded)),
      ])),
      Padding(padding:const EdgeInsets.symmetric(horizontal:18),child:Row(children:[Text(item.id,style:const TextStyle(color:P.violet,fontWeight:FontWeight.w900,fontSize:8.5)),const Spacer(),Text(item.status,style:TextStyle(color:statusColor(item.status),fontWeight:FontWeight.w900,fontSize:8))])),
      Divider(height:17,color:Theme.of(context).dividerColor),
      Expanded(child:ListView(padding:const EdgeInsets.fromLTRB(19,3,19,12),children:[
        Text('Record information',style:TextStyle(color:ink(context),fontSize:11,fontWeight:FontWeight.w900)),const SizedBox(height:9),
        Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:Theme.of(context).brightness==Brightness.dark?Colors.white.withValues(alpha:.04):P.canvas,borderRadius:BorderRadius.circular(15)),child:Column(children:[
          for(var i=0;i<fields.length;i++)...[
            if(i>0)Divider(height:14,color:Theme.of(context).dividerColor),
            Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
              SizedBox(width:105,child:Text(fields[i].key,style:const TextStyle(color:P.muted,fontSize:8))),
              Expanded(child:Text(fields[i].value,style:TextStyle(color:ink(context),fontSize:9,fontWeight:FontWeight.w800))),
            ]),
          ],
        ])),
        const SizedBox(height:16),const Text('CONNECTED RECORDS',style:TextStyle(color:P.muted,fontSize:7,fontWeight:FontWeight.w900,letterSpacing:1)),
        const SizedBox(height:8),Wrap(spacing:6,runSpacing:6,children:related(page).map((label)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:7),decoration:BoxDecoration(color:P.lilac,borderRadius:BorderRadius.circular(8)),child:Text(label,style:const TextStyle(color:P.deep,fontSize:7.2,fontWeight:FontWeight.w800)))).toList()),
        const SizedBox(height:14),const _PreviewNote(),
      ])),
      SafeArea(top:false,child:Padding(padding:const EdgeInsets.fromLTRB(16,8,16,11),child:Row(children:[
        Expanded(child:OutlinedButton.icon(onPressed:()=>onAction('Edit '+detailType(page).toLowerCase()),icon:const Icon(Icons.edit_outlined,size:15),label:const Text('Edit preview'))),
        const SizedBox(width:8),Expanded(child:FilledButton.icon(onPressed:()=>onAction('Open related '+detailType(page).toLowerCase()+' tools'),icon:const Icon(Icons.account_tree_outlined,size:15),label:const Text('Related tools'))),
      ]))),
    ]),
  );}
}
class _DataNote extends StatelessWidget{
  const _DataNote({required this.page});final String page;
  @override Widget build(BuildContext context){
    final text=page=='customers'
      ?'One customer ID is the centre of the profile. Plan, payments, complaints, staff assignment and visit history should connect to that same customer.'
      :page=='staff'
        ?'One staff profile connects account permissions, assigned tasks, attendance, field visits and collections recorded by that person.'
        :page=='plans'
          ?'Keep the plan catalogue separate from customer records. Each plan has one code, provider, speed, quota, service type, monthly price and active/archive status.'
          :page=='payments'
            ?'Each payment has its own receipt ID, customer, amount, date, method and recorder. Invoice and subscription records remain linked but separate.'
            :'Every item needs a unique ID, a clear status, an owner and a date. Search and status filters keep long lists manageable.';
    return Container(padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:P.lilac.withValues(alpha:.55),borderRadius:BorderRadius.circular(13)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.lightbulb_outline_rounded,color:P.violet,size:15),const SizedBox(width:8),Expanded(child:Text(text,style:const TextStyle(color:P.muted,fontSize:8,height:1.45)))]));
  }
}
class _EmptyList extends StatelessWidget{const _EmptyList({required this.query});final String query;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface,borderRadius:BorderRadius.circular(17)),child:Column(children:[const Icon(Icons.manage_search_rounded,color:P.violet,size:30),const SizedBox(height:8),Text(query.isEmpty?'No sample records yet':'No matching records',style:TextStyle(color:ink(context),fontSize:11,fontWeight:FontWeight.w900)),const SizedBox(height:4),const Text('Try another search or status filter.',style:TextStyle(color:P.muted,fontSize:8))]));}

class _DataCentrePage extends StatelessWidget {
  const _DataCentrePage();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 34),
    children: [
      const _PageHeading(
        title: 'Data centre',
        subtitle: 'A calmer structure for every K&B record',
        icon: Icons.account_tree_rounded,
        color: P.violet,
      ),
      const SizedBox(height: 14),
      Container(
        height: 172,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF211B48), Color(0xFF5140AE), Color(0xFF7965E7)],
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _DataLinksPainter())),
            const Positioned(
              left: 17,
              top: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ONE SOURCE OF TRUTH', style: TextStyle(color: P.lime, fontSize: 7.5, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
                  SizedBox(height: 9),
                  Text('One ID.\nConnected records.', style: TextStyle(color: Colors.white, fontSize: 22, height: 1.02, letterSpacing: -.6, fontWeight: FontWeight.w900)),
                  SizedBox(height: 8),
                  Text('Find it once. Follow every relationship.', style: TextStyle(color: Colors.white70, fontSize: 8.5)),
                ],
              ),
            ),
            Positioned(
              right: 18,
              bottom: 19,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .12),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white38),
                ),
                child: const Icon(Icons.hub_rounded, color: Colors.white, size: 34),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 17),
      const _SectionDataHeading(title: 'THE RECORD SYSTEM', sub: 'Each type has one home. Related details are linked, not copied.'),
      const SizedBox(height: 9),
      const _DataEntityCard(
        icon: Icons.person_rounded,
        color: P.cyan,
        title: 'Customer profile',
        code: 'CUSTOMER ID  ·  KB-2048',
        detail: 'The customer is the anchor for their active plan, subscription, payment history, complaints and visits.',
        links: ['Plan', 'Payments', 'Complaints', 'Visits'],
      ),
      const _DataEntityCard(
        icon: Icons.groups_rounded,
        color: P.violet,
        title: 'Staff profile',
        code: 'STAFF ID  ·  ST-001',
        detail: 'One staff profile connects role permissions, attendance, shifts, assigned tasks and collections recorded.',
        links: ['Permissions', 'Attendance', 'Tasks', 'Collections'],
      ),
      const _DataEntityCard(
        icon: Icons.wifi_rounded,
        color: P.teal,
        title: 'Plan catalogue',
        code: 'PLAN CODE  ·  PL-030',
        detail: 'Plans are reusable catalogue entries. Customers reference a plan code instead of storing copied plan details.',
        links: ['Provider', 'Speed', 'Quota', 'Price'],
      ),
      const _DataEntityCard(
        icon: Icons.account_balance_wallet_rounded,
        color: P.coral,
        title: 'Money records',
        code: 'RECEIPT / INVOICE ID',
        detail: 'Every receipt links to a customer, period, payment method and recorder. Corrections must leave an audit trail.',
        links: ['Receipt', 'Invoice', 'Period', 'Recorded by'],
      ),
      const SizedBox(height: 17),
      const _SectionDataHeading(title: 'BUILT-IN DATA GUARDRAILS', sub: 'Prevent messy records before they spread.'),
      const SizedBox(height: 9),
      const _DataRuleRow(
        icon: Icons.fingerprint_rounded,
        title: 'Unique IDs',
        detail: 'Prevent duplicate customer, staff, plan and receipt IDs.',
      ),
      const _DataRuleRow(
        icon: Icons.link_rounded,
        title: 'Required relationships',
        detail: 'A payment must point to a real customer. A task must have a valid owner or an explicit unassigned state.',
      ),
      const _DataRuleRow(
        icon: Icons.fact_check_rounded,
        title: 'Validation before saving',
        detail: 'Check mobile numbers, amounts, dates, plan status and required fields before a record is accepted.',
      ),
      const _DataRuleRow(
        icon: Icons.archive_outlined,
        title: 'Archive, don’t erase history',
        detail: 'Use archive or reversal workflows for important records. Keep financial and audit history traceable.',
      ),
      const _DataRuleRow(
        icon: Icons.inbox_rounded,
        title: 'One attention queue',
        detail: 'Bring overdue payments, open complaints, missing assignments and low stock into one review list.',
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: P.lilac.withValues(alpha: .65), borderRadius: BorderRadius.circular(14)),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, color: P.violet, size: 15),
            SizedBox(width: 8),
            Expanded(child: Text('DESIGN PREVIEW · These are proposed data rules and illustrative examples, not a live scan of your Firebase records. The production migration must map and validate existing records before changing anything.', style: TextStyle(color: P.muted, fontSize: 8, height: 1.5, fontWeight: FontWeight.w700))),
          ],
        ),
      ),
    ],
  );
}

class _SectionDataHeading extends StatelessWidget {
  const _SectionDataHeading({required this.title, required this.sub});
  final String title, sub;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: TextStyle(color: ink(context), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .25)),
      const SizedBox(height: 3),
      Text(sub, style: const TextStyle(color: P.muted, fontSize: 8.5, height: 1.4)),
    ],
  );
}

class _DataEntityCard extends StatelessWidget {
  const _DataEntityCard({required this.icon, required this.color, required this.title, required this.code, required this.detail, required this.links});
  final IconData icon;
  final Color color;
  final String title, code, detail;
  final List<String> links;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: Theme.of(context).dividerColor)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(color: ink(context), fontSize: 10, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(code, style: TextStyle(color: color, fontSize: 7, letterSpacing: .7, fontWeight: FontWeight.w900)),
          ])),
          const Icon(Icons.account_tree_outlined, color: P.muted, size: 17),
        ]),
        const SizedBox(height: 8),
        Text(detail, style: const TextStyle(color: P.muted, fontSize: 8.2, height: 1.45)),
        const SizedBox(height: 9),
        Wrap(spacing: 5, runSpacing: 5, children: links.map((link) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(8)),
          child: Text(link, style: TextStyle(color: color, fontSize: 7, fontWeight: FontWeight.w900)),
        )).toList()),
      ],
    ),
  );
}

class _DataRuleRow extends StatelessWidget {
  const _DataRuleRow({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title, detail;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 31, height: 31, decoration: BoxDecoration(color: P.lilac, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: P.violet, size: 15)),
      const SizedBox(width: 9),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: ink(context), fontSize: 9, fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(detail, style: const TextStyle(color: P.muted, fontSize: 8, height: 1.4)),
      ])),
    ]),
  );
}

class _DataLinksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = Colors.white.withValues(alpha: .17)..strokeWidth = 1.1;
    final points = [
      Offset(size.width * .68, size.height * .12),
      Offset(size.width * .83, size.height * .31),
      Offset(size.width * .65, size.height * .57),
      Offset(size.width * .91, size.height * .79),
      Offset(size.width * .58, size.height * .91),
    ];
    for (var i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], line);
      canvas.drawLine(points[i], Offset(points[i].dx - 30, points[i].dy + 10), line);
    }
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], i == 2 ? 5 : 3, Paint()..color = i == 2 ? P.lime : Colors.white70);
    }
  }
  @override
  bool shouldRepaint(covariant _DataLinksPainter oldDelegate) => false;
}

class _MapPage extends StatelessWidget{const _MapPage({required this.records});final List<DemoRecord> records;@override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(18,12,18,30),children:[
  const _PageHeading(title:'Staff location map',subtitle:'Shift-scoped team visibility',icon:Icons.map_rounded,color:P.violet),
  const SizedBox(height:13),Container(height:156,decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),gradient:const LinearGradient(colors:[Color(0xFF29214F),Color(0xFF6854D9)])),child:Stack(children:[Positioned.fill(child:CustomPaint(painter:_MapPainter())),const Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.location_on_rounded,color:P.lime,size:34),Text('AHMEDABAD',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,letterSpacing:1)),Text('Location screen concept',style:TextStyle(color:Colors.white70,fontSize:8))]))])),
  const SizedBox(height:14),const Text('TEAM LOCATION STATUS',style:TextStyle(color:P.muted,fontSize:8,fontWeight:FontWeight.w900,letterSpacing:1)),
  const SizedBox(height:7),...records.map((item)=>_RecordTile(item:item,onTap:()=>snack(context,'Location detail preview'))),
  const _PreviewNote(),const SizedBox(height:8),const Text('GPS is not active in this preview. Real tracking must be consent-based, shift-scoped and show a clear last-update time.',style:TextStyle(color:P.muted,fontSize:8,height:1.45)),
]);}
class _MapPainter extends CustomPainter{@override void paint(Canvas canvas,Size size){final p=Paint()..color=Colors.white.withValues(alpha:.13)..style=PaintingStyle.stroke;for(double x=0;x<size.width;x+=28){canvas.drawLine(Offset(x,0),Offset(x,size.height),p);}for(double y=0;y<size.height;y+=28){canvas.drawLine(Offset(0,y),Offset(size.width,y),p);}final path=Path()..moveTo(size.width*.1,size.height*.75)..cubicTo(size.width*.3,size.height*.7,size.width*.35,size.height*.22,size.width*.54,size.height*.42)..cubicTo(size.width*.7,size.height*.66,size.width*.78,size.height*.3,size.width*.9,size.height*.25);canvas.drawPath(path,Paint()..color=P.lime..strokeWidth=2.3..style=PaintingStyle.stroke);}@override bool shouldRepaint(covariant _MapPainter oldDelegate)=>false;}
class _AssistantPage extends StatefulWidget{const _AssistantPage();@override State<_AssistantPage> createState()=>_AssistantPageState();}
class _AssistantPageState extends State<_AssistantPage>{
  final input=TextEditingController();final messages=<({String text,bool assistant})>[(text:'Hello! I can help make K&B operations easier to understand. This is a visual assistant concept, not a connected AI service yet.',assistant:true)];
  @override void dispose(){input.dispose();super.dispose();}
  void send([String? prompt]){final value=(prompt??input.text).trim();if(value.isEmpty)return;setState((){messages.add((text:value,assistant:false));messages.add((text:'The AI endpoint is not connected in this preview. In the complete app, answers will only use records your account is allowed to access.',assistant:true));input.clear();});}
  @override Widget build(BuildContext context)=>Column(children:[
    const Padding(padding:EdgeInsets.fromLTRB(18,12,18,11),child:_PageHeading(title:'Nexus AI assistant',subtitle:'An operations companion',icon:Icons.auto_awesome_rounded,color:P.violet)),
    Expanded(child:ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF29214F),Color(0xFF6552D3)]),borderRadius:BorderRadius.circular(19)),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.auto_awesome_rounded,color:P.lime),SizedBox(height:9),Text('Untangle the busy day.',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),SizedBox(height:5),Text('Ask about customers, collections, plans or your team’s work.',style:TextStyle(color:Colors.white70,fontSize:9))])),
      const SizedBox(height:14),...messages.map((m)=>Align(alignment:m.assistant?Alignment.centerLeft:Alignment.centerRight,child:Container(constraints:BoxConstraints(maxWidth:MediaQuery.sizeOf(context).width*.8),margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:m.assistant?Theme.of(context).colorScheme.surface:P.violet,borderRadius:BorderRadius.circular(15)),child:Text(m.text,style:TextStyle(color:m.assistant?ink(context):Colors.white,fontSize:9,height:1.45))))),
      const SizedBox(height:9),const Text('QUICK PROMPTS',style:TextStyle(color:P.muted,fontSize:7,fontWeight:FontWeight.w900,letterSpacing:1)),
      const SizedBox(height:7),Wrap(spacing:5,runSpacing:5,children:['Show pending payments','Find high priority complaints','Explain customer profile','What needs attention today?'].map((x)=>ActionChip(label:Text(x,style:const TextStyle(fontSize:7.5)),backgroundColor:P.lilac,side:BorderSide.none,onPressed:()=>send(x))).toList()),
    ])),
    Padding(padding:const EdgeInsets.fromLTRB(12,6,12,10),child:Row(children:[Expanded(child:TextField(controller:input,onSubmitted:(_)=>send(),decoration:const InputDecoration(hintText:'Ask Nexus about your work…',isDense:true))),const SizedBox(width:7),IconButton.filled(onPressed:send,style:IconButton.styleFrom(backgroundColor:P.violet,foregroundColor:Colors.white),icon:const Icon(Icons.arrow_upward_rounded))])),
  ]);
}
class _SettingsPage extends StatelessWidget{const _SettingsPage();@override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(18,12,18,30),children:[
  const _PageHeading(title:'Workspace settings',subtitle:'Account and app preferences',icon:Icons.settings_rounded,color:P.violet),
  const SizedBox(height:14),const _SettingRow(icon:Icons.language_rounded,title:'Language',sub:'English · Hindi · Gujarati'),
  const _SettingRow(icon:Icons.palette_outlined,title:'Appearance',sub:'Light and dark themes'),
  const _SettingRow(icon:Icons.lock_outline_rounded,title:'Security & password',sub:'Account security preferences'),
  const _SettingRow(icon:Icons.devices_rounded,title:'Device session',sub:'Remember this device'),
  const _SettingRow(icon:Icons.privacy_tip_outlined,title:'Privacy & location',sub:'Shift-only location consent'),
  const _SettingRow(icon:Icons.info_outline_rounded,title:'About K&B Nexus',sub:'K&B NET SERVICE · © 2026'),
  const SizedBox(height:12),const _PreviewNote(),
]);}
class _SettingRow extends StatelessWidget{const _SettingRow({required this.icon,required this.title,required this.sub});final IconData icon;final String title,sub;@override Widget build(BuildContext context)=>ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:3,vertical:3),leading:Container(width:37,height:37,decoration:BoxDecoration(color:P.lilac,borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:P.violet,size:17)),title:Text(title,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w900)),subtitle:Text(sub,style:const TextStyle(fontSize:8,color:P.muted)),trailing:const Icon(Icons.chevron_right_rounded,color:P.muted));}
class _PageHeading extends StatelessWidget{const _PageHeading({required this.title,required this.subtitle,required this.icon,required this.color});final String title,subtitle;final IconData icon;final Color color;@override Widget build(BuildContext context)=>Row(children:[Container(width:40,height:40,decoration:BoxDecoration(color:color.withValues(alpha:.13),borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:color,size:19)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:TextStyle(color:ink(context),fontSize:18,fontWeight:FontWeight.w900,letterSpacing:-.4)),Text(subtitle,style:const TextStyle(color:P.muted,fontSize:8.5))]))]);}
class _PreviewNote extends StatelessWidget{const _PreviewNote();@override Widget build(BuildContext context)=>Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.info_outline_rounded,color:P.muted,size:12),const SizedBox(width:5),Expanded(child:Text('Illustrative design data only. No real customer, staff, payment or attendance record is changed.',style:TextStyle(color:Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha:.55),fontSize:7.3,height:1.4)))]);}

Color accent(String id)=>switch(id){'customers'=>P.cyan,'staff'=>P.violet,'plans'=>P.teal,'complaints'=>P.coral,'tasks'=>P.violet,'payments'=>P.coral,'subscriptions'=>P.teal,'invoices'=>P.violet,'expenses'=>P.amber,'installations'=>P.cyan,'inventory'=>P.teal,'visits'=>P.violet,'attendance'=>P.cyan,'calendar'=>P.violet,'announcements'=>P.coral,'messages'=>P.cyan,'notifications'=>P.amber,'audit'=>P.muted,_=>P.violet};
Color statusColor(String status){final s=status.toLowerCase();if(s.contains('active')||s.contains('present')||s.contains('received')||s.contains('completed')||s.contains('resolved')||s.contains('paid')||s.contains('in stock'))return P.teal;if(s.contains('due')||s.contains('open')||s.contains('high')||s.contains('overdue')||s.contains('low stock')||s.contains('pending')||s.contains('unread'))return P.coral;if(s.contains('field')||s.contains('progress')||s.contains('scheduled'))return P.violet;return P.amber;}
String searchHint(String page)=>switch(page){'customers'=>'Search name, mobile, ID or locality…','staff'=>'Search staff name, ID, zone or role…','plans'=>'Search provider, speed, plan code or price…','payments'=>'Search receipt, customer or payment method…','complaints'=>'Search ticket, customer or issue…','inventory'=>'Search SKU, equipment or stock status…',_=>'Search name, ID, status or reference…'};
String detailType(String page)=>switch(page){'customers'=>'CUSTOMER PROFILE','staff'=>'STAFF PROFILE','plans'=>'PLAN DETAILS','payments'=>'PAYMENT RECEIPT','complaints'=>'SERVICE TICKET','tasks'=>'TASK DETAILS','subscriptions'=>'SUBSCRIPTION','invoices'=>'INVOICE DETAILS','expenses'=>'EXPENSE RECORD','installations'=>'INSTALLATION JOB','inventory'=>'INVENTORY ITEM','visits'=>'FIELD VISIT','attendance'=>'ATTENDANCE RECORD','calendar'=>'CALENDAR ENTRY','announcements'=>'ANNOUNCEMENT','messages'=>'CONVERSATION','notifications'=>'NOTIFICATION','audit'=>'AUDIT EVENT','admins'=>'ADMIN ACCOUNT',_=>'RECORD DETAILS'};
List<String> related(String page)=>page=='customers'?['Plan & subscription','Payment ledger','Complaints','Assigned staff','Visits & installations']:page=='staff'?['Assigned tasks','Attendance & shifts','Collections recorded','Field visits','Permissions']:page=='payments'?['Customer profile','Invoice','Recorded by staff','Subscription period']:page=='plans'?['Customers using this plan','Price and GST','Plan status']:page=='complaints'?['Customer profile','Assigned staff','Follow-up task','Resolution history']:['Primary record','Related customer','Assigned team member','Activity history'];
String dateLabel(DateTime date)=>weekday(date.weekday)+'  ·  '+date.day.toString()+' '+month(date.month)+' '+date.year.toString();
String weekday(int day)=>const['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'][day-1];
String month(int m)=>const['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m-1];
String digitGroups(int n)=>n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'),(m)=>m[1]!+',');
String initials(String name)=>name.trim().split(RegExp(r'\s+')).where((x)=>x.isNotEmpty).take(2).map((x)=>x[0].toUpperCase()).join();
Color ink(BuildContext context)=>Theme.of(context).brightness==Brightness.dark?Colors.white:P.ink;
void snack(BuildContext context,String message)=>ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(content:Text(message),behavior:SnackBarBehavior.floating,duration:const Duration(seconds:2)));
void previewAction(BuildContext context,String action)=>snack(context,action+' · design preview only');

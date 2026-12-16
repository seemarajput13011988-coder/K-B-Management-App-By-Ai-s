import 'package:flutter/material.dart';

void main() => runApp(const NexusPreview());
const purple = Color(0xFF6858E8), ink = Color(0xFF20203A), muted = Color(0xFF85849A);
const lilac = Color(0xFFECE9FF), mint = Color(0xFFDEF6EC), peach = Color(0xFFFFE7DF), gold = Color(0xFFFFF0D5);

class NexusPreview extends StatefulWidget {
 const NexusPreview({super.key});
 @override State<NexusPreview> createState()=>_NexusPreviewState();
}
class _NexusPreviewState extends State<NexusPreview>{
 ThemeMode mode=ThemeMode.light;
 @override Widget build(BuildContext context)=>MaterialApp(debugShowCheckedModeBanner:false,title:'K&B Management Nexus',themeMode:mode,
 theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:purple),scaffoldBackgroundColor:const Color(0xFFF6F5FB),fontFamily:'Roboto'),
 darkTheme:ThemeData(useMaterial3:true,brightness:Brightness.dark,colorScheme:ColorScheme.fromSeed(seedColor:purple,brightness:Brightness.dark),scaffoldBackgroundColor:const Color(0xFF12121F)),
 home:Workspace(onTheme:()=>setState(()=>mode=mode==ThemeMode.light?ThemeMode.dark:ThemeMode.light)));
}
class Workspace extends StatefulWidget{
 const Workspace({super.key,required this.onTheme});final VoidCallback onTheme;
 @override State<Workspace> createState()=>_WorkspaceState();
}
class _WorkspaceState extends State<Workspace>{
 int tab=0;bool admin=true;
 @override Widget build(BuildContext context){
 final pages=[Dashboard(admin:admin,onGo:(v)=>setState(()=>tab=v)),const Customers(),Team(admin:admin),const Attendance(),const Finance()];
 final dark=Theme.of(context).brightness==Brightness.dark;
 return Scaffold(body:SafeArea(child:Column(children:[
 Padding(padding:const EdgeInsets.fromLTRB(19,12,17,9),child:Row(children:[
 Container(width:42,height:42,decoration:BoxDecoration(gradient:const LinearGradient(colors:[purple,Color(0xFF9A83FF)]),borderRadius:BorderRadius.circular(15)),child:const Icon(Icons.hub_rounded,color:Colors.white)),
 const SizedBox(width:10),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('K&B NEXUS',style:TextStyle(fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.7,color:muted)),Text('Management workspace',style:TextStyle(fontWeight:FontWeight.w900,fontSize:14))])),
 PopupMenuButton<String>(onSelected:(v){if(v=='theme')widget.onTheme();else setState(()=>admin=!admin);},itemBuilder:(_)=>[PopupMenuItem(value:'role',child:Text(admin?'Preview staff view':'Preview admin view')),const PopupMenuItem(value:'theme',child:Text('Switch appearance'))],child:Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:dark?Colors.white10:Colors.white,borderRadius:BorderRadius.circular(13)),child:const Icon(Icons.tune_rounded))),
 const SizedBox(width:8),CircleAvatar(backgroundColor:const Color(0xFFFFD9C8),child:Text(admin?'B':'S',style:const TextStyle(color:ink,fontWeight:FontWeight.w900)))
 ])),
 Expanded(child:AnimatedSwitcher(duration:const Duration(milliseconds:240),child:KeyedSubtree(key:ValueKey(tab),child:pages[tab]))),
 ])),bottomNavigationBar:NavigationBar(height:70,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const[
 NavigationDestination(icon:Icon(Icons.grid_view_rounded),label:'Home'),NavigationDestination(icon:Icon(Icons.people_alt_outlined),label:'Customers'),NavigationDestination(icon:Icon(Icons.groups_2_outlined),label:'Team'),NavigationDestination(icon:Icon(Icons.fact_check_outlined),label:'Attendance'),NavigationDestination(icon:Icon(Icons.account_balance_wallet_outlined),label:'Finance')]));
 }
}

class Dashboard extends StatelessWidget{
 const Dashboard({super.key,required this.admin,required this.onGo});final bool admin;final ValueChanged<int> onGo;
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(19,12,19,28),children:[
 Row(children:[const Text('WEDNESDAY  •  16 DEC',style:TextStyle(color:muted,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.3)),const Spacer(),pill('DESIGN PREVIEW',mint,const Color(0xFF188765))]),
 const SizedBox(height:16),Text(admin?'Good afternoon, Brajraj':'Welcome back, team',style:const TextStyle(fontSize:27,fontWeight:FontWeight.w900,letterSpacing:-.9)),
 const SizedBox(height:5),Text(admin?'Here is what is happening across K&B today.':'Your workday at a glance.',style:const TextStyle(color:muted,fontSize:13)),
 const SizedBox(height:19),Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF28214F),purple,Color(0xFF9583FF)]),borderRadius:BorderRadius.circular(26),boxShadow:const[BoxShadow(color:Color(0x286558E8),blurRadius:22,offset:Offset(0,10))]),child:Stack(children:[
 Positioned(right:-15,top:-25,child:Icon(Icons.blur_on_rounded,size:125,color:Colors.white.withValues(alpha:.08))),
 Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Row(children:[const Icon(Icons.bolt_rounded,color:Color(0xFFFFD77A)),const SizedBox(width:6),Text(admin?'BUSINESS PULSE':'MY WORKSPACE',style:const TextStyle(color:Colors.white70,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.4))]),
 const SizedBox(height:17),Text(admin?'Everything connected.':'Your day, organised.',style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900)),
 const SizedBox(height:5),Text(admin?'A snapshot of your service operations.':'Tasks, attendance and updates in one place.',style:const TextStyle(color:Colors.white70,fontSize:12)),
 const SizedBox(height:19),Row(children:[heroMetric(admin?'1,284':'08:42',admin?'ACTIVE CUSTOMERS':'SHIFT TIME'),Container(width:1,height:36,color:Colors.white24,margin:const EdgeInsets.symmetric(horizontal:20)),heroMetric(admin?'18':'04',admin?'OPEN REQUESTS':'TASKS TODAY'),const Spacer(),const Icon(Icons.arrow_outward_rounded,color:Colors.white,size:27)])
 ])])),
 const SizedBox(height:24),section('Today at a glance','OVERVIEW'),
 const SizedBox(height:11),GridView.count(crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),mainAxisSpacing:10,crossAxisSpacing:10,childAspectRatio:1.7,children:[
 metric(context,'Collections','₹ 24,850','+12.8% this week',Icons.payments_rounded,lilac,purple),
 metric(context,'Complaints','08','3 need attention',Icons.support_agent_rounded,peach,const Color(0xFFE36C55)),
 metric(context,'Team present','12 / 14','2 on field',Icons.groups_rounded,mint,const Color(0xFF199777)),
 metric(context,'Approvals','05','Review today',Icons.fact_check_rounded,gold,const Color(0xFFCB8B22))]),
 const SizedBox(height:23),section('Quick actions','GET THINGS DONE'),const SizedBox(height:11),
 Row(children:[quick('Add customer',Icons.person_add_alt_1_rounded,purple,()=>onGo(1)),quick('Payments',Icons.currency_rupee_rounded,const Color(0xFF1B9A7A),()=>onGo(4)),quick('Team status',Icons.groups_rounded,const Color(0xFFE17A58),()=>onGo(2)),quick('Attendance',Icons.event_available_rounded,const Color(0xFF498BCB),()=>onGo(3))]),
 const SizedBox(height:23),section('Needs your attention','PRIORITY QUEUE'),const SizedBox(height:10),
 priority(context,Icons.receipt_long_rounded,'Payment follow-up','3 customer payments need review','₹ 4,650',peach,const Color(0xFFD96B52)),
 priority(context,Icons.assignment_late_rounded,'Unassigned complaints','2 service requests are waiting','View queue',gold,const Color(0xFFCB8B22)),
 priority(context,Icons.verified_user_rounded,'Staff approvals','1 profile change needs approval','Review',lilac,purple),
 const SizedBox(height:18),section('Recent activity','LATEST UPDATES'),
 activity(context,'Payment recorded','Ravi Patel · Plan renewal','12 min ago',Icons.check_circle_rounded,mint),
 activity(context,'New complaint received','Internet speed · Customer #KB2048','38 min ago',Icons.support_agent_rounded,peach),
 activity(context,'Field visit completed','Installation · Naroda zone','1 hr ago',Icons.home_repair_service_rounded,lilac),
 ]);
}
class Customers extends StatefulWidget{const Customers({super.key});@override State<Customers> createState()=>_CustomersState();}
class _CustomersState extends State<Customers>{
 String q='';final records=[['Ravi Patel','KB2048','Active · 30 Mbps','RP'],['Nisha Shah','KB2041','Active · 50 Mbps','NS'],['Amit Prajapati','KB2037','Payment due','AP'],['Mehul Parmar','KB2029','Complaint open','MP'],['Kavita Joshi','KB2018','Active · 100 Mbps','KJ']];
 @override Widget build(BuildContext context){final found=records.where((r)=>r.join(' ').toLowerCase().contains(q.toLowerCase())).toList();return ListView(padding:const EdgeInsets.all(19),children:[
 heading('Customers','Customer relationships, service plans and account status.'),const SizedBox(height:17),
 TextField(onChanged:(v)=>setState(()=>q=v),decoration:InputDecoration(hintText:'Search name or customer ID',prefixIcon:const Icon(Icons.search_rounded),filled:true,fillColor:Theme.of(context).cardColor,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none))),
 const SizedBox(height:13),Row(children:[pill('1,284 TOTAL',lilac,purple),const SizedBox(width:7),pill('ACTIVE 1,206',mint,const Color(0xFF188765)),const Spacer(),IconButton(onPressed:()=>toast(context,'Filter preview'),icon:const Icon(Icons.filter_list_rounded))]),
 ...found.map((r)=>customer(context,r)),if(found.isEmpty)const Padding(padding:EdgeInsets.all(25),child:Text('No matching customers found.',textAlign:TextAlign.center))
 ]);}
}
class Team extends StatelessWidget{const Team({super.key,required this.admin});final bool admin;
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(19),children:[
 heading(admin?'Team & operations':'My assigned work',admin?'People, responsibilities and field activity.':'Your tasks and team updates.'),
 const SizedBox(height:17),Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:const Color(0xFF28214F),borderRadius:BorderRadius.circular(23)),child:Row(children:[const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('TEAM CAPACITY',style:TextStyle(color:Colors.white60,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.3)),SizedBox(height:9),Text('12 of 14 on duty',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900)),Text('85% team availability',style:TextStyle(color:Colors.white60,fontSize:11))])),SizedBox(width:68,height:68,child:CircularProgressIndicator(value:.85,strokeWidth:8,backgroundColor:Colors.white12,valueColor:const AlwaysStoppedAnimation(Color(0xFF9B8AFF))) )])),
 const SizedBox(height:22),section('Team members','PEOPLE'),member(context,'Brajraj Rajput','Super Admin','Online','BR',purple),member(context,'Kunal Patel','Field Technician','On field','KP',const Color(0xFF1B9A7A)),member(context,'Dhruv Shah','Support Executive','Available','DS',const Color(0xFFE17A58)),member(context,'Rohit Parmar','Installation Team','On field','RP',const Color(0xFF498BCB)),
 const SizedBox(height:20),section('Work queue','ASSIGNMENTS'),priority(context,Icons.router_rounded,'Router replacement','Assigned to Kunal · Naroda','10:30 AM',lilac,purple),priority(context,Icons.wifi_rounded,'Connection inspection','Assigned to Dhruv · Nikol','12:15 PM',mint,const Color(0xFF188765)),priority(context,Icons.home_repair_service_rounded,'New installation','Awaiting assignment','Today',gold,const Color(0xFFCB8B22))
 ]);}
}
class Attendance extends StatelessWidget{const Attendance({super.key});
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(19),children:[
 heading('Attendance','A clear view of check-ins, shifts and field activity.'),const SizedBox(height:17),
 Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF1E806E),Color(0xFF32B99A)]),borderRadius:BorderRadius.circular(24)),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('WEDNESDAY, 16 DECEMBER',style:TextStyle(color:Colors.white70,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.2)),SizedBox(height:10),Text('12 team members present',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900)),Text('2 working in the field · 2 not checked in',style:TextStyle(color:Colors.white70,fontSize:12))])),
 const SizedBox(height:21),section('Attendance summary','TODAY'),const SizedBox(height:11),Row(children:[attStat('Present','12',mint,const Color(0xFF188765)),const SizedBox(width:8),attStat('On field','02',lilac,purple),const SizedBox(width:8),attStat('Pending','02',gold,const Color(0xFFCB8B22))]),
 const SizedBox(height:22),section('Shift activity','TEAM TIMELINE'),timeline(context,'Kunal Patel','Checked in · Naroda zone','08:04 AM','Present',mint,const Color(0xFF188765)),timeline(context,'Dhruv Shah','Checked in · Office','08:16 AM','Present',mint,const Color(0xFF188765)),timeline(context,'Rohit Parmar','Field visit started','09:02 AM','On field',lilac,purple),timeline(context,'Amit Desai','Awaiting check-in','—','Pending',gold,const Color(0xFFCB8B22)),
 const SizedBox(height:12),const Text('Sample preview only. No employee attendance is changed.',style:TextStyle(color:muted,fontSize:11))
 ]);}
}
class Finance extends StatelessWidget{const Finance({super.key});
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(19),children:[
 heading('Finance & collections','Payments, invoices and business performance.'),const SizedBox(height:17),
 Container(padding:const EdgeInsets.all(21),decoration:BoxDecoration(color:const Color(0xFF28214F),borderRadius:BorderRadius.circular(24)),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('COLLECTIONS THIS MONTH',style:TextStyle(color:Colors.white60,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.4)),SizedBox(height:12),Text('₹ 3,84,650',style:TextStyle(color:Colors.white,fontSize:31,fontWeight:FontWeight.w900,letterSpacing:-1)),SizedBox(height:8),Text('↗  8.6% compared to last month',style:TextStyle(color:Color(0xFF75E0BB),fontSize:11,fontWeight:FontWeight.w800))])),
 const SizedBox(height:13),Row(children:[financeTile('Received','₹ 3.2L',mint,const Color(0xFF188765)),const SizedBox(width:9),financeTile('Outstanding','₹ 62.4K',peach,const Color(0xFFD96B52))]),
 const SizedBox(height:21),section('Recent transactions','PAYMENT ACTIVITY'),transaction(context,'Ravi Patel','Monthly broadband plan','₹ 649','Today · 11:42 AM',true),transaction(context,'Nisha Shah','Internet + IPTV plan','₹ 899','Today · 10:18 AM',true),transaction(context,'Amit Prajapati','Monthly renewal','₹ 549','Yesterday · 05:34 PM',false),transaction(context,'Mehul Parmar','Installation charge','₹ 1,200','Yesterday · 02:12 PM',true),
 const SizedBox(height:20),section('Finance tools','SHORTCUTS'),Row(children:[quick('New invoice',Icons.receipt_long_rounded,purple,()=>toast(context,'Invoice preview')),quick('Payment',Icons.add_card_rounded,const Color(0xFF1B9A7A),()=>toast(context,'Payment preview')),quick('Reports',Icons.bar_chart_rounded,const Color(0xFFE17A58),()=>toast(context,'Reports preview')),quick('Export',Icons.ios_share_rounded,const Color(0xFF498BCB),()=>toast(context,'Export preview'))])
 ]);}
}

Widget heading(String a,String b)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(a,style:const TextStyle(fontSize:27,fontWeight:FontWeight.w900,letterSpacing:-.8)),const SizedBox(height:5),Text(b,style:const TextStyle(color:muted,fontSize:13))]);
Widget section(String title,String label)=>Row(crossAxisAlignment:CrossAxisAlignment.end,children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:muted,fontSize:9,fontWeight:FontWeight.w900,letterSpacing:1.4)),const SizedBox(height:4),Text(title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900))])),const Text('VIEW ALL',style:TextStyle(color:purple,fontSize:9,fontWeight:FontWeight.w900,letterSpacing:.7))]);
Widget pill(String t,Color bg,Color fg)=>Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(30)),child:Text(t,style:TextStyle(color:fg,fontSize:9,fontWeight:FontWeight.w900,letterSpacing:.4)));
Widget heroMetric(String value,String label)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900)),Text(label,style:const TextStyle(color:Colors.white60,fontSize:8,fontWeight:FontWeight.w900,letterSpacing:.8))]);
Widget metric(BuildContext c,String title,String value,String note,IconData icon,Color bg,Color fg)=>Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:Theme.of(c).cardColor,borderRadius:BorderRadius.circular(18),border:Border.all(color:Theme.of(c).dividerColor.withValues(alpha:.25))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(width:30,height:30,decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(10)),child:Icon(icon,color:fg,size:17)),const Spacer(),Text(value,style:const TextStyle(fontSize:19,fontWeight:FontWeight.w900)),Text(title,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w800)),Text(note,style:const TextStyle(fontSize:9,color:muted))]));
Widget quick(String title,IconData icon,Color color,VoidCallback action)=>Expanded(child:InkWell(onTap:action,borderRadius:BorderRadius.circular(15),child:Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Column(children:[Container(width:47,height:47,decoration:BoxDecoration(color:color.withValues(alpha:.12),borderRadius:BorderRadius.circular(15)),child:Icon(icon,color:color,size:21)),const SizedBox(height:7),Text(title,textAlign:TextAlign.center,style:const TextStyle(fontSize:9,fontWeight:FontWeight.w800))]))));
Widget priority(BuildContext c,IconData icon,String title,String sub,String action,Color bg,Color fg)=>Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Theme.of(c).cardColor,borderRadius:BorderRadius.circular(16)),child:Row(children:[Container(width:38,height:38,decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:fg,size:18)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:12)),Text(sub,style:const TextStyle(color:muted,fontSize:10))])),Text(action,style:TextStyle(color:fg,fontSize:10,fontWeight:FontWeight.w900))]));
Widget activity(BuildContext c,String title,String sub,String time,IconData icon,Color bg)=>ListTile(contentPadding:EdgeInsets.zero,leading:Container(width:38,height:38,decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:ink,size:18)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),subtitle:Text(sub,style:const TextStyle(color:muted,fontSize:10)),trailing:Text(time,style:const TextStyle(color:muted,fontSize:9)));
Widget customer(BuildContext c,List<String> r)=>Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Theme.of(c).cardColor,borderRadius:BorderRadius.circular(16)),child:Row(children:[CircleAvatar(backgroundColor:lilac,child:Text(r[3],style:const TextStyle(color:purple,fontWeight:FontWeight.w900,fontSize:11))),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(r[0],style:const TextStyle(fontWeight:FontWeight.w900,fontSize:12)),Text(r[1],style:const TextStyle(color:muted,fontSize:10))])),Text(r[2],style:const TextStyle(fontWeight:FontWeight.w800,fontSize:10))]));
Widget member(BuildContext c,String name,String role,String status,String initials,Color color)=>Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Theme.of(c).cardColor,borderRadius:BorderRadius.circular(16)),child:Row(children:[CircleAvatar(backgroundColor:color.withValues(alpha:.14),child:Text(initials,style:TextStyle(color:color,fontWeight:FontWeight.w900,fontSize:11))),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(name,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:12)),Text(role,style:const TextStyle(color:muted,fontSize:10))])),pill(status,status=='Online'||status=='Available'?mint:lilac,status=='Online'||status=='Available'?const Color(0xFF188765):purple)]));
Widget attStat(String title,String value,Color bg,Color fg)=>Expanded(child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(16)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:TextStyle(color:fg,fontSize:22,fontWeight:FontWeight.w900)),Text(title,style:TextStyle(color:fg,fontSize:10,fontWeight:FontWeight.w800))])));
Widget timeline(BuildContext c,String name,String detail,String time,String status,Color bg,Color fg)=>Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Theme.of(c).cardColor,borderRadius:BorderRadius.circular(15)),child:Row(children:[Container(width:8,height:8,decoration:BoxDecoration(color:fg,shape:BoxShape.circle)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(name,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:12)),Text(detail,style:const TextStyle(color:muted,fontSize:10))])),Column(crossAxisAlignment:CrossAxisAlignment.end,children:[Text(time,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:10)),const SizedBox(height:4),pill(status,bg,fg)])]));
Widget financeTile(String title,String value,Color bg,Color fg)=>Expanded(child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(17)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:TextStyle(color:fg,fontSize:10,fontWeight:FontWeight.w800)),const SizedBox(height:6),Text(value,style:TextStyle(color:fg,fontSize:21,fontWeight:FontWeight.w900))])));
Widget transaction(BuildContext c,String name,String desc,String amount,String date,bool ok)=>ListTile(contentPadding:EdgeInsets.zero,leading:Container(width:38,height:38,decoration:BoxDecoration(color:ok?mint:peach,borderRadius:BorderRadius.circular(12)),child:Icon(ok?Icons.south_west_rounded:Icons.schedule_rounded,color:ok?const Color(0xFF188765):const Color(0xFFD96B52))),title:Text(name,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:12)),subtitle:Text('$desc · $date',style:const TextStyle(color:muted,fontSize:9)),trailing:Text(amount,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:12)));
void toast(BuildContext c,String m)=>ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(m),behavior:SnackBarBehavior.floating));

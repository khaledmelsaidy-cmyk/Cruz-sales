import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const apiUrl = 'https://mtbkmgaflgdbukwneavd.supabase.co';
const apiKey = 'sb_publishable_smL5GSex_Ns7gcARdhIOrw_gU4wdZ8S';
const gold = Color(0xFFD6AD5B), bg = Color(0xFF080D14), panel = Color(0xFF111A26);
final client = Supabase.instance.client;
String cash(dynamic value) => NumberFormat('#,##0.##', 'en').format(num.tryParse(value.toString()) ?? 0);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: apiUrl, publishableKey: apiKey);
  runApp(const CruzApp());
}
class CruzApp extends StatelessWidget {
  const CruzApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'CRUZ ERP', debugShowCheckedModeBanner: false, locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
      cardTheme: CardThemeData(color: panel),
      appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: Colors.white),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: const Color(0xFF0A111B), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: bg)),
    ),
    home: const Directionality(textDirection: TextDirection.rtl, child: AuthGate()),
  );
}
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override Widget build(BuildContext context) => StreamBuilder<AuthState>(
    stream: client.auth.onAuthStateChange,
    builder: (_, __) => client.auth.currentSession == null ? const LoginPage() : const MainPage(),
  );
}
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController(), password = TextEditingController();
  bool busy = false; String error = '';
  Future<void> submit() async {
    setState(() { busy = true; error = ''; });
    try { await client.auth.signInWithPassword(email: email.text.trim(), password: password.text); }
    catch (e) { if (mounted) setState(() => error = e.toString()); }
    if (mounted) setState(() => busy = false);
  }
  @override void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 430), child: Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('CRUZ ERP', textAlign: TextAlign.center, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: gold)),
      const SizedBox(height: 10), const Text('إدارة المبيعات والتحصيلات والمندوبين', textAlign: TextAlign.center),
      const SizedBox(height: 25), TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'البريد الإلكتروني')),
      const SizedBox(height: 12), TextField(controller: password, obscureText: true, onSubmitted: (_) => submit(), decoration: const InputDecoration(labelText: 'كلمة المرور')),
      if (error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error, style: const TextStyle(color: Colors.redAccent))),
      const SizedBox(height: 18), ElevatedButton(onPressed: busy ? null : submit, child: Text(busy ? 'جاري الدخول...' : 'تسجيل الدخول')),
    ]))),
  ))));
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override State<MainPage> createState() => _MainPageState();
}
class _MainPageState extends State<MainPage> {
  int tab = 0; bool loading = true; String error = '';
  Map<String,dynamic>? profile;
  List<Map<String,dynamic>> sales=[], collections=[], expenses=[], requests=[], adjustments=[];
  bool get isManager => profile?['role'] == 'manager';
  String get uid => client.auth.currentUser!.id;
  String get rep => (profile?['full_name'] ?? client.auth.currentUser?.email ?? '').toString();

  @override void initState() { super.initState(); refresh(); }
  Future<void> refresh() async {
    try {
      final p = await client.from('profiles').select().eq('id', uid).maybeSingle();
      if (p == null) throw Exception('الحساب غير مضاف إلى ملفات CRUZ. اطلب من المدير إضافته.');
      final s = await client.from('sales').select().isFilter('deleted_at', null).order('created_at', ascending: false).limit(500);
      final c = await client.from('collections').select().isFilter('deleted_at', null).order('created_at', ascending: false).limit(500);
      final e = await client.from('expenses').select().isFilter('deleted_at', null).order('created_at', ascending: false).limit(500);
      final r = p['role'] == 'manager' ? await client.from('change_requests').select().order('created_at', ascending: false).limit(500) : <Map<String,dynamic>>[];
      final d = p['role'] == 'manager' ? await client.from('debt_adjustments').select().isFilter('deleted_at', null).order('created_at', ascending: false).limit(500) : <Map<String,dynamic>>[];
      if (!mounted) return;
      setState(() { profile=Map<String,dynamic>.from(p); sales=List<Map<String,dynamic>>.from(s); collections=List<Map<String,dynamic>>.from(c); expenses=List<Map<String,dynamic>>.from(e); requests=List<Map<String,dynamic>>.from(r); adjustments=List<Map<String,dynamic>>.from(d); loading=false; error=''; });
    } catch(e) { if(mounted) setState(() { loading=false; error=e.toString(); }); }
  }
  void notify(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  double sum(List<Map<String,dynamic>> rows,String key) => rows.fold(0,(a,r)=>a+(num.tryParse(r[key].toString())??0));
  List<Map<String,dynamic>> rows(String t) => t=='sales'?sales:t=='collections'?collections:expenses;

  Future<void> add(String table) async {
    final customer=TextEditingController(), qty=TextEditingController(), price=TextEditingController(), amount=TextEditingController(), category=TextEditingController(text:'انتقالات'), description=TextEditingController(), notes=TextEditingController();
    String method='نقدي'; final key=GlobalKey<FormState>(); final sale=table=='sales', collection=table=='collections';
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(sale?'تسجيل بيع':collection?'تسجيل تحصيل':'تسجيل مصروف'),content:SizedBox(width:420,child:SingleChildScrollView(child:Form(key:key,child:Column(mainAxisSize:MainAxisSize.min,children:[
      if(sale||collection) TextFormField(controller:customer,decoration:const InputDecoration(labelText:'اسم المطعم'),validator:(v)=>v==null||v.trim().isEmpty?'مطلوب':null),
      if(sale)...[TextFormField(controller:qty,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'الكمية بالكيلو'),validator:(v)=>(double.tryParse(v??'')??0)<=0?'غير صحيح':null),TextFormField(controller:price,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'سعر الكيلو'),validator:(v)=>(double.tryParse(v??'')??-1)<0?'غير صحيح':null)],
      if(collection) DropdownButtonFormField<String>(value:method,decoration:const InputDecoration(labelText:'طريقة التحصيل'),items:['نقدي','تحويل بنكي','محفظة إلكترونية','أخرى'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>method=v??'نقدي'),
      if(!sale) TextFormField(controller:amount,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:collection?'المبلغ المحصّل':'المبلغ'),validator:(v)=>(double.tryParse(v??'')??0)<=0?'غير صحيح':null),
      if(!sale&&!collection)...[TextFormField(controller:category,decoration:const InputDecoration(labelText:'نوع المصروف')),TextFormField(controller:description,decoration:const InputDecoration(labelText:'البيان'))],
      TextFormField(controller:notes,decoration:const InputDecoration(labelText:'ملاحظات')),
    ])))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),ElevatedButton(onPressed:()=>Navigator.pop(ctx,key.currentState!.validate()),child:const Text('حفظ'))]));
    if(ok==true) try {
      final row=<String,dynamic>{'rep_id':uid,'rep_name':rep,'notes':notes.text.isEmpty?null:notes.text};
      final date=DateFormat('yyyy-MM-dd').format(DateTime.now());
      if(sale){final q=double.parse(qty.text),p=double.parse(price.text);row.addAll({'customer_name':customer.text.trim(),'quantity':q,'unit_price':p,'total':q*p,'sale_date':date});}
      else if(collection) row.addAll({'customer_name':customer.text.trim(),'amount':double.parse(amount.text),'method':method,'collection_date':date});
      else row.addAll({'category':category.text,'description':description.text,'amount':double.parse(amount.text),'expense_date':date});
      await client.from(table).insert(row); await refresh(); notify('تم الحفظ بنجاح');
    } catch(e){notify('تعذر الحفظ: '+e.toString());}
    for(final c in [customer,qty,price,amount,category,description,notes]){c.dispose();}
  }

  Future<void> sendRequest(String table,Map<String,dynamic> row,bool edit) async {
    final reason=TextEditingController();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(edit?'طلب تعديل':'طلب حذف'),content:TextField(controller:reason,decoration:const InputDecoration(labelText:'السبب')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),ElevatedButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('إرسال'))]));
    if(ok==true) try {
      await client.from('change_requests').insert({'request_type':edit?'edit':'delete','target_table':table,'target_id':row['id'],'requester_id':uid,'requester_name':rep,'reason':reason.text,'old_data':row,'proposed_data':edit?row:null});
      await refresh();notify('تم إرسال الطلب للمدير');
    } catch(e){notify('تعذر إرسال الطلب: '+e.toString());}
    reason.dispose();
  }

  Future<void> decide(Map<String,dynamic> r,bool approve) async {
    try {
      final table=r['target_table'].toString(), id=r['target_id'];
      if(approve) {
        if(r['request_type']=='delete') await client.from(table).update({'deleted_at':DateTime.now().toUtc().toIso8601String(),'deleted_by':uid}).eq('id',id).isFilter('deleted_at',null);
        else {final patch=Map<String,dynamic>.from(r['proposed_data']??{});for(final k in ['id','rep_id','rep_name','created_at','deleted_at','deleted_by']){patch.remove(k);}await client.from(table).update(patch).eq('id',id).isFilter('deleted_at',null);}
      }
      await client.from('change_requests').update({'status':approve?'approved':'rejected','reviewed_by':uid,'reviewed_at':DateTime.now().toUtc().toIso8601String(),'manager_note':approve?'تمت الموافقة':'تم الرفض'}).eq('id',r['id']).eq('status','pending');
      await refresh();notify(approve?'تم تنفيذ الطلب':'تم رفض الطلب');
    } catch(e){notify('تعذر تنفيذ الطلب: '+e.toString());}
  }

  Future<void> writeoff(String customer,double balance) async {
    final amount=TextEditingController(text:balance.toStringAsFixed(2)), reason=TextEditingController();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text('خصم مديونية '+customer),content:Column(mainAxisSize:MainAxisSize.min,children:[Text('الرصيد الحالي: '+cash(balance)),TextField(controller:amount,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'المبلغ المراد خصمه')),TextField(controller:reason,decoration:const InputDecoration(labelText:'السبب'))]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),ElevatedButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('تأكيد'))]));
    if(ok==true){final n=double.tryParse(amount.text);if(n==null||n<=0||n>balance)notify('المبلغ غير صحيح');else try{await client.from('debt_adjustments').insert({'customer_name':customer,'amount':n,'reason':reason.text,'created_by':uid,'created_by_name':rep});await refresh();notify('تم تسجيل التسوية');}catch(e){notify('تعذر الخصم: '+e.toString());}}
    amount.dispose();reason.dispose();
  }

  Future<void> restore(Map<String,dynamic> r) async {
    try{await client.from(r['target_table'].toString()).update({'deleted_at':null,'deleted_by':null}).eq('id',r['target_id']);await client.from('change_requests').update({'manager_note':'تمت الاستعادة بواسطة المدير'}).eq('id',r['id']);await refresh();notify('تمت الاستعادة');}catch(e){notify('تعذرت الاستعادة: '+e.toString());}
  }

  Widget dashboard(){
    final debtMap=<String,double>{};
    for(final r in sales){final k=r['customer_name'].toString();debtMap[k]=(debtMap[k]??0)+(num.tryParse(r['total'].toString())??0);}
    for(final r in collections){final k=r['customer_name'].toString();debtMap[k]=(debtMap[k]??0)-(num.tryParse(r['amount'].toString())??0);}
    for(final r in adjustments){final k=r['customer_name'].toString();debtMap[k]=(debtMap[k]??0)-(num.tryParse(r['amount'].toString())??0);}
    final debt=debtMap.values.fold<double>(0,(a,b)=>a+(b>0?b:0));
    Widget metric(String t,double v,IconData i)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(i,color:gold),Text(t),Text(cash(v),style:const TextStyle(fontSize:22,color:gold,fontWeight:FontWeight.bold)),const Text('جنيه',style:TextStyle(fontSize:11,color:Colors.white54))])));
    return RefreshIndicator(onRefresh:refresh,child:ListView(padding:const EdgeInsets.all(12),children:[GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:1.5,children:[metric('إجمالي المبيعات',sum(sales,'total'),Icons.point_of_sale),metric('التحصيلات',sum(collections,'amount'),Icons.payments),metric('المصروفات',sum(expenses,'amount'),Icons.receipt_long),metric('المديونيات',debt,Icons.account_balance_wallet)]),const Text('آخر المبيعات',style:TextStyle(fontWeight:FontWeight.bold)),...sales.take(5).map((r)=>ListTile(title:Text(r['customer_name'].toString()),subtitle:Text(r['sale_date'].toString()),trailing:Text(cash(r['total']))))]));
  }

  Widget records(String table){
    final list=rows(table), title=table=='sales'?'المبيعات':table=='collections'?'التحصيلات':'المصروفات';
    return Column(children:[Padding(padding:const EdgeInsets.all(12),child:Row(children:[Expanded(child:Text(title,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold))),ElevatedButton.icon(onPressed:()=>add(table),icon:const Icon(Icons.add),label:const Text('إضافة'))])),Expanded(child:RefreshIndicator(onRefresh:refresh,child:ListView.builder(itemCount:list.length,itemBuilder:(ctx,i){final r=list[i];final date=table=='sales'?'sale_date':table=='collections'?'collection_date':'expense_date';final value=table=='sales'?cash(r['total']):cash(r['amount']);return Card(child:ListTile(title:Text((r['customer_name']??r['category']).toString()),subtitle:Text(value+' جنيه • '+r[date].toString()+' • '+(r['rep_name']??'').toString()),trailing:!isManager&&r['rep_id']==uid?PopupMenuButton<String>(onSelected:(v)=>sendRequest(table,r,v=='edit'),itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('طلب تعديل')),PopupMenuItem(value:'delete',child:Text('طلب حذف'))]):null));})))]);
  }

  Widget debts(){
    final m=<String,List<double>>{};
    void put(String n,int i,double v){m.putIfAbsent(n,()=>[0,0,0]);m[n]![i]+=v;}
    for(final r in sales)put(r['customer_name'].toString(),0,num.tryParse(r['total'].toString())?.toDouble()??0);
    for(final r in collections)put(r['customer_name'].toString(),1,num.tryParse(r['amount'].toString())?.toDouble()??0);
    for(final r in adjustments)put(r['customer_name'].toString(),2,num.tryParse(r['amount'].toString())?.toDouble()??0);
    return RefreshIndicator(onRefresh:refresh,child:ListView(padding:const EdgeInsets.all(12),children:[const Text('حسابات المطاعم',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),...m.entries.map((e){final b=e.value[0]-e.value[1]-e.value[2];return Card(child:ListTile(title:Text(e.key),subtitle:Text('مبيعات '+cash(e.value[0])+' • تحصيل '+cash(e.value[1])+' • تسويات '+cash(e.value[2])),trailing:Column(mainAxisSize:MainAxisSize.min,children:[Text(cash(b),style:TextStyle(color:b>0?Colors.redAccent:Colors.greenAccent)),if(isManager&&b>0)TextButton(onPressed:()=>writeoff(e.key,b),child:const Text('خصم'))])));})]));
  }

  Widget requestList()=>RefreshIndicator(onRefresh:refresh,child:ListView(padding:const EdgeInsets.all(12),children:[const Text('طلبات الحذف والتعديل',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),...requests.map((r){final pending=r['status']=='pending', deleted=r['request_type']=='delete';final old=r['old_data']??{};return Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text((deleted?'حذف':'تعديل')+' • '+r['target_table'].toString()+' #'+r['target_id'].toString()),Text('المندوب: '+(r['requester_name']??'').toString()),Text('السبب: '+(r['reason']??'').toString()),Text('البيانات: '+(old['customer_name']??old['category']??'').toString()),if(pending)Wrap(children:[ElevatedButton(onPressed:()=>decide(r,true),child:const Text('موافقة')),TextButton(onPressed:()=>decide(r,false),child:const Text('رفض'))]),if(!pending&&r['status']=='approved'&&deleted)TextButton(onPressed:()=>restore(r),child:const Text('استعادة العملية'))])));})]));

  @override Widget build(BuildContext context){
    final pages=<Widget>[dashboard(),records('sales'),records('collections'),records('expenses'),debts(),if(isManager)requestList()];
    final labels=<String>['الرئيسية','المبيعات','التحصيلات','المصروفات','الديون',if(isManager)'الطلبات'];
    final icons=<IconData>[Icons.dashboard,Icons.point_of_sale,Icons.payments,Icons.receipt_long,Icons.account_balance_wallet,if(isManager)Icons.fact_check];
    if(tab>=pages.length)tab=0;
    return Scaffold(appBar:AppBar(title:const Text('CRUZ ERP',style:TextStyle(color:gold,fontWeight:FontWeight.w900)),actions:[IconButton(onPressed:refresh,icon:const Icon(Icons.refresh)),IconButton(onPressed:()=>client.auth.signOut(),icon:const Icon(Icons.logout))]),
      body:loading?const Center(child:CircularProgressIndicator(color:gold)):error.isNotEmpty?Center(child:Padding(padding:const EdgeInsets.all(20),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(error,textAlign:TextAlign.center),ElevatedButton(onPressed:refresh,child:const Text('إعادة المحاولة'))]))):pages[tab],
      bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),backgroundColor:panel,indicatorColor:gold.withOpacity(.18),destinations:[for(var i=0;i<labels.length;i++)NavigationDestination(icon:Icon(icons[i]),label:labels[i])]));
  }
}

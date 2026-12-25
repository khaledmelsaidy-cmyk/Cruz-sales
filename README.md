# Cruz-sales
Nothing just for sales
<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="theme-color" content="#10243a"><title>CRUZ Sales</title>
<link rel="manifest" href="manifest.webmanifest">
<style>
:root{--navy:#10243a;--navy2:#183b59;--gold:#d8ad58;--bg:#f3f6f9;--card:#fff;--ink:#182433;--muted:#718096;--line:#e5eaf0;--green:#16845b;--red:#c44949}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font-family:Tahoma,Arial,sans-serif}
header{background:linear-gradient(120deg,var(--navy),var(--navy2));color:#fff;padding:18px 16px 22px;border-bottom:4px solid var(--gold)}
.top{max-width:1100px;margin:auto;display:flex;align-items:center;justify-content:space-between;gap:12px}.brand{font-size:23px;font-weight:800;letter-spacing:1px}.brand span{color:var(--gold)}.sub{font-size:12px;color:#d6e0ea;margin-top:4px}
main{max-width:1100px;margin:18px auto;padding:0 14px 36px}.panel,.card{background:var(--card);border:1px solid var(--line);border-radius:15px;padding:16px;box-shadow:0 3px 14px #10243a0a}
.login{max-width:430px;margin:38px auto}.login h2{margin-top:0}.field{display:flex;flex-direction:column;gap:6px;margin:10px 0}.field label{font-size:13px;font-weight:700;color:#415064}.field input,.field select,.field textarea{width:100%;padding:12px;border:1px solid #d8e0e8;border-radius:10px;font:inherit;background:#fff;min-height:44px}
button{border:0;border-radius:10px;padding:11px 15px;background:var(--navy);color:white;font:inherit;font-weight:700;cursor:pointer}button.gold{background:var(--gold);color:#182433}button.ghost{background:#edf2f7;color:var(--navy)}button.danger{background:#fff0f0;color:var(--red)}button:disabled{opacity:.5;cursor:not-allowed}
.actions{display:flex;gap:8px;flex-wrap:wrap;align-items:center}.hidden{display:none!important}.muted{color:var(--muted);font-size:13px}.error{color:var(--red);font-size:13px;margin-top:8px}.success{color:var(--green);font-size:13px;margin-top:8px}
.nav{display:flex;gap:8px;overflow:auto;padding:4px 0 14px}.nav button{white-space:nowrap;background:#e5ebf1;color:#29445c}.nav button.active{background:var(--navy);color:#fff}
.grid{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:12px;margin:12px 0}.stat{padding:15px}.stat .k{font-size:12px;color:var(--muted)}.stat .v{font-size:23px;font-weight:800;margin-top:7px;color:var(--navy);direction:ltr;text-align:right}.stat .hint{font-size:11px;color:var(--muted);margin-top:4px}
.content-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:14px}.section-title{margin:0 0 12px;font-size:18px}.table-wrap{overflow:auto}table{width:100%;border-collapse:collapse;min-width:580px;font-size:13px}th,td{padding:10px;border-bottom:1px solid var(--line);text-align:right;white-space:nowrap}th{background:#f6f8fa;color:#4b5d70}
.form-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:0 12px}.wide{grid-column:1/-1}.pill{display:inline-block;border-radius:20px;background:#edf2f7;padding:5px 9px;font-size:11px;color:#38516a}.toast{position:fixed;bottom:18px;left:18px;right:18px;max-width:480px;margin:auto;background:#173b59;color:white;padding:13px 16px;border-radius:12px;box-shadow:0 8px 30px #0002;z-index:10}
footer{text-align:center;color:#8793a1;font-size:11px;padding:20px}
@media(max-width:760px){.grid{grid-template-columns:repeat(2,minmax(0,1fr))}.content-grid{grid-template-columns:1fr}.top{align-items:flex-start}.brand{font-size:20px}.form-grid{grid-template-columns:1fr}.wide{grid-column:auto}.stat .v{font-size:20px}}
</style>
</head>
<body>
<header><div class="top"><div><div class="brand">CR<span>U</span>Z SALES</div><div class="sub">إدارة المبيعات والتحصيلات والمندوبين</div></div><div class="actions"><span id="userLabel" class="pill hidden"></span><button id="logoutBtn" class="ghost hidden">خروج</button></div></div></header>
<main>
<section id="loginView" class="panel login">
<h2>تسجيل الدخول</h2><p class="muted">ادخل بيانات الحساب المخصص لك من مدير CRUZ.</p>
<div class="field"><label>البريد الإلكتروني</label><input id="email" type="email" autocomplete="username" placeholder="name@example.com"></div>
<div class="field"><label>كلمة المرور</label><input id="password" type="password" autocomplete="current-password" placeholder="••••••••"></div>
<button id="loginBtn" style="width:100%">دخول</button><div id="loginError" class="error"></div>
</section>

<section id="appView" class="hidden">
<div class="nav" id="nav">
<button class="active" data-page="dashboard">لوحة المتابعة</button>
<button data-page="sales">تسجيل المبيعات</button>
<button data-page="collections">التحصيلات</button>
<button data-page="expenses">المصروفات</button>
<button data-page="debts">ديون المطاعم</button>
</div>
<section id="page-dashboard">
<div class="grid">
<div class="card stat"><div class="k">إجمالي المبيعات</div><div class="v" id="totalSales">0</div><div class="hint">جنيه مصري</div></div>
<div class="card stat"><div class="k">إجمالي التحصيلات</div><div class="v" id="totalCollections">0</div><div class="hint">جنيه مصري</div></div>
<div class="card stat"><div class="k">إجمالي المصروفات</div><div class="v" id="totalExpenses">0</div><div class="hint">جنيه مصري</div></div>
<div class="card stat"><div class="k">إجمالي المديونيات</div><div class="v" id="totalDebt">0</div><div class="hint">المبيعات ناقص التحصيلات</div></div>
</div>
<div class="content-grid">
<div class="card"><h3 class="section-title">ملخص المندوبين</h3><div class="table-wrap"><table><thead><tr><th>المندوب</th><th>المبيعات</th><th>التحصيلات</th></tr></thead><tbody id="repSummary"></tbody></table></div></div>
<div class="card"><h3 class="section-title">آخر العمليات</h3><div class="table-wrap"><table><thead><tr><th>النوع</th><th>المطعم / البيان</th><th>القيمة</th><th>التاريخ</th></tr></thead><tbody id="recentRows"></tbody></table></div></div>
</div>
</section>

<section id="page-sales" class="hidden">
<div class="content-grid">
<div class="card"><h3 class="section-title">تسجيل عملية بيع</h3>
<form id="salesForm"><div class="form-grid">
<div class="field"><label>اسم المطعم</label><input name="customer" required placeholder="اسم المطعم"></div>
<div class="field"><label>الكمية بالكيلو</label><input name="qty" type="number" min=".01" step=".01" required></div>
<div class="field"><label>سعر الكيلو (جنيه)</label><input name="price" type="number" min="0" step=".01" required></div>
<div class="field"><label>تاريخ البيع</label><input name="date" type="date" required></div>
<div class="field wide"><label>ملاحظات</label><textarea name="notes" rows="2"></textarea></div>
</div><button type="submit">حفظ البيع</button></form></div>
<div class="card"><h3 class="section-title">سجل المبيعات</h3><div class="table-wrap"><table><thead><tr><th>التاريخ</th><th>المندوب</th><th>المطعم</th><th>الكمية</th><th>الإجمالي</th></tr></thead><tbody id="salesRows"></tbody></table></div></div>
</div></section>

<section id="page-collections" class="hidden"><div class="content-grid">
<div class="card"><h3 class="section-title">تسجيل تحصيل</h3><form id="collectionForm"><div class="form-grid">
<div class="field"><label>اسم المطعم</label><input name="customer" required></div>
<div class="field"><label>المبلغ المحصّل (جنيه)</label><input name="amount" type="number" min=".01" step=".01" required></div>
<div class="field"><label>طريقة التحصيل</label><select name="method"><option>نقدي</option><option>تحويل بنكي</option><option>محفظة إلكترونية</option><option>أخرى</option></select></div>
<div class="field"><label>التاريخ</label><input name="date" type="date" required></div>
<div class="field wide"><label>ملاحظات</label><textarea name="notes" rows="2"></textarea></div>
</div><button type="submit">حفظ التحصيل</button></form></div>
<div class="card"><h3 class="section-title">سجل التحصيلات</h3><div class="table-wrap"><table><thead><tr><th>التاريخ</th><th>المندوب</th><th>المطعم</th><th>المبلغ</th><th>الطريقة</th></tr></thead><tbody id="collectionRows"></tbody></table></div></div>
</div></section>

<section id="page-expenses" class="hidden"><div class="content-grid">
<div class="card"><h3 class="section-title">تسجيل مصروف</h3><form id="expenseForm"><div class="form-grid">
<div class="field"><label>نوع المصروف</label><select name="category"><option>انتقالات</option><option>وقود</option><option>تحميل وتنزيل</option><option>وجبات</option><option>صيانة</option><option>أخرى</option></select></div>
<div class="field"><label>المبلغ (جنيه)</label><input name="amount" type="number" min=".01" step=".01" required></div>
<div class="field"><label>التاريخ</label><input name="date" type="date" required></div>
<div class="field"><label>البيان</label><input name="description" placeholder="تفاصيل المصروف"></div>
<div class="field wide"><label>ملاحظات</label><textarea name="notes" rows="2"></textarea></div>
</div><button type="submit">حفظ المصروف</button></form></div>
<div class="card"><h3 class="section-title">سجل المصروفات</h3><div class="table-wrap"><table><thead><tr><th>التاريخ</th><th>المسؤول</th><th>النوع</th><th>البيان</th><th>المبلغ</th></tr></thead><tbody id="expenseRows"></tbody></table></div></div>
</div></section>

<section id="page-debts" class="hidden"><div class="card"><h3 class="section-title">حسابات المطاعم والديون</h3><p class="muted">الرصيد = إجمالي فواتير البيع − إجمالي التحصيلات. الرصيد الموجب يعني أن على المطعم مديونية.</p><div class="table-wrap"><table><thead><tr><th>المطعم</th><th>إجمالي المبيعات</th><th>إجمالي التحصيلات</th><th>الرصيد</th></tr></thead><tbody id="debtRows"></tbody></table></div></div></section>
</section>
<footer>CRUZ SALES • نسخة تجريبية قابلة للربط بقاعدة بيانات سحابية</footer>
</main>
<div id="toast" class="toast hidden"></div>
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script>
/* ضع بيانات مشروع Supabase في المتغيرين أدناه بعد إنشاء المشروع. */
const SUPABASE_URL = "YOUR_SUPABASE_URL";
const SUPABASE_ANON_KEY = "YOUR_SUPABASE_ANON_KEY";
const configured = SUPABASE_URL.startsWith("https://") && !SUPABASE_URL.includes("YOUR_") && !SUPABASE_ANON_KEY.includes("YOUR_");
const $ = id => document.getElementById(id);
let db=null, currentUser=null, profile=null, sales=[], collections=[], expenses=[], realtimeChannel=null;

function money(n){return (Number(n)||0).toLocaleString("en-EG",{maximumFractionDigits:2});}
function dateToday(){return new Date().toISOString().slice(0,10);}
function toast(msg){$("toast").textContent=msg;$("toast").classList.remove("hidden");setTimeout(()=>$("toast").classList.add("hidden"),3500);}
function esc(s){return String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));}
function showPage(page){document.querySelectorAll("[id^=page-]").forEach(x=>x.classList.add("hidden"));$("page-"+page).classList.remove("hidden");document.querySelectorAll("#nav button").forEach(b=>b.classList.toggle("active",b.dataset.page===page));}
function setDateDefaults(){document.querySelectorAll('input[type="date"]').forEach(x=>x.value=dateToday());}
function showApp(){
 $("loginView").classList.add("hidden");$("appView").classList.remove("hidden");$("logoutBtn").classList.remove("hidden");$("userLabel").classList.remove("hidden");
 $("userLabel").textContent=(profile?.full_name||currentUser.email)+(profile?.role==="manager"?" • مدير":" • مندوب");
 $("nav").querySelector('[data-page="debts"]').classList.toggle("hidden",profile?.role!=="manager");
}
function render(){
 const totalS=sales.reduce((a,x)=>a+Number(x.total||x.quantity*x.unit_price||0),0);
 const totalC=collections.reduce((a,x)=>a+Number(x.amount||0),0);
 const totalE=expenses.reduce((a,x)=>a+Number(x.amount||0),0);
 $("totalSales").textContent=money(totalS);$("totalCollections").textContent=money(totalC);$("totalExpenses").textContent=money(totalE);$("totalDebt").textContent=money(totalS-totalC);
 $("salesRows").innerHTML=sales.slice(0,80).map(x=>`<tr><td>${esc(x.sale_date)}</td><td>${esc(x.rep_name||"")}</td><td>${esc(x.customer_name)}</td><td>${money(x.quantity)} كجم</td><td>${money(x.total??x.quantity*x.unit_price)}</td></tr>`).join("");
 $("collectionRows").innerHTML=collections.slice(0,80).map(x=>`<tr><td>${esc(x.collection_date)}</td><td>${esc(x.rep_name||"")}</td><td>${esc(x.customer_name)}</td><td>${money(x.amount)}</td><td>${esc(x.method||"")}</td></tr>`).join("");
 $("expenseRows").innerHTML=expenses.slice(0,80).map(x=>`<tr><td>${esc(x.expense_date)}</td><td>${esc(x.rep_name||"")}</td><td>${esc(x.category)}</td><td>${esc(x.description||"")}</td><td>${money(x.amount)}</td></tr>`).join("");
 const repMap={}; sales.forEach(x=>{const n=x.rep_name||"غير محدد";repMap[n]??={s:0,c:0};repMap[n].s+=Number(x.total??x.quantity*x.unit_price);});
 collections.forEach(x=>{const n=x.rep_name||"غير محدد";repMap[n]??={s:0,c:0};repMap[n].c+=Number(x.amount);});
 $("repSummary").innerHTML=Object.entries(repMap).map(([n,v])=>`<tr><td>${esc(n)}</td><td>${money(v.s)}</td><td>${money(v.c)}</td></tr>`).join("")||'<tr><td colspan="3">لا توجد بيانات بعد</td></tr>';
 const recent=[...sales.map(x=>({kind:"بيع",name:x.customer_name,val:x.total??x.quantity*x.unit_price,date:x.sale_date,at:x.created_at})),...collections.map(x=>({kind:"تحصيل",name:x.customer_name,val:x.amount,date:x.collection_date,at:x.created_at})),...expenses.map(x=>({kind:"مصروف",name:x.description||x.category,val:x.amount,date:x.expense_date,at:x.created_at}))].sort((a,b)=>String(b.at||b.date).localeCompare(String(a.at||a.date))).slice(0,12);
 $("recentRows").innerHTML=recent.map(x=>`<tr><td>${x.kind}</td><td>${esc(x.name)}</td><td>${money(x.val)}</td><td>${esc(x.date)}</td></tr>`).join("")||'<tr><td colspan="4">لا توجد عمليات بعد</td></tr>';
 const by={};sales.forEach(x=>{by[x.customer_name]??={s:0,c:0};by[x.customer_name].s+=Number(x.total??x.quantity*x.unit_price);});collections.forEach(x=>{by[x.customer_name]??={s:0,c:0};by[x.customer_name].c+=Number(x.amount);});
 $("debtRows").innerHTML=Object.entries(by).map(([n,v])=>`<tr><td>${esc(n)}</td><td>${money(v.s)}</td><td>${money(v.c)}</td><td style="color:${v.s-v.c>0?"#c44949":"#16845b"};font-weight:bold">${money(v.s-v.c)}</td></tr>`).join("")||'<tr><td colspan="4">لا توجد حسابات بعد</td></tr>';
}
async function loadData(){
 const [s,c,e]=await Promise.all([
 db.from("sales").select("*").order("created_at",{ascending:false}).limit(500),
 db.from("collections").select("*").order("created_at",{ascending:false}).limit(500),
 db.from("expenses").select("*").order("created_at",{ascending:false}).limit(500)
 ]);
 if(s.error||c.error||e.error){toast("تعذر تحميل البيانات: "+(s.error||c.error||e.error).message);return;}
 sales=s.data||[];collections=c.data||[];expenses=e.data||[];render();
}
async function boot(){
 if(!configured){$("loginError").textContent="يلزم ربط التطبيق بقاعدة بيانات Supabase أولًا. راجع ملف README."; $("loginBtn").disabled=true;return;}
 db=window.supabase.createClient(SUPABASE_URL,SUPABASE_ANON_KEY);
 const {data:{session}}=await db.auth.getSession();if(session) await enter(session.user);
 db.auth.onAuthStateChange(async(_event,session)=>{if(session) await enter(session.user);else{currentUser=null;profile=null;$("appView").classList.add("hidden");$("loginView").classList.remove("hidden");$("logoutBtn").classList.add("hidden");$("userLabel").classList.add("hidden");}});
}
async function enter(user){
 currentUser=user;
 const {data,error}=await db.from("profiles").select("*").eq("id",user.id).single();
 if(error||!data){await db.auth.signOut();$("loginError").textContent="الحساب غير مضاف إلى ملفات CRUZ. تواصل مع المدير.";return;}
 profile=data;showApp();setDateDefaults();await loadData();
 if(realtimeChannel) db.removeChannel(realtimeChannel);
 realtimeChannel=db.channel("cruz-live").on("postgres_changes",{event:"INSERT",schema:"public",table:"sales"},payload=>{toast("تم تسجيل عملية بيع جديدة");loadData();}).on("postgres_changes",{event:"INSERT",schema:"public",table:"collections"},payload=>{toast("تم تسجيل تحصيل جديد");loadData();}).on("postgres_changes",{event:"INSERT",schema:"public",table:"expenses"},payload=>{toast("تم تسجيل مصروف جديد");loadData();}).subscribe();
}
$("loginBtn").onclick=async()=>{if(!db){$("loginError").textContent="قاعدة البيانات غير مربوطة بعد.";return;}$("loginError").textContent="";$("loginBtn").disabled=true;const {error}=await db.auth.signInWithPassword({email:$("email").value.trim(),password:$("password").value});$("loginBtn").disabled=false;if(error)$("loginError").textContent=error.message;};
$("logoutBtn").onclick=()=>db?.auth.signOut();
$("nav").onclick=e=>{const b=e.target.closest("button[data-page]");if(b)showPage(b.dataset.page);};
function formData(form){return Object.fromEntries(new FormData(form).entries());}
async function save(table,row,form){
 const {error}=await db.from(table).insert(row);
 if(error){toast("لم يتم الحفظ: "+error.message);return;}
 form.reset();setDateDefaults();toast("تم الحفظ بنجاح");await loadData();
}
$("salesForm").onsubmit=async e=>{e.preventDefault();const f=e.currentTarget,d=formData(f);await save("sales",{rep_id:currentUser.id,rep_name:profile.full_name,customer_name:d.customer.trim(),quantity:Number(d.qty),unit_price:Number(d.price),total:Number(d.qty)*Number(d.price),sale_date:d.date,notes:d.notes||null},f);};
$("collectionForm").onsubmit=async e=>{e.preventDefault();const f=e.currentTarget,d=formData(f);await save("collections",{rep_id:currentUser.id,rep_name:profile.full_name,customer_name:d.customer.trim(),amount:Number(d.amount),method:d.method,collection_date:d.date,notes:d.notes||null},f);};
$("expenseForm").onsubmit=async e=>{e.preventDefault();const f=e.currentTarget,d=formData(f);await save("expenses",{rep_id:currentUser.id,rep_name:profile.full_name,category:d.category,description:d.description||null,amount:Number(d.amount),expense_date:d.date,notes:d.notes||null},f);};
boot();
</script>
</body></html>

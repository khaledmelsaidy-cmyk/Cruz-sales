import "jsr:@supabase/functions-js/edge-runtime.d.ts";

const REPORT_TO = "khaledmelsaidy@gmail.com";
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const RESEND_API_KEY = Deno.env.get("RESEND_API_KEY") ?? "";
const REPORT_FROM_EMAIL = Deno.env.get("REPORT_FROM_EMAIL") ?? "";
const CRON_SECRET = Deno.env.get("CRON_SECRET") ?? "";

type Sale = { id: string; rep_name: string; customer_name: string; quantity: number; unit_price: number; total: number; sale_date: string; notes: string | null; created_at: string };
type Collection = { id: string; rep_name: string; customer_name: string; amount: number; method: string; collection_date: string; notes: string | null; created_at: string };
type Expense = { id: string; rep_name: string; category: string; description: string | null; amount: number; expense_date: string; notes: string | null; created_at: string };

const esc = (v: unknown) => String(v ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]!));
const money = (v: unknown) => Number(v ?? 0).toLocaleString("en-EG", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const localTime = (v: string) => new Date(v).toLocaleString("ar-EG", { timeZone: "Africa/Cairo", dateStyle: "medium", timeStyle: "short" });

async function getRows<T>(table: string, start: string): Promise<T[]> {
  const rows: T[] = [];
  for (let offset = 0; ; offset += 1000) {
    const url = new URL(`${SUPABASE_URL}/rest/v1/${table}`);
    url.searchParams.set("select", "*");
    url.searchParams.set("created_at", `gte.${start}`);
    url.searchParams.set("order", "created_at.asc");
    const response = await fetch(url, {
      headers: {
        apikey: SERVICE_KEY,
        Authorization: `Bearer ${SERVICE_KEY}`,
        Range: `${offset}-${offset + 999}`,
      },
    });
    if (!response.ok) throw new Error(`تعذر قراءة جدول ${table}: ${response.status} ${await response.text()}`);
    const page = await response.json() as T[];
    rows.push(...page);
    if (page.length < 1000) break;
  }
  return rows;
}

function tableRows(items: Array<Record<string, unknown>>, cols: Array<[string, (r: Record<string, unknown>) => string]>, empty: string) {
  if (!items.length) return `<tr><td colspan="${cols.length}" class="empty">${empty}</td></tr>`;
  return items.map((item) => `<tr>${cols.map(([, render]) => `<td>${render(item)}</td>`).join("")}</tr>`).join("");
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("Method not allowed", { status: 405 });
  if (!CRON_SECRET || req.headers.get("x-cron-secret") !== CRON_SECRET) {
    return Response.json({ error: "Unauthorized" }, { status: 401 });
  }
  if (!SUPABASE_URL || !SERVICE_KEY || !RESEND_API_KEY || !REPORT_FROM_EMAIL) {
    return Response.json({ error: "Missing server secrets: SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, RESEND_API_KEY, REPORT_FROM_EMAIL" }, { status: 500 });
  }

  try {
    const end = new Date();
    const start = new Date(end.getTime() - 24 * 60 * 60 * 1000);
    const startIso = start.toISOString();
    const [sales, collections, expenses] = await Promise.all([
      getRows<Sale>("sales", startIso),
      getRows<Collection>("collections", startIso),
      getRows<Expense>("expenses", startIso),
    ]);

    const salesTotal = sales.reduce((sum, row) => sum + Number(row.total ?? Number(row.quantity) * Number(row.unit_price)), 0);
    const quantityTotal = sales.reduce((sum, row) => sum + Number(row.quantity ?? 0), 0);
    const collectionsTotal = collections.reduce((sum, row) => sum + Number(row.amount ?? 0), 0);
    const expensesTotal = expenses.reduce((sum, row) => sum + Number(row.amount ?? 0), 0);
    const netMovement = salesTotal - expensesTotal;

    const repMap = new Map<string, { sales: number; qty: number; collections: number; expenses: number }>();
    const rep = (name: string) => {
      const key = name || "غير محدد";
      if (!repMap.has(key)) repMap.set(key, { sales: 0, qty: 0, collections: 0, expenses: 0 });
      return repMap.get(key)!;
    };
    for (const x of sales) { const r = rep(x.rep_name); r.sales += Number(x.total ?? Number(x.quantity) * Number(x.unit_price)); r.qty += Number(x.quantity); }
    for (const x of collections) rep(x.rep_name).collections += Number(x.amount);
    for (const x of expenses) rep(x.rep_name).expenses += Number(x.amount);

    const reps = [...repMap.entries()].sort((a, b) => b[1].sales - a[1].sales);
    const repHtml = reps.length ? reps.map(([name, x]) => `<tr><td>${esc(name)}</td><td>${money(x.qty)} كجم</td><td>${money(x.sales)} ج.م</td><td>${money(x.collections)} ج.م</td><td>${money(x.expenses)} ج.م</td></tr>`).join("") : '<tr><td colspan="5" class="empty">لا توجد حركة</td></tr>';

    const html = `<!doctype html><html lang="ar" dir="rtl"><meta charset="utf-8"><body style="margin:0;background:#f3f5f8;font-family:Arial,Tahoma,sans-serif;color:#17263b"><div style="max-width:850px;margin:24px auto;padding:24px;background:#fff;border-radius:14px"><h1 style="color:#b78a36;margin:0 0 8px">CRUZ SALES</h1><h2 style="margin:0 0 8px">التقرير اليومي</h2><p style="color:#667085">الفترة: ${esc(localTime(startIso))} — ${esc(localTime(end.toISOString()))} (آخر 24 ساعة)</p><div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px"><div style="background:#f7f8fa;padding:14px;border-radius:10px">إجمالي المبيعات<strong style="display:block;font-size:22px">${money(salesTotal)} ج.م</strong></div><div style="background:#f7f8fa;padding:14px;border-radius:10px">الكمية المباعة<strong style="display:block;font-size:22px">${money(quantityTotal)} كجم</strong></div><div style="background:#f7f8fa;padding:14px;border-radius:10px">إجمالي التحصيلات<strong style="display:block;font-size:22px">${money(collectionsTotal)} ج.م</strong></div><div style="background:#f7f8fa;padding:14px;border-radius:10px">إجمالي المصروفات<strong style="display:block;font-size:22px">${money(expensesTotal)} ج.م</strong></div><div style="background:#eef5f1;padding:14px;border-radius:10px;grid-column:1/-1">صافي الحركة (المبيعات − المصروفات)<strong style="display:block;font-size:22px">${money(netMovement)} ج.م</strong></div></div><p style="font-size:13px;color:#667085">ملحوظة: التحصيلات معروضة بشكل مستقل؛ لا يتم خصمها من مبيعات نفس الفترة لحساب مديونية العملاء، لأن التحصيل قد يخص فواتير سابقة.</p><h3>ملخص المندوبين</h3><table style="width:100%;border-collapse:collapse"><thead><tr><th>المندوب</th><th>الكمية</th><th>المبيعات</th><th>التحصيلات</th><th>المصروفات</th></tr></thead><tbody>${repHtml}</tbody></table><h3>تفاصيل المبيعات (${sales.length})</h3><table style="width:100%;border-collapse:collapse"><thead><tr><th>الوقت</th><th>المندوب</th><th>العميل</th><th>الكمية</th><th>السعر/كجم</th><th>الإجمالي</th><th>ملاحظات</th></tr></thead><tbody>${tableRows(sales as unknown as Array<Record<string, unknown>>, [["t",r=>esc(localTime(String(r.created_at)))],["r",r=>esc(r.rep_name)],["c",r=>esc(r.customer_name)],["q",r=>money(r.quantity)+" كجم"],["p",r=>money(r.unit_price)],["v",r=>money(r.total)],["n",r=>esc(r.notes)]], "لا توجد مبيعات خلال الفترة")}</tbody></table><h3>تفاصيل التحصيلات (${collections.length})</h3><table style="width:100%;border-collapse:collapse"><thead><tr><th>الوقت</th><th>المندوب</th><th>العميل</th><th>المبلغ</th><th>الطريقة</th><th>ملاحظات</th></tr></thead><tbody>${tableRows(collections as unknown as Array<Record<string, unknown>>, [["t",r=>esc(localTime(String(r.created_at)))],["r",r=>esc(r.rep_name)],["c",r=>esc(r.customer_name)],["v",r=>money(r.amount)],["m",r=>esc(r.method)],["n",r=>esc(r.notes)]], "لا توجد تحصيلات خلال الفترة")}</tbody></table><h3>تفاصيل المصروفات (${expenses.length})</h3><table style="width:100%;border-collapse:collapse"><thead><tr><th>الوقت</th><th>المندوب</th><th>التصنيف</th><th>البيان</th><th>المبلغ</th><th>ملاحظات</th></tr></thead><tbody>${tableRows(expenses as unknown as Array<Record<string, unknown>>, [["t",r=>esc(localTime(String(r.created_at)))],["r",r=>esc(r.rep_name)],["c",r=>esc(r.category)],["d",r=>esc(r.description)],["v",r=>money(r.amount)],["n",r=>esc(r.notes)]], "لا توجد مصروفات خلال الفترة")}</tbody></table><p style="margin-top:24px;color:#98a2b3;font-size:12px">تم إنشاء التقرير تلقائيًا من نظام CRUZ Sales.</p><style>th,td{padding:9px 7px;border-bottom:1px solid #e8ebef;text-align:right;font-size:12px}th{background:#f7f8fa}.empty{text-align:center;color:#98a2b3}</style></div></body></html>`;

    const send = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: { Authorization: `Bearer ${RESEND_API_KEY}`, "Content-Type": "application/json", "Idempotency-Key": `cruz-daily-report-${startIso}` },
      body: JSON.stringify({
        from: REPORT_FROM_EMAIL,
        to: [REPORT_TO],
        subject: `تقرير CRUZ Sales اليومي — ${end.toLocaleDateString("ar-EG", { timeZone: "Africa/Cairo" })}`,
        html,
      }),
    });
    const result = await send.json();
    if (!send.ok) return Response.json({ error: "Email provider rejected the report", details: result }, { status: 502 });
    return Response.json({ ok: true, reportTo: REPORT_TO, periodStart: startIso, periodEnd: end.toISOString(), counts: { sales: sales.length, collections: collections.length, expenses: expenses.length }, emailId: result.id });
  } catch (error) {
    console.error("Daily report failed", error);
    return Response.json({ error: error instanceof Error ? error.message : "Unknown error" }, { status: 500 });
  }
});

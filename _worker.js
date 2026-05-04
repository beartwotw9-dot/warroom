// 示範公司戰勤板 - Worker entrypoint
// 路由 /api/* 到 API handler,其他打 static ASSETS
//
// 既有資源 (工務): projects, tasks, vendors, comms, ai_tasks
// 新增資源 (營運): contracts, op_projects, op_milestones, systems
// 新增資源 (人資): hr_jobs, hr_candidates, hr_interviews
// 新增資源 (共用): cross_tasks, admin_items
//
// GET    /api/<resource>        → 列出全部
// POST   /api/<resource>        → 新增
// PUT    /api/<resource>/<id>   → 更新
// DELETE /api/<resource>/<id>   → 刪除
// POST   /api/migrate           → 執行 schema migration (key 守門)
// GET    /api/dashboard         → 全公司 KPI 彙總

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};

const MIGRATE_KEY = 'gongwu-migrate-2026';

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json', ...corsHeaders },
  });
}

const SCHEMAS = {
  // === 既有 工務 ===
  projects: {
    table: 'projects',
    fields: ['sys','cat','parent','client','name','status','notify','quote','signed','start','end_date'],
    inputMap: { end: 'end_date' },
    required: ['client', 'name'],
    defaults: { sys: '合作客戶', cat: '主案', status: '新案件' },
  },
  tasks: {
    table: 'tasks',
    fields: ['project_parent','category','task_name','status','owner','priority','due_date','done_date','description','next_action'],
    inputMap: {},
    required: ['project_parent', 'task_name'],
    defaults: { status: '進行中' },
  },
  vendors: {
    table: 'vendors',
    fields: ['client','project_parent','trade','vendor_name','visit_status','visit_date','cooperation','quote_status','evaluation','remark'],
    inputMap: {},
    required: ['trade', 'vendor_name'],
    defaults: { visit_status: '待聯繫' },
  },
  comms: {
    table: 'comms',
    fields: ['party','comm_date','method','owner','topic','consensus','followup','status'],
    inputMap: {},
    required: ['party'],
    defaults: { status: '進行中' },
  },
  ai_tasks: {
    table: 'ai_tasks',
    fields: ['task_type','task_name','owner','status','reviewer','remark'],
    inputMap: {},
    required: ['task_name'],
    defaults: { status: '進行中' },
  },
  // === 新增 營運 ===
  contracts: {
    table: 'contracts',
    fields: ['code','name','client','amount','start_date','end_date','status','owner','attachment_url','note','custom_fields'],
    inputMap: {},
    required: ['name'],
    defaults: { status: '草擬', custom_fields: '{}' },
  },
  op_projects: {
    table: 'op_projects',
    fields: ['name','contract_id','pm','start_date','end_date','progress','budget','risk_level','status','custom_fields'],
    inputMap: {},
    required: ['name'],
    defaults: { status: '規劃', risk_level: '低', progress: 0, custom_fields: '{}' },
  },
  op_milestones: {
    table: 'op_milestones',
    fields: ['project_id','title','milestone_date','status','note'],
    inputMap: {},
    required: ['title'],
    defaults: { status: '待辦' },
  },
  systems: {
    table: 'systems',
    fields: ['name','owner','version','stage','todos','last_updated','custom_fields'],
    inputMap: {},
    required: ['name'],
    defaults: { stage: '開發中', custom_fields: '{}' },
  },
  // === 新增 人資 ===
  hr_jobs: {
    table: 'hr_jobs',
    fields: ['code','title','dept','headcount','salary_min','salary_max','jd_summary','open_date','hr_owner','status','custom_fields'],
    inputMap: {},
    required: ['title'],
    defaults: { status: '招募中', headcount: 1, custom_fields: '{}' },
  },
  hr_candidates: {
    table: 'hr_candidates',
    fields: ['name','job_id','applied_at','stage','first_interview_date','first_interview_result','second_interview_date','second_interview_result','interviewers','rating','expected_start_date','note','custom_fields'],
    inputMap: {},
    required: ['name'],
    defaults: { stage: '履歷篩選', custom_fields: '{}' },
  },
  hr_interviews: {
    table: 'hr_interviews',
    fields: ['candidate_id','interview_type','scheduled_at','location','interviewers','result','note'],
    inputMap: {},
    required: [],
    defaults: { result: '待定' },
  },
  // === 新增 共用 ===
  cross_tasks: {
    table: 'cross_tasks',
    fields: ['title','from_dept','to_dept','assignee','priority','due_date','status','related_entity_type','related_entity_id','note','custom_fields'],
    inputMap: {},
    required: ['title'],
    defaults: { priority: 'P3', status: '待辦', custom_fields: '{}' },
  },
  admin_items: {
    table: 'admin_items',
    fields: ['title','category','owner','due_date','status','note','custom_fields'],
    inputMap: {},
    required: ['title'],
    defaults: { status: '待辦', custom_fields: '{}' },
  },
  meetings: {
    table: 'meetings',
    fields: ['dept','title','meeting_date','start_time','end_time','location','host','recorder','status','content_md','transcript','drive_link','custom_fields'],
    inputMap: {},
    required: ['dept','title'],
    defaults: { status: '草稿', custom_fields: '{}' },
  },
  trainings: {
    table: 'trainings',
    fields: ['title','session_no','training_date','start_time','end_time','location','instructor','attendees','drive_link','status','note','custom_fields'],
    inputMap: {},
    required: ['title'],
    defaults: { status: '已排定', custom_fields: '{}' },
  },
};

function rowToOutput(resource, row) {
  if (!row) return null;
  const out = { ...row };
  if (resource === 'projects' && 'end_date' in out) {
    out.end = out.end_date;
    delete out.end_date;
  }
  return out;
}

function extractValues(schema, input) {
  return schema.fields.map(f => {
    const inputKey = Object.keys(schema.inputMap).find(k => schema.inputMap[k] === f) || f;
    let v = input[inputKey];
    if (v === '' || v === undefined) v = null;
    return v;
  });
}

async function handleMigrate(request, env) {
  const body = await request.json();
  if (body.key !== MIGRATE_KEY) {
    return json({ error: 'forbidden' }, 403);
  }
  if (!body.sql) return json({ error: 'no sql' }, 400);
  const stmts = body.sql
    .split(/;\s*[\r\n]+/)
    .map(s => s.trim())
    .filter(s => s && !s.startsWith('--'));
  const results = [];
  for (const stmt of stmts) {
    try {
      const r = await env.DB.prepare(stmt).run();
      results.push({ ok: true, changes: r.meta?.changes ?? 0, stmt: stmt.slice(0, 60) });
    } catch (err) {
      results.push({ ok: false, err: err.message, stmt: stmt.slice(0, 200) });
    }
  }
  return json({ executed: results.length, results });
}

async function handleDashboard(env) {
  // 全公司 KPI 彙總
  const safe = async (sql) => {
    try {
      const r = await env.DB.prepare(sql).first();
      return r?.n ?? 0;
    } catch (e) {
      return 0;
    }
  };
  const [
    opProjectsActive, hrJobsOpen, gongwuActive, p1Tasks,
    contractsExpiringWeek, milestonesThisWeek, interviewsThisWeek, commsPending,
    crossTasksActive, adminItemsActive
  ] = await Promise.all([
    safe("SELECT COUNT(*) AS n FROM op_projects WHERE status='執行中'"),
    safe("SELECT COUNT(*) AS n FROM hr_jobs WHERE status='招募中'"),
    safe("SELECT COUNT(*) AS n FROM projects WHERE status NOT IN ('結案','流標','終止','已完工')"),
    safe("SELECT COUNT(*) AS n FROM tasks WHERE priority='P1' AND status<>'已完成'"),
    safe("SELECT COUNT(*) AS n FROM contracts WHERE end_date BETWEEN date('now') AND date('now','+7 day')"),
    safe("SELECT COUNT(*) AS n FROM op_milestones WHERE milestone_date BETWEEN date('now') AND date('now','+7 day') AND status<>'達成'"),
    safe("SELECT COUNT(*) AS n FROM hr_interviews WHERE date(scheduled_at) BETWEEN date('now') AND date('now','+7 day')"),
    safe("SELECT COUNT(*) AS n FROM comms WHERE status='進行中'"),
    safe("SELECT COUNT(*) AS n FROM cross_tasks WHERE status IN ('待辦','進行中')"),
    safe("SELECT COUNT(*) AS n FROM admin_items WHERE status IN ('待辦','處理中')"),
  ]);
  // 招募漏斗
  const funnelRes = await (async () => {
    try {
      const r = await env.DB.prepare(
        "SELECT stage, COUNT(*) AS n FROM hr_candidates GROUP BY stage"
      ).all();
      const m = {};
      (r.results || []).forEach(row => { m[row.stage] = row.n; });
      return m;
    } catch (e) { return {}; }
  })();

  return json({
    kpi: {
      op_projects_active: opProjectsActive,
      hr_jobs_open: hrJobsOpen,
      gongwu_active: gongwuActive,
      p1_tasks: p1Tasks,
      contracts_expiring_week: contractsExpiringWeek,
      milestones_this_week: milestonesThisWeek,
      interviews_this_week: interviewsThisWeek,
      comms_pending: commsPending,
      cross_tasks_active: crossTasksActive,
      admin_items_active: adminItemsActive,
    },
    hr_funnel: funnelRes,
    timestamp: Date.now(),
  });
}

// =================== Odoo 整合 ===================
async function odooGetConfig(env) {
  try {
    const r = await env.DB.prepare("SELECT value FROM app_settings WHERE key='odoo'").first();
    if (!r) return null;
    return JSON.parse(r.value);
  } catch (e) { return null; }
}
async function odooSetConfig(env, cfg) {
  await env.DB.prepare(
    "INSERT INTO app_settings (key, value, updated_at) VALUES ('odoo', ?, CURRENT_TIMESTAMP) ON CONFLICT(key) DO UPDATE SET value=excluded.value, updated_at=CURRENT_TIMESTAMP"
  ).bind(JSON.stringify(cfg)).run();
}
async function odooClearConfig(env) {
  await env.DB.prepare("DELETE FROM app_settings WHERE key='odoo'").run();
}
async function odooAuth(cfg) {
  const r = await fetch(cfg.url + '/jsonrpc', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      jsonrpc: '2.0', method: 'call',
      params: { service: 'common', method: 'authenticate',
        args: [cfg.db, cfg.login, cfg.api_key, {}] }
    })
  });
  const j = await r.json();
  if (j.error) throw new Error('Odoo auth: ' + (j.error.data?.message || j.error.message));
  if (!j.result) throw new Error('認證失敗 — 檢查 DB / Login / API Key');
  return j.result;
}
async function odooCall(cfg, uid, model, methodName, args = [], kwargs = {}) {
  const r = await fetch(cfg.url + '/jsonrpc', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      jsonrpc: '2.0', method: 'call',
      params: { service: 'object', method: 'execute_kw',
        args: [cfg.db, uid, cfg.api_key, model, methodName, args, kwargs] }
    })
  });
  const j = await r.json();
  if (j.error) throw new Error(j.error.data?.message || j.error.message);
  return j.result;
}

async function handleOdooConfig(request, env) {
  if (request.method === 'GET') {
    const cfg = await odooGetConfig(env);
    if (!cfg) return json({ configured: false });
    // 不外露 api_key
    return json({ configured: true, url: cfg.url, db: cfg.db, login: cfg.login, has_key: !!cfg.api_key, uid: cfg.uid || null });
  }
  if (request.method === 'POST') {
    const body = await request.json();
    const { url, db, login, api_key } = body;
    if (!url || !db || !login || !api_key) return json({ error: '四個欄位都要填' }, 400);
    const cfg = { url: url.replace(/\/$/, ''), db, login, api_key };
    try {
      const uid = await odooAuth(cfg);
      cfg.uid = uid;
      await odooSetConfig(env, cfg);
      return json({ ok: true, uid });
    } catch (e) {
      return json({ error: e.message }, 400);
    }
  }
  if (request.method === 'DELETE') {
    await odooClearConfig(env);
    return json({ ok: true });
  }
  return json({ error: 'method not allowed' }, 405);
}

async function handleOdooStats(env) {
  const cfg = await odooGetConfig(env);
  if (!cfg) return json({ error: '尚未設定' }, 404);
  try {
    const uid = cfg.uid || await odooAuth(cfg);
    const queries = [
      ['customers', 'res.partner', [['customer_rank', '>', 0]]],
      ['suppliers', 'res.partner', [['supplier_rank', '>', 0]]],
      ['employees', 'hr.employee', []],
      ['quotes', 'sale.order', [['state', 'in', ['draft', 'sent']]]],
      ['orders', 'sale.order', [['state', 'in', ['sale', 'done']]]],
      ['purchases', 'purchase.order', [['state', 'in', ['draft', 'sent', 'to approve', 'purchase', 'done']]]],
      ['invoices', 'account.move', [['state', '=', 'posted'], ['move_type', '=', 'out_invoice']]],
      ['products', 'product.product', []],
    ];
    const stats = {};
    await Promise.all(queries.map(async ([key, model, domain]) => {
      try { stats[key] = await odooCall(cfg, uid, model, 'search_count', [domain]); }
      catch (e) { stats[key] = null; }
    }));
    return json({ ok: true, stats, login: cfg.login, db: cfg.db, ts: Date.now() });
  } catch (e) {
    return json({ error: e.message }, 500);
  }
}

async function handleOdooWarroom(env) {
  const cfg = await odooGetConfig(env);
  if (!cfg) return json({ error: '尚未設定' }, 404);
  try {
    const uid = cfg.uid || await odooAuth(cfg);
    const safe = async (model, method, args, kwargs) => {
      try { return await odooCall(cfg, uid, model, method, args || [], kwargs || {}); }
      catch (e) { return { __err: e.message }; }
    };
    // 月初 / 7 天後
    const today = new Date();
    const monthStart = today.toISOString().slice(0, 8) + '01';
    const sevenDays = new Date(today.getTime() + 7 * 86400000).toISOString().slice(0, 10);
    const todayStr = today.toISOString().slice(0, 10);

    const [
      projects, projectTasks,
      recentSales, recentPurchases, recentInvoices,
      monthSalesRaw, monthPurchasesRaw,
      dueQuotes, openInvoices
    ] = await Promise.all([
      safe('project.project', 'search_read', [[]], { fields: ['name', 'partner_id', 'user_id', 'task_count', 'date_start', 'date'], limit: 30, order: 'id desc' }),
      safe('project.task', 'read_group', [[], ['stage_id'], ['project_id', 'stage_id']], { lazy: false }),
      safe('sale.order', 'search_read', [[]], { fields: ['name', 'partner_id', 'date_order', 'amount_total', 'state'], limit: 8, order: 'date_order desc' }),
      safe('purchase.order', 'search_read', [[]], { fields: ['name', 'partner_id', 'date_order', 'amount_total', 'state'], limit: 8, order: 'date_order desc' }),
      safe('account.move', 'search_read', [[['move_type', '=', 'out_invoice']]], { fields: ['name', 'partner_id', 'invoice_date', 'amount_total', 'state', 'amount_residual'], limit: 8, order: 'invoice_date desc' }),
      safe('sale.order', 'read_group', [[['date_order', '>=', monthStart], ['state', 'in', ['sale', 'done']]], ['amount_total:sum'], []], {}),
      safe('purchase.order', 'read_group', [[['date_order', '>=', monthStart], ['state', 'in', ['purchase', 'done']]], ['amount_total:sum'], []], {}),
      safe('sale.order', 'search_read', [[['state', 'in', ['draft', 'sent']], ['validity_date', '>=', todayStr], ['validity_date', '<=', sevenDays]]], { fields: ['name', 'partner_id', 'validity_date', 'amount_total'], limit: 10, order: 'validity_date asc' }),
      safe('account.move', 'search_read', [[['state', '=', 'posted'], ['payment_state', 'in', ['not_paid', 'partial', 'in_payment']], ['move_type', '=', 'out_invoice']]], { fields: ['name', 'partner_id', 'invoice_date_due', 'amount_residual'], limit: 10, order: 'invoice_date_due asc' }),
    ]);
    const sumOf = (raw) => Array.isArray(raw) && raw[0]?.amount_total ? raw[0].amount_total : 0;

    return json({
      ok: true,
      data: {
        projects: Array.isArray(projects) ? projects : [],
        projectTasks: Array.isArray(projectTasks) ? projectTasks : [],
        recentSales: Array.isArray(recentSales) ? recentSales : [],
        recentPurchases: Array.isArray(recentPurchases) ? recentPurchases : [],
        recentInvoices: Array.isArray(recentInvoices) ? recentInvoices : [],
        monthSales: sumOf(monthSalesRaw),
        monthPurchases: sumOf(monthPurchasesRaw),
        dueQuotes: Array.isArray(dueQuotes) ? dueQuotes : [],
        openInvoices: Array.isArray(openInvoices) ? openInvoices : [],
        ar_total: Array.isArray(openInvoices) ? openInvoices.reduce((s, i) => s + (i.amount_residual || 0), 0) : 0,
      },
      ts: Date.now()
    });
  } catch (e) {
    return json({ error: e.message }, 500);
  }
}

async function handleOdooList(request, env, model) {
  const cfg = await odooGetConfig(env);
  if (!cfg) return json({ error: '尚未設定' }, 404);
  const url = new URL(request.url);
  const limit = parseInt(url.searchParams.get('limit') || '20');
  const fieldsParam = url.searchParams.get('fields');
  const order = url.searchParams.get('order') || 'id desc';
  let fields;
  if (fieldsParam) fields = fieldsParam.split(',');
  else {
    // 各 model 預設欄位
    const dft = {
      'res.partner': ['name', 'email', 'phone', 'city', 'customer_rank', 'supplier_rank'],
      'hr.employee': ['name', 'work_email', 'job_title', 'department_id'],
      'sale.order': ['name', 'partner_id', 'date_order', 'amount_total', 'state'],
      'purchase.order': ['name', 'partner_id', 'date_order', 'amount_total', 'state'],
      'account.move': ['name', 'partner_id', 'invoice_date', 'amount_total', 'state'],
      'product.product': ['name', 'default_code', 'list_price', 'qty_available'],
    };
    fields = dft[model] || ['name'];
  }
  try {
    const uid = cfg.uid || await odooAuth(cfg);
    const items = await odooCall(cfg, uid, model, 'search_read', [[]], { fields, limit, order });
    return json({ ok: true, items, model, count: items.length });
  } catch (e) {
    return json({ error: e.message }, 500);
  }
}

// ============== 會議記錄 AI 整理 ==============
const MEETING_TEMPLATE = `# 會議記錄
## 會議基本資訊
| 項目 | 內容 |
|------|------|
| 會議名稱 |  |
| 日期時間 | YYYY/MM/DD　HH:MM – HH:MM |
| 會議地點 |  |
| 主持人 |  |
| 記錄人 |  |
## 出席人員
- 出席:
- 列席:
- 請假:
## 會議目的
> 簡述本次會議要達成的目標或解決的問題。
---
## 一、討論議題
### 議題 1:
**背景說明**
-
**討論重點**
-
**結論/共識**
-
---
### 議題 2:
**背景說明**
-
**討論重點**
-
**結論/共識**
-
---
## 二、決議事項
| # | 決議內容 | 負責人 | 截止日期 |
|---|---------|-------|---------|
| 1 |  |  |  |
| 2 |  |  |  |
| 3 |  |  |  |
## 三、待辦事項(Action Items)
- [ ] 事項描述 — @負責人 — 截止日 YYYY/MM/DD
- [ ] 事項描述 — @負責人 — 截止日 YYYY/MM/DD
## 四、待追蹤/未解決議題
-
## 五、下次會議
| 項目 | 內容 |
|------|------|
| 預定日期 |  |
| 預定地點 |  |
| 預定議題 |  |`;

async function handleMeetingGenerate(request, env) {
  if (!env.AI) {
    return json({ error: 'Workers AI 未啟用,請在 Cloudflare 控制台 → Workers AI 開啟,並 redeploy' }, 400);
  }
  const body = await request.json();
  const { transcript, title, meeting_date, dept } = body;
  if (!transcript || transcript.trim().length < 20) {
    return json({ error: '逐字稿太短' }, 400);
  }
  // 截斷過長 (Workers AI 上下文約 4-8K tokens 視 model 而定)
  const truncated = transcript.length > 12000 ? transcript.slice(0, 12000) + '\n...(已截斷)' : transcript;
  const messages = [
    { role: 'system', content: '你是會議記錄整理助手。請依使用者提供的會議模板與逐字稿,輸出完整、條理清晰的繁體中文 markdown 會議記錄。空欄位請從逐字稿合理推斷,不要編造未提及的資訊。直接輸出 markdown,不要加任何前後說明文字。' },
    { role: 'user', content: `會議名稱: ${title||'未命名'}\n會議日期: ${meeting_date||'未提供'}\n部門: ${dept||'未提供'}\n\n=== 模板 ===\n${MEETING_TEMPLATE}\n\n=== 逐字稿 ===\n${truncated}` }
  ];
  try {
    const resp = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages,
      max_tokens: 4096,
      temperature: 0.3,
    });
    let content = resp.response || resp.result?.response || '';
    // 移除可能的 markdown code fence
    content = content.replace(/^```(?:markdown|md)?\s*/i, '').replace(/```\s*$/i, '').trim();
    return json({ ok: true, content, model: '@cf/meta/llama-3.3-70b-instruct-fp8-fast' });
  } catch (e) {
    // 嘗試備用模型
    try {
      const resp2 = await env.AI.run('@cf/meta/llama-3.1-8b-instruct', {
        messages, max_tokens: 4096, temperature: 0.3,
      });
      let content = resp2.response || '';
      content = content.replace(/^```(?:markdown|md)?\s*/i, '').replace(/```\s*$/i, '').trim();
      return json({ ok: true, content, model: '@cf/meta/llama-3.1-8b-instruct', note: '主模型失敗,改用備用' });
    } catch (e2) {
      return json({ error: e.message + ' / fallback: ' + e2.message }, 500);
    }
  }
}

async function handleApi(request, env) {
  const url = new URL(request.url);
  const method = request.method;

  if (method === 'OPTIONS') {
    return new Response(null, { headers: corsHeaders });
  }

  // 特殊路由
  if (url.pathname === '/api/migrate' && method === 'POST') {
    return handleMigrate(request, env);
  }
  if (url.pathname === '/api/dashboard' && method === 'GET') {
    return handleDashboard(env);
  }
  if (url.pathname === '/api/meetings/generate' && method === 'POST') {
    return handleMeetingGenerate(request, env);
  }
  // Odoo 路由
  if (url.pathname === '/api/odoo/config') {
    return handleOdooConfig(request, env);
  }
  // 通用 app_settings: GET/PUT/DELETE /api/settings/:key
  if (url.pathname.startsWith('/api/settings/')) {
    const key = url.pathname.replace('/api/settings/', '');
    if (!key) return json({ error: 'no key' }, 400);
    if (method === 'GET') {
      const r = await env.DB.prepare("SELECT value FROM app_settings WHERE key=?").bind(key).first();
      return json({ key, value: r ? r.value : null });
    }
    if (method === 'PUT' || method === 'POST') {
      const body = await request.json();
      const v = body.value == null ? '' : String(body.value);
      await env.DB.prepare(
        "INSERT INTO app_settings (key, value, updated_at) VALUES (?, ?, CURRENT_TIMESTAMP) ON CONFLICT(key) DO UPDATE SET value=excluded.value, updated_at=CURRENT_TIMESTAMP"
      ).bind(key, v).run();
      return json({ ok: true, key, value: v });
    }
    if (method === 'DELETE') {
      await env.DB.prepare("DELETE FROM app_settings WHERE key=?").bind(key).run();
      return json({ ok: true });
    }
    return json({ error: 'method not allowed' }, 405);
  }
  if (url.pathname === '/api/odoo/stats' && method === 'GET') {
    return handleOdooStats(env);
  }
  if (url.pathname === '/api/odoo/warroom' && method === 'GET') {
    return handleOdooWarroom(env);
  }
  if (url.pathname.startsWith('/api/odoo/list/') && method === 'GET') {
    const model = url.pathname.replace('/api/odoo/list/', '');
    return handleOdooList(request, env, model);
  }

  // /api/projects/123 → ['api', 'projects', '123']
  const pathParts = url.pathname.split('/').filter(Boolean);
  const resource = pathParts[1];
  const idStr = pathParts[2];
  const id = idStr ? parseInt(idStr, 10) : null;

  const schema = SCHEMAS[resource];
  if (!schema) {
    return json({ error: '未知的資源:' + resource }, 404);
  }
  const table = schema.table;

  try {
    if (method === 'GET' && !id) {
      const result = await env.DB.prepare(
        `SELECT * FROM ${table} ORDER BY id ASC`
      ).all();
      return json(result.results.map(r => rowToOutput(resource, r)));
    }

    if (method === 'POST' && !id) {
      const input = await request.json();
      for (const [k, v] of Object.entries(schema.defaults)) {
        if (input[k] === undefined || input[k] === null || input[k] === '') input[k] = v;
      }
      for (const f of schema.required) {
        const inputKey = Object.keys(schema.inputMap).find(k => schema.inputMap[k] === f) || f;
        if (!input[inputKey] && !input[f]) {
          return json({ error: `缺少必填欄位:${f}` }, 400);
        }
      }
      const values = extractValues(schema, input);
      const placeholders = schema.fields.map(() => '?').join(', ');
      const result = await env.DB.prepare(
        `INSERT INTO ${table} (${schema.fields.join(', ')}) VALUES (${placeholders})`
      ).bind(...values).run();
      const created = await env.DB.prepare(`SELECT * FROM ${table} WHERE id = ?`)
        .bind(result.meta.last_row_id).first();
      return json(rowToOutput(resource, created), 201);
    }

    if (method === 'PUT' && id) {
      const input = await request.json();
      const values = extractValues(schema, input);
      const setClause = schema.fields.map(f => `${f} = ?`).join(', ');
      await env.DB.prepare(
        `UPDATE ${table} SET ${setClause}, updated_at = CURRENT_TIMESTAMP WHERE id = ?`
      ).bind(...values, id).run();
      const updated = await env.DB.prepare(`SELECT * FROM ${table} WHERE id = ?`)
        .bind(id).first();
      if (!updated) return json({ error: '找不到該筆資料' }, 404);
      return json(rowToOutput(resource, updated));
    }

    if (method === 'DELETE' && id) {
      const result = await env.DB.prepare(`DELETE FROM ${table} WHERE id = ?`).bind(id).run();
      if (result.meta.changes === 0) return json({ error: '找不到該筆資料' }, 404);
      return json({ ok: true });
    }

    return json({ error: '不支援的請求' }, 405);
  } catch (err) {
    return json({ error: err.message || 'Server error' }, 500);
  }
}

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    if (url.pathname.startsWith('/api/')) {
      return handleApi(request, env);
    }
    return env.ASSETS.fetch(request);
  }
};

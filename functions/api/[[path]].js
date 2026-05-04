// Cloudflare Pages Function - /api/[資源]/[id]
// 支援 5 種資源:projects, tasks, vendors, comms, ai_tasks
//
// GET    /api/projects        → 列出全部
// POST   /api/projects        → 新增
// PUT    /api/projects/123    → 更新
// DELETE /api/projects/123    → 刪除

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json', ...corsHeaders },
  });
}

// 各資源的欄位定義 (寫入時用)
const SCHEMAS = {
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
};

// 把 DB row 轉成前端用的 JSON (處理欄位別名)
function rowToOutput(resource, row) {
  if (!row) return null;
  const out = { ...row };
  if (resource === 'projects' && 'end_date' in out) {
    out.end = out.end_date;
    delete out.end_date;
  }
  return out;
}

// 從輸入物件抽取對應欄位的值
function extractValues(schema, input) {
  return schema.fields.map(f => {
    // 反向映射:輸入用的 key -> DB 欄位名
    const inputKey = Object.keys(schema.inputMap).find(k => schema.inputMap[k] === f) || f;
    let v = input[inputKey];
    if (v === '' || v === undefined) v = null;
    return v;
  });
}

export async function onRequest(context) {
  const { request, env } = context;
  const url = new URL(request.url);
  const method = request.method;

  if (method === 'OPTIONS') {
    return new Response(null, { headers: corsHeaders });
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
      // 補預設值
      for (const [k, v] of Object.entries(schema.defaults)) {
        if (!input[k]) input[k] = v;
      }
      // 必填檢查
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

-- ============================================
-- 工務專案管理系統 - Demo 資料庫結構
-- 安全版示範資料: 全部為虛構內容
-- ============================================

CREATE TABLE IF NOT EXISTS projects (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  sys TEXT NOT NULL,
  cat TEXT NOT NULL,
  parent TEXT,
  client TEXT NOT NULL,
  name TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT '新案件',
  notify TEXT,
  quote TEXT,
  signed TEXT,
  start TEXT,
  end_date TEXT,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_projects_sys ON projects(sys);
CREATE INDEX IF NOT EXISTS idx_projects_parent ON projects(parent);

CREATE TABLE IF NOT EXISTS tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  project_parent TEXT NOT NULL,
  category TEXT,
  task_name TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT '進行中',
  owner TEXT,
  priority TEXT,
  due_date TEXT,
  done_date TEXT,
  description TEXT,
  next_action TEXT,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_tasks_parent ON tasks(project_parent);

CREATE TABLE IF NOT EXISTS vendors (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  client TEXT,
  project_parent TEXT,
  trade TEXT NOT NULL,
  vendor_name TEXT NOT NULL,
  visit_status TEXT,
  visit_date TEXT,
  cooperation TEXT,
  quote_status TEXT,
  evaluation TEXT,
  remark TEXT,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_vendors_parent ON vendors(project_parent);

CREATE TABLE IF NOT EXISTS comms (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  party TEXT NOT NULL,
  comm_date TEXT,
  method TEXT,
  owner TEXT,
  topic TEXT,
  consensus TEXT,
  followup TEXT,
  status TEXT,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS ai_tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  task_type TEXT NOT NULL,
  task_name TEXT NOT NULL,
  owner TEXT,
  status TEXT,
  reviewer TEXT,
  remark TEXT,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO projects (id, sys, cat, parent, client, name, status, notify, quote, signed, start, end_date) VALUES
(1, '核心客戶', '主案', 'A 棟 3 樓', '北辰醫療', 'A 棟 3 樓門診區整修工程', '已報價', '2026-04-02', '2026-04-08', NULL, '2026-04-15', NULL),
(2, '核心客戶', '追加', 'A 棟 3 樓', '北辰醫療', '天花板補強追加案', '已簽回', NULL, '2026-04-09', '2026-04-11', NULL, NULL),
(3, '核心客戶', '主案', 'B 棟 6 樓', '北辰婦幼', '病房消防改善工程', '待報價', '2026-04-10', NULL, NULL, NULL, NULL),
(4, '合作客戶', '主案', '河岸商場', '河岸開發', '商場消防圖面規劃', '已簽回', NULL, '2026-03-20', '2026-03-28', NULL, NULL),
(5, '合作客戶', '主案', '星港總部', '星港能源', '辦公室消防改修', '施工中', NULL, '2026-03-15', '2026-03-22', '2026-04-01', NULL),
(6, '合作客戶', '主案', '湖景館', '湖景物業', '年度消防檢修申報', '已報價', NULL, '2026-04-01', NULL, NULL, NULL),
(7, '核心客戶', '主案', '總院 1-2 樓', '北辰醫療', '灑水頭更新工程', '待報價', NULL, NULL, NULL, NULL, NULL),
(8, '合作客戶', '主案', '行政中心', '城南建設', '防火區劃改善案', '新案件', NULL, NULL, NULL, NULL, NULL);

INSERT INTO tasks (project_parent, category, task_name, status, owner, priority, due_date, done_date, description, next_action) VALUES
('星港總部', '消防工程', '確認施工進場窗口', '進行中', '安琪', 'P1', '2026-05-06', NULL, '需與客戶確認夜間施工時段與電梯管制。', '安琪整理 2 個可行時段回覆客戶'),
('星港總部', '消防工程', '主幹管保護方案', '進行中', '承宇', 'P1', '2026-05-08', NULL, '先完成示意方案，再交主管審核。', '承宇提出初版保護方案'),
('A 棟 3 樓', '裝修工程', '確認追加項目數量', '已完成', '若彤', 'P2', '2026-05-01', '2026-05-01', '現場數量已與工班核對完成。', NULL),
('總院 1-2 樓', '採購', '邀請 3 家廠商場勘', '進行中', '子謙', 'P2', '2026-05-09', NULL, '至少完成 3 家廠商現場說明與需求同步。', '子謙發送場勘邀請'),
('B 棟 6 樓', '設計規劃', '整理報價前置資料', '進行中', '映彤', 'P2', '2026-05-10', NULL, '圖面、數量與風險點尚待彙整。', '映彤完成報價需求清單'),
('行政中心', '專案啟動', '建立專案群組', '待辦', '成安', 'P3', '2026-05-12', NULL, '專案啟動前先建立共用討論群組。', '成安建立群組並拉相關成員');

INSERT INTO vendors (client, project_parent, trade, vendor_name, visit_status, visit_date, cooperation, quote_status, evaluation, remark) VALUES
('北辰醫療', '總院 1-2 樓', '灑水頭', '穩固機電', '已場勘', '2026-05-01', '可配合', '待報價', '優先', '回覆速度快'),
('北辰醫療', '總院 1-2 樓', '灑水頭', '晨光消防', '已場勘', '2026-05-02', '可配合', '待報價', '觀察', '需補第二次說明'),
('星港能源', '星港總部', '統包', '宏川工程', '已報價', '2026-04-28', '可配合', '已報價', '優先', '排程彈性高'),
('北辰醫療', 'A 棟 3 樓', '輕隔間', '景禾室裝', '已場勘', '2026-04-26', '可配合', '待報價', '次優', '單價合理'),
('河岸開發', '河岸商場', '消防圖面', '雲拓顧問', '待聯繫', NULL, NULL, NULL, '觀察', '示範資料');

INSERT INTO comms (party, comm_date, method, owner, topic, consensus, followup, status) VALUES
('客戶窗口(王小姐)', '2026-05-02', '電話', '安琪', '進場時段與現場管制', '先以夜間施工為優先方案', '整理施工需求並於 5/06 前回覆', '進行中'),
('設計顧問(林先生)', '2026-05-01', '會議', '映彤', '圖面版本確認', '目前以 v3 為報價基準', '待補充設備清單', '待追蹤'),
('供應商(陳先生)', '2026-04-30', '訊息', '子謙', '第二次場勘時間', '下週安排二次現勘', '待對方回覆可行時段', '進行中');

INSERT INTO ai_tasks (task_type, task_name, owner, status, reviewer, remark) VALUES
('對外文案撰寫', '施工排程說明文案', '安琪', '待審核', '主管', '先整理成客戶版說明信'),
('方案生成', '主幹管保護示意草案', '承宇', '進行中', '主管', '先出 2 版示意圖與風險比較'),
('會議整理', '05/01 專案啟動會議整理', '若彤', '已完成', '主管', '已轉成任務清單與待辦事項');


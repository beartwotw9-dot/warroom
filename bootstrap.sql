-- Demo bootstrap for gongwu-progress-safe
-- Safe, shareable seed data only. All names, companies, and links are fictitious.

-- Base tables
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

-- Stage 2 tables
CREATE TABLE IF NOT EXISTS contracts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  code TEXT,
  name TEXT NOT NULL,
  client TEXT,
  amount REAL DEFAULT 0,
  start_date TEXT,
  end_date TEXT,
  status TEXT DEFAULT '草擬',
  owner TEXT,
  attachment_url TEXT,
  note TEXT,
  custom_fields TEXT DEFAULT '{}',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS op_projects (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  contract_id INTEGER,
  pm TEXT,
  start_date TEXT,
  end_date TEXT,
  progress INTEGER DEFAULT 0,
  budget REAL,
  risk_level TEXT DEFAULT '低',
  status TEXT DEFAULT '規劃',
  custom_fields TEXT DEFAULT '{}',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS op_milestones (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  project_id INTEGER,
  title TEXT NOT NULL,
  milestone_date TEXT,
  status TEXT DEFAULT '待辦',
  note TEXT,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS systems (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  owner TEXT,
  version TEXT,
  stage TEXT DEFAULT '開發中',
  todos TEXT,
  last_updated TEXT,
  custom_fields TEXT DEFAULT '{}',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS hr_jobs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  code TEXT,
  title TEXT NOT NULL,
  dept TEXT,
  headcount INTEGER DEFAULT 1,
  salary_min INTEGER,
  salary_max INTEGER,
  jd_summary TEXT,
  open_date TEXT,
  hr_owner TEXT,
  status TEXT DEFAULT '招募中',
  custom_fields TEXT DEFAULT '{}',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS hr_candidates (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  job_id INTEGER,
  applied_at TEXT,
  stage TEXT DEFAULT '履歷篩選',
  first_interview_date TEXT,
  first_interview_result TEXT,
  second_interview_date TEXT,
  second_interview_result TEXT,
  interviewers TEXT,
  rating TEXT,
  expected_start_date TEXT,
  note TEXT,
  custom_fields TEXT DEFAULT '{}',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS hr_interviews (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  candidate_id INTEGER,
  interview_type TEXT,
  scheduled_at TEXT,
  location TEXT,
  interviewers TEXT,
  result TEXT DEFAULT '待定',
  note TEXT,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS cross_tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  from_dept TEXT,
  to_dept TEXT,
  assignee TEXT,
  priority TEXT DEFAULT 'P3',
  due_date TEXT,
  status TEXT DEFAULT '待辦',
  related_entity_type TEXT,
  related_entity_id INTEGER,
  note TEXT,
  custom_fields TEXT DEFAULT '{}',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS admin_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  category TEXT,
  owner TEXT,
  due_date TEXT,
  status TEXT DEFAULT '待辦',
  note TEXT,
  custom_fields TEXT DEFAULT '{}',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS app_settings (
  key TEXT PRIMARY KEY,
  value TEXT,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS meetings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  dept TEXT NOT NULL,
  title TEXT NOT NULL,
  meeting_date TEXT,
  start_time TEXT,
  end_time TEXT,
  location TEXT,
  host TEXT,
  recorder TEXT,
  status TEXT DEFAULT '草稿',
  content_md TEXT,
  transcript TEXT,
  drive_link TEXT,
  custom_fields TEXT DEFAULT '{}',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_meetings_dept_date ON meetings(dept, meeting_date DESC);

CREATE TABLE IF NOT EXISTS trainings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  session_no TEXT,
  training_date TEXT,
  start_time TEXT,
  end_time TEXT,
  location TEXT,
  instructor TEXT,
  attendees TEXT,
  drive_link TEXT,
  status TEXT DEFAULT '已排定',
  note TEXT,
  custom_fields TEXT DEFAULT '{}',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_trainings_date ON trainings(training_date DESC);

-- Clear demo data for idempotent bootstrap
DELETE FROM projects;
DELETE FROM tasks;
DELETE FROM vendors;
DELETE FROM comms;
DELETE FROM ai_tasks;
DELETE FROM contracts;
DELETE FROM op_projects;
DELETE FROM op_milestones;
DELETE FROM systems;
DELETE FROM hr_jobs;
DELETE FROM hr_candidates;
DELETE FROM hr_interviews;
DELETE FROM cross_tasks;
DELETE FROM admin_items;
DELETE FROM meetings;
DELETE FROM trainings;
DELETE FROM app_settings;

-- Seed data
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

INSERT INTO contracts (id, code, name, client, amount, start_date, end_date, status, owner, attachment_url, note, custom_fields) VALUES
(1, 'CT-001', '北辰醫療年度維護合約', '北辰醫療', 1200000, '2026-01-01', '2026-05-09', '執行中', '映彤', 'https://example.com/demo/contract-001', '接近到期，用於首頁提醒示範。', '{}'),
(2, 'CT-002', '星港總部改修專案合約', '星港能源', 860000, '2026-03-15', '2026-06-15', '執行中', '承宇', 'https://example.com/demo/contract-002', '施工中。', '{}'),
(3, 'CT-003', '河岸商場圖面顧問合約', '河岸開發', 320000, '2026-03-01', '2026-05-20', '草擬', '成安', 'https://example.com/demo/contract-003', '待確認最終範圍。', '{}');

INSERT INTO op_projects (id, name, contract_id, pm, start_date, end_date, progress, budget, risk_level, status, custom_fields) VALUES
(1, '北辰醫療維護案', 1, '映彤', '2026-01-05', '2026-05-09', 82, 1200000, '中', '執行中', '{}'),
(2, '星港總部消防改修', 2, '承宇', '2026-04-01', '2026-06-15', 47, 860000, '中', '執行中', '{}'),
(3, '河岸商場圖面整合', 3, '成安', '2026-04-10', '2026-05-20', 28, 320000, '低', '規劃', '{}');

INSERT INTO op_milestones (project_id, title, milestone_date, status, note) VALUES
(1, '完成維護合約續約確認', '2026-05-08', '待辦', '需在到期前完成續約確認。'),
(2, '完成第二階段現場驗收', '2026-05-10', '待辦', '驗收後才能進下一階段。'),
(3, '提交第一版圖面', '2026-05-12', '待辦', '交付客戶審閱。');

INSERT INTO systems (name, owner, version, stage, todos, last_updated, custom_fields) VALUES
('戰勤板前台', '子謙', 'v1.2.0', '開發中', '優化行事曆整合與匯出功能', '2026-05-03', '{}'),
('教育訓練流程', '若彤', 'v0.8.0', '測試中', '補齊季度課表與教材索引', '2026-05-02', '{}');

INSERT INTO hr_jobs (id, code, title, dept, headcount, salary_min, salary_max, jd_summary, open_date, hr_owner, status, custom_fields) VALUES
(1, 'HR-001', '工務專員', '工務', 1, 38000, 48000, '具現場協調或工程管理經驗，熟悉圖面判讀與進度追蹤。', '2026-05-01', '林安琪', '招募中', '{}'),
(2, 'HR-002', '營運專員', '營運', 1, 36000, 46000, '協助採購、行政與流程優化，能跨部門協作。', '2026-05-02', '周映彤', '招募中', '{}'),
(3, 'HR-003', '人資助理', '人資', 1, 34000, 42000, '負責招募協作、面試安排與資料整理。', '2026-05-03', '陳若彤', '招募中', '{}');

INSERT INTO hr_candidates (id, name, job_id, applied_at, stage, first_interview_date, first_interview_result, second_interview_date, second_interview_result, interviewers, rating, expected_start_date, note, custom_fields) VALUES
(1, '吳沛恩', 1, '2026-04-28', '初試', '2026-05-05 10:00', '待定', NULL, NULL, '林安琪', 'A', '2026-05-20', '待安排線上初試。', '{"position":"工務專員","employment":"正職","location":"中部","channel":"求職平台 A","folder":"demo-candidate-001","drive_link":"https://example.com/demo/candidate-001"}'),
(2, '張承宇', 1, '2026-04-29', '履歷篩選', NULL, NULL, NULL, NULL, '林安琪', 'A-', NULL, '已完成履歷初篩。', '{"position":"工務專員","employment":"正職","location":"中部","channel":"求職平台 B","folder":"demo-candidate-002","drive_link":"https://example.com/demo/candidate-002"}'),
(3, '李映彤', 2, '2026-05-01', '複試', '2026-05-03 14:00', '通過', '2026-05-07 15:00', '待定', '周映彤', 'A', '2026-05-18', '已完成線上面談。', '{"position":"營運專員","employment":"正職","location":"台北","channel":"內推","folder":"demo-candidate-003","drive_link":"https://example.com/demo/candidate-003"}'),
(4, '林子謙', 2, '2026-05-01', '初試', '2026-05-06 16:00', '待定', NULL, NULL, '周映彤', 'B+', NULL, '正在安排實體面談時段。', '{"position":"營運專員","employment":"正職","location":"台北","channel":"求職平台 A","folder":"demo-candidate-004","drive_link":"https://example.com/demo/candidate-004"}'),
(5, '陳安琪', 3, '2026-05-03', '錄取', '2026-05-04 11:00', '通過', '2026-05-05 13:30', '通過', '陳若彤', 'A', '2026-05-12', '已完成最終確認。', '{"position":"人資助理","employment":"正職","location":"台北","channel":"求職平台 C","folder":"demo-candidate-005","drive_link":"https://example.com/demo/candidate-005"}'),
(6, '周成安', 3, '2026-05-02', '婉拒', '2026-05-04 15:30', '未通過', NULL, NULL, '陳若彤', 'B', NULL, '面談後確認職務方向不一致。', '{"position":"人資助理","employment":"正職","location":"台北","channel":"求職平台 B","folder":"demo-candidate-006","drive_link":"https://example.com/demo/candidate-006"}');

INSERT INTO hr_interviews (candidate_id, interview_type, scheduled_at, location, interviewers, result, note) VALUES
(1, '線上初試', '2026-05-05 10:00', 'Google Meet', '林安琪', '待定', '示範用面談行程'),
(3, '實體複試', '2026-05-07 15:00', '台北辦公室', '周映彤, 成安', '待定', '複試示範資料'),
(4, '線上初試', '2026-05-06 16:00', 'Google Meet', '周映彤', '待定', '待確認是否進複試');

INSERT INTO cross_tasks (title, from_dept, to_dept, assignee, priority, due_date, status, related_entity_type, related_entity_id, note, custom_fields) VALUES
('更新招募模板與 JD 說明', '人資', '人資', '林安琪', 'P2', '2026-05-12', '進行中', NULL, NULL, '整理三個職系共用模板，統一文案風格。', '{}'),
('建立教育訓練季度規劃', '人資', '人資', '陳若彤', 'P2', '2026-05-16', '待辦', NULL, NULL, '先列出每月主題與負責窗口。', '{}'),
('彙整工務部門面試評估表', '人資', '工務', '周映彤', 'P2', '2026-05-09', '進行中', 'hr_jobs', 1, '與用人主管同步評估欄位。', '{}'),
('建立示範版新人報到清單', '人資', '營運', '林安琪', 'P3', '2026-05-20', '待辦', NULL, NULL, '作為 demo 資料使用。', '{}');

INSERT INTO admin_items (title, category, owner, due_date, status, note, custom_fields) VALUES
('整理共用範本資料夾', '行政', '若彤', '2026-05-11', '待辦', '補齊示範檔名與說明。', '{}'),
('確認季度會議室排程', '總務', '成安', '2026-05-08', '處理中', '保留教育訓練時段。', '{}');

INSERT INTO meetings (dept, title, meeting_date, start_time, end_time, location, host, recorder, status, content_md, transcript, drive_link, custom_fields) VALUES
('gongwu', '工務週會示範', '2026-05-02', '10:00', '10:30', '會議室 A', '安琪', '若彤', '完成', '## 週會重點\n- 專案節點追蹤\n- 廠商場勘安排', '這是一份示範逐字稿。', 'https://example.com/demo/meeting-001', '{}'),
('op', '營運專案同步示範', '2026-05-03', '14:00', '14:30', '線上會議', '映彤', '成安', '完成', '## 同步重點\n- 合約到期提醒\n- 里程碑排程', '這是一份示範逐字稿。', 'https://example.com/demo/meeting-002', '{}'),
('hr', '人資招募會議示範', '2026-05-04', '11:00', '11:30', '會議室 B', '若彤', '安琪', '完成', '## 招募重點\n- 本週面試排程\n- 候選人回覆狀況', '這是一份示範逐字稿。', 'https://example.com/demo/meeting-003', '{}'),
('misc', '跨部門協作會議示範', '2026-05-05', '16:00', '16:30', '線上會議', '成安', '映彤', '草稿', '## 協作重點\n- 共用模板\n- 教育訓練節奏', '', 'https://example.com/demo/meeting-004', '{}');

INSERT INTO trainings (title, session_no, training_date, start_time, end_time, location, instructor, attendees, drive_link, status, note, custom_fields) VALUES
('工班協作與議價策略', '第 01 場', '2026-05-06', '11:30', '12:10', '線上會議', '王講師', '工務, 營運', 'https://example.com/demo/training-001', '已排定', '示範資料：含議價節奏與現場協作情境。', '{"slides":"https://example.com/demo/slides-001","script":"https://example.com/demo/script-001","notion_id":"demo-training-001"}'),
('ERP 基礎流程導入', '第 02 場', '2026-05-08', '11:30', '12:00', '會議室 A', '李顧問', '營運, 行政', 'https://example.com/demo/training-002', '已完成', '示範資料：介紹模組切換與資料維護。', '{"slides":"https://example.com/demo/slides-002","script":"","notion_id":"demo-training-002"}'),
('設計與現場權責拆解', '第 03 場', '2026-05-13', '11:30', '12:10', '線上會議', '周講師', '工務, 設計', 'https://example.com/demo/training-003', '已排定', '示範資料：釐清設計端與現場端接口。', '{"slides":"https://example.com/demo/slides-003","script":"https://example.com/demo/script-003","notion_id":"demo-training-003"}');

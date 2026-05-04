-- 全公司戰勤板 — Stage 2 Migration (additive only)
-- 不動既有 5 張表 (projects, tasks, vendors, comms, ai_tasks)

-- 營運部 ----------------------------------------------------------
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

-- 人資部 ----------------------------------------------------------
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

-- 共用 ------------------------------------------------------------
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

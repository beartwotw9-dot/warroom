-- Phase L: 會議記錄表
CREATE TABLE IF NOT EXISTS meetings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  dept TEXT NOT NULL,             -- gongwu / op / hr / misc / company (全公司)
  title TEXT NOT NULL,
  meeting_date TEXT,              -- YYYY-MM-DD
  start_time TEXT,                -- HH:MM
  end_time TEXT,                  -- HH:MM
  location TEXT,
  host TEXT,
  recorder TEXT,
  status TEXT DEFAULT '草稿',     -- 草稿 / 完成 / 已寄發
  content_md TEXT,                -- markdown 主要內容
  transcript TEXT,                -- 逐字稿原文
  drive_link TEXT,                -- 雲端資料夾連結
  custom_fields TEXT DEFAULT '{}',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_meetings_dept_date ON meetings(dept, meeting_date DESC);

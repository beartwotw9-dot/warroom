-- Phase O: 教育訓練表
CREATE TABLE IF NOT EXISTS trainings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,            -- 主題
  session_no TEXT,                -- 第幾堂 (e.g. "第 3 堂", "1/6")
  training_date TEXT,             -- 日期 YYYY-MM-DD
  start_time TEXT,
  end_time TEXT,
  location TEXT,
  instructor TEXT,                -- 講師
  attendees TEXT,                 -- 參加人員(逗號分隔)
  drive_link TEXT,                -- 雲端資料夾連結
  status TEXT DEFAULT '已排定',   -- 已排定 / 進行中 / 已完成 / 取消
  note TEXT,
  custom_fields TEXT DEFAULT '{}',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_trainings_date ON trainings(training_date DESC);

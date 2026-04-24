export class DatabaseConstants {
  static readonly DB_NAME = 'TimeTracker.db';
  static readonly DB_VERSION = 1;

  static readonly TABLE_PROJECT = 'project';
  static readonly TABLE_TASK_TYPE = 'task_type';
  static readonly TABLE_TIME_RECORD = 'time_record';

  static readonly COLUMN_ID = 'id';
  static readonly COLUMN_NAME = 'name';
  static readonly COLUMN_COLOR = 'color';
  static readonly COLUMN_CREATE_TIME = 'create_time';
  static readonly COLUMN_UPDATE_TIME = 'update_time';

  static readonly COLUMN_IS_DEEP_WORK = 'is_deep_work';

  static readonly COLUMN_PROJECT_ID = 'project_id';
  static readonly COLUMN_TASK_TYPE_ID = 'task_type_id';
  static readonly COLUMN_TASK_NAME = 'task_name';
  static readonly COLUMN_START_TIME = 'start_time';
  static readonly COLUMN_END_TIME = 'end_time';
  static readonly COLUMN_DURATION = 'duration';
  static readonly COLUMN_DESCRIPTION = 'description';

  static readonly CREATE_TABLE_PROJECT = `
    CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_PROJECT} (
      ${DatabaseConstants.COLUMN_ID} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${DatabaseConstants.COLUMN_NAME} TEXT NOT NULL,
      ${DatabaseConstants.COLUMN_COLOR} TEXT NOT NULL,
      ${DatabaseConstants.COLUMN_CREATE_TIME} INTEGER NOT NULL,
      ${DatabaseConstants.COLUMN_UPDATE_TIME} INTEGER NOT NULL
    )
  `;

  static readonly CREATE_TABLE_TASK_TYPE = `
    CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_TASK_TYPE} (
      ${DatabaseConstants.COLUMN_ID} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${DatabaseConstants.COLUMN_NAME} TEXT NOT NULL,
      ${DatabaseConstants.COLUMN_COLOR} TEXT NOT NULL,
      ${DatabaseConstants.COLUMN_IS_DEEP_WORK} INTEGER NOT NULL DEFAULT 0,
      ${DatabaseConstants.COLUMN_CREATE_TIME} INTEGER NOT NULL,
      ${DatabaseConstants.COLUMN_UPDATE_TIME} INTEGER NOT NULL
    )
  `;

  static readonly CREATE_TABLE_TIME_RECORD = `
    CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_TIME_RECORD} (
      ${DatabaseConstants.COLUMN_ID} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${DatabaseConstants.COLUMN_PROJECT_ID} INTEGER NOT NULL,
      ${DatabaseConstants.COLUMN_TASK_TYPE_ID} INTEGER NOT NULL,
      ${DatabaseConstants.COLUMN_TASK_NAME} TEXT NOT NULL,
      ${DatabaseConstants.COLUMN_START_TIME} INTEGER NOT NULL,
      ${DatabaseConstants.COLUMN_END_TIME} INTEGER NOT NULL DEFAULT 0,
      ${DatabaseConstants.COLUMN_DURATION} INTEGER NOT NULL DEFAULT 0,
      ${DatabaseConstants.COLUMN_DESCRIPTION} TEXT,
      ${DatabaseConstants.COLUMN_CREATE_TIME} INTEGER NOT NULL,
      ${DatabaseConstants.COLUMN_UPDATE_TIME} INTEGER NOT NULL,
      FOREIGN KEY (${DatabaseConstants.COLUMN_PROJECT_ID}) REFERENCES ${DatabaseConstants.TABLE_PROJECT}(${DatabaseConstants.COLUMN_ID}),
      FOREIGN KEY (${DatabaseConstants.COLUMN_TASK_TYPE_ID}) REFERENCES ${DatabaseConstants.TABLE_TASK_TYPE}(${DatabaseConstants.COLUMN_ID})
    )
  `;

  static readonly CREATE_INDEX_TIME_RECORD_START_TIME = `
    CREATE INDEX IF NOT EXISTS idx_time_record_start_time 
    ON ${DatabaseConstants.TABLE_TIME_RECORD}(${DatabaseConstants.COLUMN_START_TIME})
  `;

  static readonly CREATE_INDEX_TIME_RECORD_PROJECT_ID = `
    CREATE INDEX IF NOT EXISTS idx_time_record_project_id 
    ON ${DatabaseConstants.TABLE_TIME_RECORD}(${DatabaseConstants.COLUMN_PROJECT_ID})
  `;

  static readonly CREATE_INDEX_TIME_RECORD_TASK_TYPE_ID = `
    CREATE INDEX IF NOT EXISTS idx_time_record_task_type_id 
    ON ${DatabaseConstants.TABLE_TIME_RECORD}(${DatabaseConstants.COLUMN_TASK_TYPE_ID})
  `;
}

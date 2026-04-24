import relationalStore from '@ohos.data.relationalStore';
import { DatabaseHelper } from './DatabaseHelper';
import { DatabaseConstants } from './DatabaseConstants';
import { TimeRecord } from '../model/TimeRecord';

export class TimeRecordDao {
  private static instance: TimeRecordDao;

  private constructor() {}

  static getInstance(): TimeRecordDao {
    if (!TimeRecordDao.instance) {
      TimeRecordDao.instance = new TimeRecordDao();
    }
    return TimeRecordDao.instance;
  }

  private getStore(): relationalStore.RdbStore | null {
    return DatabaseHelper.getInstance().getStore();
  }

  async insert(timeRecord: TimeRecord): Promise<number> {
    const store = this.getStore();
    if (!store) {
      return -1;
    }

    const valuesBucket = new relationalStore.ValuesBucket();
    valuesBucket.put(DatabaseConstants.COLUMN_PROJECT_ID, timeRecord.projectId);
    valuesBucket.put(DatabaseConstants.COLUMN_TASK_TYPE_ID, timeRecord.taskTypeId);
    valuesBucket.put(DatabaseConstants.COLUMN_TASK_NAME, timeRecord.taskName);
    valuesBucket.put(DatabaseConstants.COLUMN_START_TIME, timeRecord.startTime);
    valuesBucket.put(DatabaseConstants.COLUMN_END_TIME, timeRecord.endTime);
    valuesBucket.put(DatabaseConstants.COLUMN_DURATION, timeRecord.duration);
    valuesBucket.put(DatabaseConstants.COLUMN_DESCRIPTION, timeRecord.description);
    valuesBucket.put(DatabaseConstants.COLUMN_CREATE_TIME, timeRecord.createTime);
    valuesBucket.put(DatabaseConstants.COLUMN_UPDATE_TIME, timeRecord.updateTime);

    return await store.insert(DatabaseConstants.TABLE_TIME_RECORD, valuesBucket);
  }

  async update(timeRecord: TimeRecord): Promise<number> {
    const store = this.getStore();
    if (!store) {
      return 0;
    }

    const valuesBucket = new relationalStore.ValuesBucket();
    valuesBucket.put(DatabaseConstants.COLUMN_PROJECT_ID, timeRecord.projectId);
    valuesBucket.put(DatabaseConstants.COLUMN_TASK_TYPE_ID, timeRecord.taskTypeId);
    valuesBucket.put(DatabaseConstants.COLUMN_TASK_NAME, timeRecord.taskName);
    valuesBucket.put(DatabaseConstants.COLUMN_START_TIME, timeRecord.startTime);
    valuesBucket.put(DatabaseConstants.COLUMN_END_TIME, timeRecord.endTime);
    valuesBucket.put(DatabaseConstants.COLUMN_DURATION, timeRecord.duration);
    valuesBucket.put(DatabaseConstants.COLUMN_DESCRIPTION, timeRecord.description);
    valuesBucket.put(DatabaseConstants.COLUMN_UPDATE_TIME, Date.now());

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TIME_RECORD);
    predicates.equalTo(DatabaseConstants.COLUMN_ID, timeRecord.id);

    return await store.update(valuesBucket, predicates);
  }

  async delete(id: number): Promise<number> {
    const store = this.getStore();
    if (!store) {
      return 0;
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TIME_RECORD);
    predicates.equalTo(DatabaseConstants.COLUMN_ID, id);

    return await store.delete(predicates);
  }

  async findById(id: number): Promise<TimeRecord | null> {
    const store = this.getStore();
    if (!store) {
      return null;
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TIME_RECORD);
    predicates.equalTo(DatabaseConstants.COLUMN_ID, id);

    const resultSet = await store.query(predicates);
    if (!resultSet.goToFirstRow()) {
      resultSet.close();
      return null;
    }

    const timeRecord = this.resultSetToTimeRecord(resultSet);
    resultSet.close();
    return timeRecord;
  }

  async findAll(): Promise<TimeRecord[]> {
    const store = this.getStore();
    if (!store) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TIME_RECORD);
    predicates.orderByDesc(DatabaseConstants.COLUMN_START_TIME);

    const resultSet = await store.query(predicates);
    const timeRecords: TimeRecord[] = [];

    while (resultSet.goToNextRow()) {
      timeRecords.push(this.resultSetToTimeRecord(resultSet));
    }

    resultSet.close();
    return timeRecords;
  }

  async findByDateRange(startTime: number, endTime: number): Promise<TimeRecord[]> {
    const store = this.getStore();
    if (!store) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TIME_RECORD);
    predicates.greaterThanOrEqualTo(DatabaseConstants.COLUMN_START_TIME, startTime);
    predicates.and().lessThan(DatabaseConstants.COLUMN_START_TIME, endTime);
    predicates.orderByDesc(DatabaseConstants.COLUMN_START_TIME);

    const resultSet = await store.query(predicates);
    const timeRecords: TimeRecord[] = [];

    while (resultSet.goToNextRow()) {
      timeRecords.push(this.resultSetToTimeRecord(resultSet));
    }

    resultSet.close();
    return timeRecords;
  }

  async findByProjectId(projectId: number): Promise<TimeRecord[]> {
    const store = this.getStore();
    if (!store) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TIME_RECORD);
    predicates.equalTo(DatabaseConstants.COLUMN_PROJECT_ID, projectId);
    predicates.orderByDesc(DatabaseConstants.COLUMN_START_TIME);

    const resultSet = await store.query(predicates);
    const timeRecords: TimeRecord[] = [];

    while (resultSet.goToNextRow()) {
      timeRecords.push(this.resultSetToTimeRecord(resultSet));
    }

    resultSet.close();
    return timeRecords;
  }

  async findByTaskTypeId(taskTypeId: number): Promise<TimeRecord[]> {
    const store = this.getStore();
    if (!store) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TIME_RECORD);
    predicates.equalTo(DatabaseConstants.COLUMN_TASK_TYPE_ID, taskTypeId);
    predicates.orderByDesc(DatabaseConstants.COLUMN_START_TIME);

    const resultSet = await store.query(predicates);
    const timeRecords: TimeRecord[] = [];

    while (resultSet.goToNextRow()) {
      timeRecords.push(this.resultSetToTimeRecord(resultSet));
    }

    resultSet.close();
    return timeRecords;
  }

  async findWithFilters(
    projectId: number | null,
    taskTypeId: number | null,
    startTime: number | null,
    endTime: number | null
  ): Promise<TimeRecord[]> {
    const store = this.getStore();
    if (!store) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TIME_RECORD);

    if (projectId !== null) {
      predicates.equalTo(DatabaseConstants.COLUMN_PROJECT_ID, projectId);
    }

    if (taskTypeId !== null) {
      if (projectId !== null) {
        predicates.and();
      }
      predicates.equalTo(DatabaseConstants.COLUMN_TASK_TYPE_ID, taskTypeId);
    }

    if (startTime !== null) {
      if (projectId !== null || taskTypeId !== null) {
        predicates.and();
      }
      predicates.greaterThanOrEqualTo(DatabaseConstants.COLUMN_START_TIME, startTime);
    }

    if (endTime !== null) {
      if (projectId !== null || taskTypeId !== null || startTime !== null) {
        predicates.and();
      }
      predicates.lessThan(DatabaseConstants.COLUMN_START_TIME, endTime);
    }

    predicates.orderByDesc(DatabaseConstants.COLUMN_START_TIME);

    const resultSet = await store.query(predicates);
    const timeRecords: TimeRecord[] = [];

    while (resultSet.goToNextRow()) {
      timeRecords.push(this.resultSetToTimeRecord(resultSet));
    }

    resultSet.close();
    return timeRecords;
  }

  private resultSetToTimeRecord(resultSet: relationalStore.ResultSet): TimeRecord {
    const idIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_ID);
    const projectIdIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_PROJECT_ID);
    const taskTypeIdIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_TASK_TYPE_ID);
    const taskNameIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_TASK_NAME);
    const startTimeIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_START_TIME);
    const endTimeIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_END_TIME);
    const durationIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_DURATION);
    const descriptionIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_DESCRIPTION);
    const createTimeIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_CREATE_TIME);
    const updateTimeIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_UPDATE_TIME);

    return new TimeRecord(
      resultSet.getLong(idIndex),
      resultSet.getLong(projectIdIndex),
      resultSet.getLong(taskTypeIdIndex),
      resultSet.getString(taskNameIndex),
      resultSet.getLong(startTimeIndex),
      resultSet.getLong(endTimeIndex),
      resultSet.getLong(durationIndex),
      resultSet.isColumnNull(descriptionIndex) ? '' : resultSet.getString(descriptionIndex),
      resultSet.getLong(createTimeIndex),
      resultSet.getLong(updateTimeIndex)
    );
  }
}

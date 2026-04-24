import relationalStore from '@ohos.data.relationalStore';
import { DatabaseHelper } from './DatabaseHelper';
import { DatabaseConstants } from './DatabaseConstants';
import { TaskType } from '../model/TaskType';

export class TaskTypeDao {
  private static instance: TaskTypeDao;

  private constructor() {}

  static getInstance(): TaskTypeDao {
    if (!TaskTypeDao.instance) {
      TaskTypeDao.instance = new TaskTypeDao();
    }
    return TaskTypeDao.instance;
  }

  private getStore(): relationalStore.RdbStore | null {
    return DatabaseHelper.getInstance().getStore();
  }

  async insert(taskType: TaskType): Promise<number> {
    const store = this.getStore();
    if (!store) {
      return -1;
    }

    const valuesBucket = new relationalStore.ValuesBucket();
    valuesBucket.put(DatabaseConstants.COLUMN_NAME, taskType.name);
    valuesBucket.put(DatabaseConstants.COLUMN_COLOR, taskType.color);
    valuesBucket.put(DatabaseConstants.COLUMN_IS_DEEP_WORK, taskType.isDeepWork ? 1 : 0);
    valuesBucket.put(DatabaseConstants.COLUMN_CREATE_TIME, taskType.createTime);
    valuesBucket.put(DatabaseConstants.COLUMN_UPDATE_TIME, taskType.updateTime);

    return await store.insert(DatabaseConstants.TABLE_TASK_TYPE, valuesBucket);
  }

  async update(taskType: TaskType): Promise<number> {
    const store = this.getStore();
    if (!store) {
      return 0;
    }

    const valuesBucket = new relationalStore.ValuesBucket();
    valuesBucket.put(DatabaseConstants.COLUMN_NAME, taskType.name);
    valuesBucket.put(DatabaseConstants.COLUMN_COLOR, taskType.color);
    valuesBucket.put(DatabaseConstants.COLUMN_IS_DEEP_WORK, taskType.isDeepWork ? 1 : 0);
    valuesBucket.put(DatabaseConstants.COLUMN_UPDATE_TIME, Date.now());

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TASK_TYPE);
    predicates.equalTo(DatabaseConstants.COLUMN_ID, taskType.id);

    return await store.update(valuesBucket, predicates);
  }

  async delete(id: number): Promise<number> {
    const store = this.getStore();
    if (!store) {
      return 0;
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TASK_TYPE);
    predicates.equalTo(DatabaseConstants.COLUMN_ID, id);

    return await store.delete(predicates);
  }

  async findById(id: number): Promise<TaskType | null> {
    const store = this.getStore();
    if (!store) {
      return null;
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TASK_TYPE);
    predicates.equalTo(DatabaseConstants.COLUMN_ID, id);

    const resultSet = await store.query(predicates);
    if (!resultSet.goToFirstRow()) {
      resultSet.close();
      return null;
    }

    const taskType = this.resultSetToTaskType(resultSet);
    resultSet.close();
    return taskType;
  }

  async findAll(): Promise<TaskType[]> {
    const store = this.getStore();
    if (!store) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TASK_TYPE);
    predicates.orderByDesc(DatabaseConstants.COLUMN_UPDATE_TIME);

    const resultSet = await store.query(predicates);
    const taskTypes: TaskType[] = [];

    while (resultSet.goToNextRow()) {
      taskTypes.push(this.resultSetToTaskType(resultSet));
    }

    resultSet.close();
    return taskTypes;
  }

  async findDeepWorkTypes(): Promise<TaskType[]> {
    const store = this.getStore();
    if (!store) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_TASK_TYPE);
    predicates.equalTo(DatabaseConstants.COLUMN_IS_DEEP_WORK, 1);
    predicates.orderByDesc(DatabaseConstants.COLUMN_UPDATE_TIME);

    const resultSet = await store.query(predicates);
    const taskTypes: TaskType[] = [];

    while (resultSet.goToNextRow()) {
      taskTypes.push(this.resultSetToTaskType(resultSet));
    }

    resultSet.close();
    return taskTypes;
  }

  private resultSetToTaskType(resultSet: relationalStore.ResultSet): TaskType {
    const idIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_ID);
    const nameIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_NAME);
    const colorIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_COLOR);
    const isDeepWorkIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_IS_DEEP_WORK);
    const createTimeIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_CREATE_TIME);
    const updateTimeIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_UPDATE_TIME);

    return new TaskType(
      resultSet.getLong(idIndex),
      resultSet.getString(nameIndex),
      resultSet.getString(colorIndex),
      resultSet.getLong(isDeepWorkIndex) === 1,
      resultSet.getLong(createTimeIndex),
      resultSet.getLong(updateTimeIndex)
    );
  }
}

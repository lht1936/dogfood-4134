import relationalStore from '@ohos.data.relationalStore';
import { DatabaseConstants } from './DatabaseConstants';
import common from '@ohos.app.ability.common';

export class DatabaseHelper {
  private static instance: DatabaseHelper;
  private store: relationalStore.RdbStore | null = null;

  private constructor() {}

  static getInstance(): DatabaseHelper {
    if (!DatabaseHelper.instance) {
      DatabaseHelper.instance = new DatabaseHelper();
    }
    return DatabaseHelper.instance;
  }

  async initDatabase(context: common.UIAbilityContext): Promise<void> {
    if (this.store) {
      return;
    }

    const storeConfig: relationalStore.StoreConfig = {
      name: DatabaseConstants.DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };

    this.store = await relationalStore.getRdbStore(context, storeConfig);
    await this.store.executeSql(DatabaseConstants.CREATE_TABLE_PROJECT);
    await this.store.executeSql(DatabaseConstants.CREATE_TABLE_TASK_TYPE);
    await this.store.executeSql(DatabaseConstants.CREATE_TABLE_TIME_RECORD);
    await this.store.executeSql(DatabaseConstants.CREATE_INDEX_TIME_RECORD_START_TIME);
    await this.store.executeSql(DatabaseConstants.CREATE_INDEX_TIME_RECORD_PROJECT_ID);
    await this.store.executeSql(DatabaseConstants.CREATE_INDEX_TIME_RECORD_TASK_TYPE_ID);

    await this.initDefaultData();
  }

  private async initDefaultData(): Promise<void> {
    if (!this.store) {
      return;
    }

    const projectCount = await this.store.count(DatabaseConstants.TABLE_PROJECT, '1=1');
    if (projectCount === 0) {
      const defaultProjects = [
        { name: '默认项目', color: '#007DFF' },
        { name: '个人学习', color: '#52C41A' },
        { name: '工作任务', color: '#FAAD14' }
      ];

      for (const project of defaultProjects) {
        const now = Date.now();
        const valuesBucket = new relationalStore.ValuesBucket();
        valuesBucket.put(DatabaseConstants.COLUMN_NAME, project.name);
        valuesBucket.put(DatabaseConstants.COLUMN_COLOR, project.color);
        valuesBucket.put(DatabaseConstants.COLUMN_CREATE_TIME, now);
        valuesBucket.put(DatabaseConstants.COLUMN_UPDATE_TIME, now);
        await this.store.insert(DatabaseConstants.TABLE_PROJECT, valuesBucket);
      }
    }

    const taskTypeCount = await this.store.count(DatabaseConstants.TABLE_TASK_TYPE, '1=1');
    if (taskTypeCount === 0) {
      const defaultTaskTypes = [
        { name: '编码开发', color: '#007DFF', isDeepWork: 1 },
        { name: '设计工作', color: '#52C41A', isDeepWork: 1 },
        { name: '代码审查', color: '#FAAD14', isDeepWork: 1 },
        { name: '会议沟通', color: '#FF6B6B', isDeepWork: 0 },
        { name: '邮件处理', color: '#722ED1', isDeepWork: 0 },
        { name: '文档编写', color: '#13C2C2', isDeepWork: 1 }
      ];

      for (const taskType of defaultTaskTypes) {
        const now = Date.now();
        const valuesBucket = new relationalStore.ValuesBucket();
        valuesBucket.put(DatabaseConstants.COLUMN_NAME, taskType.name);
        valuesBucket.put(DatabaseConstants.COLUMN_COLOR, taskType.color);
        valuesBucket.put(DatabaseConstants.COLUMN_IS_DEEP_WORK, taskType.isDeepWork);
        valuesBucket.put(DatabaseConstants.COLUMN_CREATE_TIME, now);
        valuesBucket.put(DatabaseConstants.COLUMN_UPDATE_TIME, now);
        await this.store.insert(DatabaseConstants.TABLE_TASK_TYPE, valuesBucket);
      }
    }
  }

  getStore(): relationalStore.RdbStore | null {
    return this.store;
  }

  async closeDatabase(): Promise<void> {
    if (this.store) {
      await this.store.close();
      this.store = null;
    }
  }
}

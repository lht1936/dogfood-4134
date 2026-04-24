import relationalStore from '@ohos.data.relationalStore';
import { DatabaseHelper } from './DatabaseHelper';
import { DatabaseConstants } from './DatabaseConstants';
import { Project } from '../model/Project';

export class ProjectDao {
  private static instance: ProjectDao;

  private constructor() {}

  static getInstance(): ProjectDao {
    if (!ProjectDao.instance) {
      ProjectDao.instance = new ProjectDao();
    }
    return ProjectDao.instance;
  }

  private getStore(): relationalStore.RdbStore | null {
    return DatabaseHelper.getInstance().getStore();
  }

  async insert(project: Project): Promise<number> {
    const store = this.getStore();
    if (!store) {
      return -1;
    }

    const valuesBucket = new relationalStore.ValuesBucket();
    valuesBucket.put(DatabaseConstants.COLUMN_NAME, project.name);
    valuesBucket.put(DatabaseConstants.COLUMN_COLOR, project.color);
    valuesBucket.put(DatabaseConstants.COLUMN_CREATE_TIME, project.createTime);
    valuesBucket.put(DatabaseConstants.COLUMN_UPDATE_TIME, project.updateTime);

    return await store.insert(DatabaseConstants.TABLE_PROJECT, valuesBucket);
  }

  async update(project: Project): Promise<number> {
    const store = this.getStore();
    if (!store) {
      return 0;
    }

    const valuesBucket = new relationalStore.ValuesBucket();
    valuesBucket.put(DatabaseConstants.COLUMN_NAME, project.name);
    valuesBucket.put(DatabaseConstants.COLUMN_COLOR, project.color);
    valuesBucket.put(DatabaseConstants.COLUMN_UPDATE_TIME, Date.now());

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_PROJECT);
    predicates.equalTo(DatabaseConstants.COLUMN_ID, project.id);

    return await store.update(valuesBucket, predicates);
  }

  async delete(id: number): Promise<number> {
    const store = this.getStore();
    if (!store) {
      return 0;
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_PROJECT);
    predicates.equalTo(DatabaseConstants.COLUMN_ID, id);

    return await store.delete(predicates);
  }

  async findById(id: number): Promise<Project | null> {
    const store = this.getStore();
    if (!store) {
      return null;
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_PROJECT);
    predicates.equalTo(DatabaseConstants.COLUMN_ID, id);

    const resultSet = await store.query(predicates);
    if (!resultSet.goToFirstRow()) {
      resultSet.close();
      return null;
    }

    const project = this.resultSetToProject(resultSet);
    resultSet.close();
    return project;
  }

  async findAll(): Promise<Project[]> {
    const store = this.getStore();
    if (!store) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_PROJECT);
    predicates.orderByDesc(DatabaseConstants.COLUMN_UPDATE_TIME);

    const resultSet = await store.query(predicates);
    const projects: Project[] = [];

    while (resultSet.goToNextRow()) {
      projects.push(this.resultSetToProject(resultSet));
    }

    resultSet.close();
    return projects;
  }

  private resultSetToProject(resultSet: relationalStore.ResultSet): Project {
    const idIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_ID);
    const nameIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_NAME);
    const colorIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_COLOR);
    const createTimeIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_CREATE_TIME);
    const updateTimeIndex = resultSet.getColumnIndex(DatabaseConstants.COLUMN_UPDATE_TIME);

    return new Project(
      resultSet.getLong(idIndex),
      resultSet.getString(nameIndex),
      resultSet.getString(colorIndex),
      resultSet.getLong(createTimeIndex),
      resultSet.getLong(updateTimeIndex)
    );
  }
}

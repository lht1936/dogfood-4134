export class TaskType {
  id: number;
  name: string;
  color: string;
  isDeepWork: boolean;
  createTime: number;
  updateTime: number;

  constructor(
    id: number,
    name: string,
    color: string,
    isDeepWork: boolean,
    createTime: number,
    updateTime: number
  ) {
    this.id = id;
    this.name = name;
    this.color = color;
    this.isDeepWork = isDeepWork;
    this.createTime = createTime;
    this.updateTime = updateTime;
  }

  static create(name: string, color: string, isDeepWork: boolean): TaskType {
    const now = Date.now();
    return new TaskType(0, name, color, isDeepWork, now, now);
  }
}

export class Project {
  id: number;
  name: string;
  color: string;
  createTime: number;
  updateTime: number;

  constructor(id: number, name: string, color: string, createTime: number, updateTime: number) {
    this.id = id;
    this.name = name;
    this.color = color;
    this.createTime = createTime;
    this.updateTime = updateTime;
  }

  static create(name: string, color: string): Project {
    const now = Date.now();
    return new Project(0, name, color, now, now);
  }
}

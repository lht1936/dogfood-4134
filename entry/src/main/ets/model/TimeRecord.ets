import { Project } from './Project';
import { TaskType } from './TaskType';

export class TimeRecord {
  id: number;
  projectId: number;
  taskTypeId: number;
  taskName: string;
  startTime: number;
  endTime: number;
  duration: number;
  description: string;
  createTime: number;
  updateTime: number;

  constructor(
    id: number,
    projectId: number,
    taskTypeId: number,
    taskName: string,
    startTime: number,
    endTime: number,
    duration: number,
    description: string,
    createTime: number,
    updateTime: number
  ) {
    this.id = id;
    this.projectId = projectId;
    this.taskTypeId = taskTypeId;
    this.taskName = taskName;
    this.startTime = startTime;
    this.endTime = endTime;
    this.duration = duration;
    this.description = description;
    this.createTime = createTime;
    this.updateTime = updateTime;
  }

  static create(
    projectId: number,
    taskTypeId: number,
    taskName: string,
    startTime: number,
    endTime: number,
    description: string = ''
  ): TimeRecord {
    const now = Date.now();
    const duration = endTime - startTime;
    return new TimeRecord(
      0,
      projectId,
      taskTypeId,
      taskName,
      startTime,
      endTime,
      duration,
      description,
      now,
      now
    );
  }

  static createFromTimer(
    projectId: number,
    taskTypeId: number,
    taskName: string,
    startTime: number,
    description: string = ''
  ): TimeRecord {
    const now = Date.now();
    return new TimeRecord(
      0,
      projectId,
      taskTypeId,
      taskName,
      startTime,
      0,
      0,
      description,
      now,
      now
    );
  }

  endTimer(): void {
    this.endTime = Date.now();
    this.duration = this.endTime - this.startTime;
    this.updateTime = Date.now();
  }

  getDateString(): string {
    const date = new Date(this.startTime);
    return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
  }

  getStartTimeString(): string {
    const date = new Date(this.startTime);
    return `${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`;
  }

  getEndTimeString(): string {
    if (this.endTime === 0) {
      return '';
    }
    const date = new Date(this.endTime);
    return `${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`;
  }

  getDurationString(): string {
    const hours = Math.floor(this.duration / (1000 * 60 * 60));
    const minutes = Math.floor((this.duration % (1000 * 60 * 60)) / (1000 * 60));
    const seconds = Math.floor((this.duration % (1000 * 60)) / 1000);

    if (hours > 0) {
      return `${hours}小时${minutes}分钟`;
    } else if (minutes > 0) {
      return `${minutes}分钟${seconds}秒`;
    } else {
      return `${seconds}秒`;
    }
  }
}

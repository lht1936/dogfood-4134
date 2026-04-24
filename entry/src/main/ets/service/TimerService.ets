import { TimeRecord } from '../model/TimeRecord';
import { TimeRecordDao } from '../database/TimeRecordDao';

export class TimerService {
  private static instance: TimerService;
  private currentRecord: TimeRecord | null = null;
  private timerInterval: number | null = null;
  private onTickCallback: ((elapsedTime: number) => void) | null = null;

  private constructor() {}

  static getInstance(): TimerService {
    if (!TimerService.instance) {
      TimerService.instance = new TimerService();
    }
    return TimerService.instance;
  }

  isRunning(): boolean {
    return this.currentRecord !== null;
  }

  getCurrentRecord(): TimeRecord | null {
    return this.currentRecord;
  }

  getElapsedTime(): number {
    if (!this.currentRecord) {
      return 0;
    }
    return Date.now() - this.currentRecord.startTime;
  }

  startTimer(
    projectId: number,
    taskTypeId: number,
    taskName: string,
    description: string = ''
  ): void {
    if (this.currentRecord) {
      return;
    }

    this.currentRecord = TimeRecord.createFromTimer(
      projectId,
      taskTypeId,
      taskName,
      Date.now(),
      description
    );

    this.startInterval();
  }

  async stopTimer(): Promise<boolean> {
    if (!this.currentRecord) {
      return false;
    }

    this.stopInterval();
    this.currentRecord.endTimer();

    const recordId = await TimeRecordDao.getInstance().insert(this.currentRecord);
    const success = recordId > 0;

    if (success) {
      this.currentRecord.id = recordId;
    }

    this.currentRecord = null;
    return success;
  }

  pauseTimer(): void {
    this.stopInterval();
  }

  resumeTimer(): void {
    if (this.currentRecord) {
      this.startInterval();
    }
  }

  setOnTickCallback(callback: (elapsedTime: number) => void): void {
    this.onTickCallback = callback;
  }

  private startInterval(): void {
    if (this.timerInterval) {
      return;
    }

    this.timerInterval = setInterval(() => {
      if (this.onTickCallback && this.currentRecord) {
        const elapsedTime = Date.now() - this.currentRecord.startTime;
        this.onTickCallback(elapsedTime);
      }
    }, 1000) as unknown as number;
  }

  private stopInterval(): void {
    if (this.timerInterval) {
      clearInterval(this.timerInterval);
      this.timerInterval = null;
    }
  }

  formatTime(ms: number): string {
    const totalSeconds = Math.floor(ms / 1000);
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;

    return `${String(hours).padStart(2, '0')}:${String(minutes).padStart(2, '0')}:${String(seconds).padStart(2, '0')}`;
  }
}

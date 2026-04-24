export class WorkDistributionItem {
  name: string;
  value: number;
  color: string;
  percentage: number;

  constructor(name: string, value: number, color: string, percentage: number) {
    this.name = name;
    this.value = value;
    this.color = color;
    this.percentage = percentage;
  }
}

export class DeepWorkData {
  totalDuration: number;
  deepWorkDuration: number;
  deepWorkPercentage: number;
  deepWorkSessions: number;
  avgDeepWorkDuration: number;

  constructor(
    totalDuration: number,
    deepWorkDuration: number,
    deepWorkPercentage: number,
    deepWorkSessions: number,
    avgDeepWorkDuration: number
  ) {
    this.totalDuration = totalDuration;
    this.deepWorkDuration = deepWorkDuration;
    this.deepWorkPercentage = deepWorkPercentage;
    this.deepWorkSessions = deepWorkSessions;
    this.avgDeepWorkDuration = avgDeepWorkDuration;
  }

  getTotalDurationString(): string {
    return this.formatDuration(this.totalDuration);
  }

  getDeepWorkDurationString(): string {
    return this.formatDuration(this.deepWorkDuration);
  }

  getAvgDeepWorkDurationString(): string {
    return this.formatDuration(this.avgDeepWorkDuration);
  }

  private formatDuration(duration: number): string {
    const hours = Math.floor(duration / (1000 * 60 * 60));
    const minutes = Math.floor((duration % (1000 * 60 * 60)) / (1000 * 60));

    if (hours > 0) {
      return `${hours}小时${minutes}分钟`;
    } else {
      return `${minutes}分钟`;
    }
  }
}

export class FragmentedTimeData {
  totalRecords: number;
  fragmentedRecords: number;
  fragmentedPercentage: number;
  avgFragmentedDuration: number;
  timeSlots: TimeSlotData[];

  constructor(
    totalRecords: number,
    fragmentedRecords: number,
    fragmentedPercentage: number,
    avgFragmentedDuration: number,
    timeSlots: TimeSlotData[]
  ) {
    this.totalRecords = totalRecords;
    this.fragmentedRecords = fragmentedRecords;
    this.fragmentedPercentage = fragmentedPercentage;
    this.avgFragmentedDuration = avgFragmentedDuration;
    this.timeSlots = timeSlots;
  }

  getAvgFragmentedDurationString(): string {
    const minutes = Math.floor(this.avgFragmentedDuration / (1000 * 60));
    return `${minutes}分钟`;
  }
}

export class TimeSlotData {
  slot: string;
  count: number;
  avgDuration: number;

  constructor(slot: string, count: number, avgDuration: number) {
    this.slot = slot;
    this.count = count;
    this.avgDuration = avgDuration;
  }

  getAvgDurationString(): string {
    const minutes = Math.floor(this.avgDuration / (1000 * 60));
    return `${minutes}分钟`;
  }
}

export class DailyStatistics {
  date: string;
  totalDuration: number;
  recordCount: number;
  projectDistribution: WorkDistributionItem[];
  taskTypeDistribution: WorkDistributionItem[];
  deepWorkData: DeepWorkData;
  fragmentedTimeData: FragmentedTimeData;

  constructor(
    date: string,
    totalDuration: number,
    recordCount: number,
    projectDistribution: WorkDistributionItem[],
    taskTypeDistribution: WorkDistributionItem[],
    deepWorkData: DeepWorkData,
    fragmentedTimeData: FragmentedTimeData
  ) {
    this.date = date;
    this.totalDuration = totalDuration;
    this.recordCount = recordCount;
    this.projectDistribution = projectDistribution;
    this.taskTypeDistribution = taskTypeDistribution;
    this.deepWorkData = deepWorkData;
    this.fragmentedTimeData = fragmentedTimeData;
  }

  getTotalDurationString(): string {
    const hours = Math.floor(this.totalDuration / (1000 * 60 * 60));
    const minutes = Math.floor((this.totalDuration % (1000 * 60 * 60)) / (1000 * 60));

    if (hours > 0) {
      return `${hours}小时${minutes}分钟`;
    } else {
      return `${minutes}分钟`;
    }
  }
}

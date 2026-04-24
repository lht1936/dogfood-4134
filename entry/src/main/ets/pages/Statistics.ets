import common from '@ohos.app.ability.common';
import router from '@ohos.router';
import { ProjectDao } from '../database/ProjectDao';
import { TaskTypeDao } from '../database/TaskTypeDao';
import { TimeRecordDao } from '../database/TimeRecordDao';
import { Project } from '../model/Project';
import { TaskType } from '../model/TaskType';
import { TimeRecord } from '../model/TimeRecord';
import {
  WorkDistributionItem,
  DeepWorkData,
  FragmentedTimeData,
  TimeSlotData
} from '../model/StatisticsData';

@Entry
@Component
struct Statistics {
  @State projects: Project[] = [];
  @State taskTypes: TaskType[] = [];
  @State selectedProjectId: number | null = null;
  @State selectedTaskTypeId: number | null = null;
  @State selectedDateRange: string = 'today';
  @State startTime: number = 0;
  @State endTime: number = 0;
  @State records: TimeRecord[] = [];
  @State projectDistribution: WorkDistributionItem[] = [];
  @State taskTypeDistribution: WorkDistributionItem[] = [];
  @State deepWorkData: DeepWorkData | null = null;
  @State fragmentedTimeData: FragmentedTimeData | null = null;
  private context: common.UIAbilityContext | null = null;

  async aboutToAppear(): Promise<void> {
    this.context = getContext(this) as common.UIAbilityContext;
    await this.loadProjects();
    await this.loadTaskTypes();
    this.updateDateRange();
    await this.loadStatistics();
  }

  async loadProjects(): Promise<void> {
    this.projects = await ProjectDao.getInstance().findAll();
  }

  async loadTaskTypes(): Promise<void> {
    this.taskTypes = await TaskTypeDao.getInstance().findAll();
  }

  updateDateRange(): void {
    const now = new Date();
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate(), 0, 0, 0, 0);

    switch (this.selectedDateRange) {
      case 'today':
        this.startTime = today.getTime();
        this.endTime = today.getTime() + 24 * 60 * 60 * 1000;
        break;
      case 'thisWeek':
        const dayOfWeek = today.getDay();
        const monday = new Date(today);
        monday.setDate(today.getDate() - (dayOfWeek === 0 ? 6 : dayOfWeek - 1));
        this.startTime = monday.getTime();
        this.endTime = monday.getTime() + 7 * 24 * 60 * 60 * 1000;
        break;
      case 'thisMonth':
        const firstDayOfMonth = new Date(today.getFullYear(), today.getMonth(), 1, 0, 0, 0, 0);
        const lastDayOfMonth = new Date(today.getFullYear(), today.getMonth() + 1, 1, 0, 0, 0, 0);
        this.startTime = firstDayOfMonth.getTime();
        this.endTime = lastDayOfMonth.getTime();
        break;
      default:
        this.startTime = today.getTime();
        this.endTime = today.getTime() + 24 * 60 * 60 * 1000;
    }
  }

  async loadStatistics(): Promise<void> {
    this.records = await TimeRecordDao.getInstance().findWithFilters(
      this.selectedProjectId,
      this.selectedTaskTypeId,
      this.startTime,
      this.endTime
    );

    this.calculateProjectDistribution();
    this.calculateTaskTypeDistribution();
    this.calculateDeepWorkData();
    this.calculateFragmentedTimeData();
  }

  calculateProjectDistribution(): void {
    const projectMap = new Map<number, number>();
    let totalDuration = 0;

    for (const record of this.records) {
      const current = projectMap.get(record.projectId) || 0;
      projectMap.set(record.projectId, current + record.duration);
      totalDuration += record.duration;
    }

    const distribution: WorkDistributionItem[] = [];
    for (const [projectId, duration] of projectMap) {
      const project = this.projects.find(p => p.id === projectId);
      if (project) {
        const percentage = totalDuration > 0 ? (duration / totalDuration) * 100 : 0;
        distribution.push(new WorkDistributionItem(
          project.name,
          duration,
          project.color,
          percentage
        ));
      }
    }

    distribution.sort((a, b) => b.value - a.value);
    this.projectDistribution = distribution;
  }

  calculateTaskTypeDistribution(): void {
    const taskTypeMap = new Map<number, number>();
    let totalDuration = 0;

    for (const record of this.records) {
      const current = taskTypeMap.get(record.taskTypeId) || 0;
      taskTypeMap.set(record.taskTypeId, current + record.duration);
      totalDuration += record.duration;
    }

    const distribution: WorkDistributionItem[] = [];
    for (const [taskTypeId, duration] of taskTypeMap) {
      const taskType = this.taskTypes.find(t => t.id === taskTypeId);
      if (taskType) {
        const percentage = totalDuration > 0 ? (duration / totalDuration) * 100 : 0;
        distribution.push(new WorkDistributionItem(
          taskType.name,
          duration,
          taskType.color,
          percentage
        ));
      }
    }

    distribution.sort((a, b) => b.value - a.value);
    this.taskTypeDistribution = distribution;
  }

  calculateDeepWorkData(): void {
    let totalDuration = 0;
    let deepWorkDuration = 0;
    let deepWorkSessions = 0;

    const deepWorkTypeIds = this.taskTypes
      .filter(t => t.isDeepWork)
      .map(t => t.id);

    for (const record of this.records) {
      totalDuration += record.duration;
      
      if (deepWorkTypeIds.includes(record.taskTypeId)) {
        deepWorkDuration += record.duration;
        deepWorkSessions++;
      }
    }

    const deepWorkPercentage = totalDuration > 0 ? (deepWorkDuration / totalDuration) * 100 : 0;
    const avgDeepWorkDuration = deepWorkSessions > 0 ? deepWorkDuration / deepWorkSessions : 0;

    this.deepWorkData = new DeepWorkData(
      totalDuration,
      deepWorkDuration,
      deepWorkPercentage,
      deepWorkSessions,
      avgDeepWorkDuration
    );
  }

  calculateFragmentedTimeData(): void {
    const FRAGMENTED_THRESHOLD = 15 * 60 * 1000; // 15分钟

    let totalRecords = this.records.length;
    let fragmentedRecords = 0;
    let fragmentedTotalDuration = 0;

    const timeSlotMap = new Map<string, { count: number; totalDuration: number }>();

    for (const record of this.records) {
      const hour = new Date(record.startTime).getHours();
      let slot = '';
      
      if (hour >= 6 && hour < 9) slot = '早晨 (6-9点)';
      else if (hour >= 9 && hour < 12) slot = '上午 (9-12点)';
      else if (hour >= 12 && hour < 14) slot = '中午 (12-14点)';
      else if (hour >= 14 && hour < 18) slot = '下午 (14-18点)';
      else if (hour >= 18 && hour < 22) slot = '晚上 (18-22点)';
      else slot = '夜间 (22-6点)';

      const slotData = timeSlotMap.get(slot) || { count: 0, totalDuration: 0 };
      slotData.count++;
      slotData.totalDuration += record.duration;
      timeSlotMap.set(slot, slotData);

      if (record.duration < FRAGMENTED_THRESHOLD) {
        fragmentedRecords++;
        fragmentedTotalDuration += record.duration;
      }
    }

    const fragmentedPercentage = totalRecords > 0 ? (fragmentedRecords / totalRecords) * 100 : 0;
    const avgFragmentedDuration = fragmentedRecords > 0 ? fragmentedTotalDuration / fragmentedRecords : 0;

    const timeSlots: TimeSlotData[] = [];
    for (const [slot, data] of timeSlotMap) {
      timeSlots.push(new TimeSlotData(
        slot,
        data.count,
        data.count > 0 ? data.totalDuration / data.count : 0
      ));
    }

    this.fragmentedTimeData = new FragmentedTimeData(
      totalRecords,
      fragmentedRecords,
      fragmentedPercentage,
      avgFragmentedDuration,
      timeSlots
    );
  }

  formatDuration(ms: number): string {
    const hours = Math.floor(ms / (1000 * 60 * 60));
    const minutes = Math.floor((ms % (1000 * 60 * 60)) / (1000 * 60));

    if (hours > 0) {
      return `${hours}小时${minutes}分钟`;
    } else {
      return `${minutes}分钟`;
    }
  }

  build() {
    Column() {
      Row() {
        Button({ type: ButtonType.Normal, stateEffect: true }) {
          Text('返回')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'));
        }
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          router.back();
        });

        Text('统计分析')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center);

        Text('')
          .width(60);
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.card_background'))
      .alignItems(VerticalAlign.Center);

      this.buildFilterSection();

      Scroll() {
        Column() {
          this.buildSummarySection();

          this.buildProjectDistribution();

          this.buildTaskTypeDistribution();

          this.buildDeepWorkSection();

          this.buildFragmentedTimeSection();
        }
        .padding(20)
        .width('100%');
      }
      .layoutWeight(1)
      .width('100%');
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_color'));
  }

  @Builder
  buildFilterSection() {
    Column() {
      Text('筛选条件')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 16 });

      Row() {
        Column() {
          Text('日期范围')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ bottom: 8 });

          Select([
            { value: '今天', icon: '' },
            { value: '本周', icon: '' },
            { value: '本月', icon: '' }
          ])
            .selected(this.selectedDateRange === 'today' ? 0 : this.selectedDateRange === 'thisWeek' ? 1 : 2)
            .value(this.selectedDateRange === 'today' ? '今天' : this.selectedDateRange === 'thisWeek' ? '本周' : '本月')
            .width('100%')
            .height(40)
            .fontSize(14)
            .onSelect((index: number) => {
              switch (index) {
                case 0:
                  this.selectedDateRange = 'today';
                  break;
                case 1:
                  this.selectedDateRange = 'thisWeek';
                  break;
                case 2:
                  this.selectedDateRange = 'thisMonth';
                  break;
              }
              this.updateDateRange();
              this.loadStatistics();
            });
        }
        .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: 16 });

      Row() {
        Column() {
          Text('项目')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ bottom: 8 });

          const projectOptions = [{ value: '全部', icon: '' }]
            .concat(this.projects.map(p => ({ value: p.name, icon: '' })));
          
          Select(projectOptions)
            .selected(this.selectedProjectId === null ? 0 : 
              this.projects.findIndex(p => p.id === this.selectedProjectId) + 1)
            .value(this.selectedProjectId === null ? '全部' : 
              this.projects.find(p => p.id === this.selectedProjectId)?.name || '全部')
            .width('100%')
            .height(40)
            .fontSize(14)
            .onSelect((index: number) => {
              if (index === 0) {
                this.selectedProjectId = null;
              } else if (this.projects[index - 1]) {
                this.selectedProjectId = this.projects[index - 1].id;
              }
              this.loadStatistics();
            });
        }
        .layoutWeight(1)
        .margin({ right: 8 });

        Column() {
          Text('任务类型')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ bottom: 8 });

          const taskTypeOptions = [{ value: '全部', icon: '' }]
            .concat(this.taskTypes.map(t => ({ value: t.name, icon: '' })));
          
          Select(taskTypeOptions)
            .selected(this.selectedTaskTypeId === null ? 0 : 
              this.taskTypes.findIndex(t => t.id === this.selectedTaskTypeId) + 1)
            .value(this.selectedTaskTypeId === null ? '全部' : 
              this.taskTypes.find(t => t.id === this.selectedTaskTypeId)?.name || '全部')
            .width('100%')
            .height(40)
            .fontSize(14)
            .onSelect((index: number) => {
              if (index === 0) {
                this.selectedTaskTypeId = null;
              } else if (this.taskTypes[index - 1]) {
                this.selectedTaskTypeId = this.taskTypes[index - 1].id;
              }
              this.loadStatistics();
            });
        }
        .layoutWeight(1)
        .margin({ left: 8 });
      }
      .width('100%');
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_background'))
    .margin({ bottom: 20 });
  }

  @Builder
  buildSummarySection() {
    Column() {
      Text('总体概览')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 16 });

      Row() {
        Column() {
          Text(this.records.length.toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary_color'));
          Text('记录数')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 });
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center);

        Column() {
          Text(this.deepWorkData ? this.formatDuration(this.deepWorkData.totalDuration) : '0分钟')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.success_color'));
          Text('总时长')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 });
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center);

        Column() {
          Text(this.deepWorkData ? `${this.deepWorkData.deepWorkPercentage.toFixed(1)}%` : '0%')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.warning_color'));
          Text('深度工作占比')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 });
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center);
      }
      .width('100%');
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(16)
    .margin({ bottom: 20 });
  }

  @Builder
  buildProjectDistribution() {
    Column() {
      Text('按项目分布')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 16 });

      if (this.projectDistribution.length === 0) {
        Column() {
          Text('暂无数据')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'));
        }
        .width('100%')
        .height(100)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
      } else {
        Column() {
          ForEach(this.projectDistribution, (item: WorkDistributionItem) => {
            Column() {
              Row() {
                Row() {
                  Text('')
                    .width(12)
                    .height(12)
                    .borderRadius(6)
                    .backgroundColor(item.color);
                  Text(item.name)
                    .fontSize(14)
                    .fontColor($r('app.color.text_primary'))
                    .margin({ left: 8 });
                }
                .layoutWeight(1);

                Column() {
                  Text(this.formatDuration(item.value))
                    .fontSize(14)
                    .fontColor($r('app.color.text_primary'));
                  Text(`${item.percentage.toFixed(1)}%`)
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'));
                }
                .alignItems(HorizontalAlign.End);
              }
              .width('100%')
              .margin({ bottom: 8 });

              Row() {
                Row()
                  .width(`${item.percentage}%`)
                  .height(8)
                  .backgroundColor(item.color)
                  .borderRadius(4);
              }
              .width('100%')
              .height(8)
              .backgroundColor($r('app.color.background_color'))
              .borderRadius(4);
            }
            .width('100%')
            .margin({ bottom: 16 });
          });
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(16)
    .margin({ bottom: 20 });
  }

  @Builder
  buildTaskTypeDistribution() {
    Column() {
      Text('按任务类型分布')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 16 });

      if (this.taskTypeDistribution.length === 0) {
        Column() {
          Text('暂无数据')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'));
        }
        .width('100%')
        .height(100)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
      } else {
        Column() {
          ForEach(this.taskTypeDistribution, (item: WorkDistributionItem) => {
            Column() {
              Row() {
                Row() {
                  Text('')
                    .width(12)
                    .height(12)
                    .borderRadius(6)
                    .backgroundColor(item.color);
                  Text(item.name)
                    .fontSize(14)
                    .fontColor($r('app.color.text_primary'))
                    .margin({ left: 8 });
                }
                .layoutWeight(1);

                Column() {
                  Text(this.formatDuration(item.value))
                    .fontSize(14)
                    .fontColor($r('app.color.text_primary'));
                  Text(`${item.percentage.toFixed(1)}%`)
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'));
                }
                .alignItems(HorizontalAlign.End);
              }
              .width('100%')
              .margin({ bottom: 8 });

              Row() {
                Row()
                  .width(`${item.percentage}%`)
                  .height(8)
                  .backgroundColor(item.color)
                  .borderRadius(4);
              }
              .width('100%')
              .height(8)
              .backgroundColor($r('app.color.background_color'))
              .borderRadius(4);
            }
            .width('100%')
            .margin({ bottom: 16 });
          });
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(16)
    .margin({ bottom: 20 });
  }

  @Builder
  buildDeepWorkSection() {
    Column() {
      Text('深度工作分析')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 16 });

      if (!this.deepWorkData) {
        Column() {
          Text('暂无数据')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'));
        }
        .width('100%')
        .height(100)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
      } else {
        Column() {
          Row() {
            Column() {
              Text(this.formatDuration(this.deepWorkData.deepWorkDuration))
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.primary_color'));
              Text('深度工作时长')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 });
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center);

            Column() {
              Text(this.deepWorkData.deepWorkSessions.toString())
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.success_color'));
              Text('深度工作次数')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 });
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center);

            Column() {
              Text(this.formatDuration(this.deepWorkData.avgDeepWorkDuration))
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.warning_color'));
              Text('平均每次时长')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 });
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center);
          }
          .width('100%')
          .margin({ bottom: 16 });

          Column() {
            Row() {
              Text('深度工作占比')
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .layoutWeight(1);
              Text(`${this.deepWorkData.deepWorkPercentage.toFixed(1)}%`)
                .fontSize(14)
                .fontColor($r('app.color.primary_color'));
            }
            .width('100%')
            .margin({ bottom: 8 });

            Row() {
              Row()
                .width(`${this.deepWorkData.deepWorkPercentage}%`)
                .height(12)
                .backgroundColor($r('app.color.primary_color'))
                .borderRadius(6);
              Row()
                .layoutWeight(1)
                .height(12)
                .backgroundColor($r('app.color.background_color'))
                .borderRadius(6);
            }
            .width('100%');
          }
          .width('100%');
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(16)
    .margin({ bottom: 20 });
  }

  @Builder
  buildFragmentedTimeSection() {
    Column() {
      Text('碎片化时间分析')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 16 });

      if (!this.fragmentedTimeData || this.fragmentedTimeData.totalRecords === 0) {
        Column() {
          Text('暂无数据')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'));
        }
        .width('100%')
        .height(100)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
      } else {
        Column() {
          Row() {
            Column() {
              Text(this.fragmentedTimeData.fragmentedRecords.toString())
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.secondary_color'));
              Text('碎片化任务数')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 });
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center);

            Column() {
              Text(`${this.fragmentedTimeData.fragmentedPercentage.toFixed(1)}%`)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.warning_color'));
              Text('碎片化占比')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 });
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center);

            Column() {
              Text(this.fragmentedTimeData.getAvgFragmentedDurationString())
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'));
              Text('平均碎片化时长')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 });
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center);
          }
          .width('100%')
          .margin({ bottom: 16 });

          if (this.fragmentedTimeData.timeSlots.length > 0) {
            Text('时间段分布')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ bottom: 12 });

            Column() {
              ForEach(this.fragmentedTimeData.timeSlots, (slot: TimeSlotData) => {
                Row() {
                  Text(slot.slot)
                    .fontSize(14)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1);

                  Column() {
                    Text(`${slot.count}次`)
                      .fontSize(14)
                      .fontColor($r('app.color.text_primary'));
                    Text(`平均${slot.getAvgDurationString()}`)
                      .fontSize(12)
                      .fontColor($r('app.color.text_secondary'));
                  }
                  .alignItems(HorizontalAlign.End);
                }
                .width('100%')
                .padding({ top: 8, bottom: 8 })
                .border({ width: { bottom: 1 }, color: $r('app.color.border_color') });
              });
            }
            .width('100%');
          }
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(16);
  }
}

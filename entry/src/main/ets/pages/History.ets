import common from '@ohos.app.ability.common';
import router from '@ohos.router';
import { ProjectDao } from '../database/ProjectDao';
import { TaskTypeDao } from '../database/TaskTypeDao';
import { TimeRecordDao } from '../database/TimeRecordDao';
import { Project } from '../model/Project';
import { TaskType } from '../model/TaskType';
import { TimeRecord } from '../model/TimeRecord';

@Entry
@Component
struct History {
  @State projects: Project[] = [];
  @State taskTypes: TaskType[] = [];
  @State selectedProjectId: number | null = null;
  @State selectedTaskTypeId: number | null = null;
  @State selectedDateRange: string = 'today';
  @State startTime: number = 0;
  @State endTime: number = 0;
  @State records: TimeRecord[] = [];
  private context: common.UIAbilityContext | null = null;

  async aboutToAppear(): Promise<void> {
    this.context = getContext(this) as common.UIAbilityContext;
    await this.loadProjects();
    await this.loadTaskTypes();
    this.updateDateRange();
    await this.loadRecords();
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
        this.startTime = 0;
        this.endTime = Date.now() + 24 * 60 * 60 * 1000;
    }
  }

  async loadRecords(): Promise<void> {
    this.records = await TimeRecordDao.getInstance().findWithFilters(
      this.selectedProjectId,
      this.selectedTaskTypeId,
      this.startTime,
      this.endTime
    );
  }

  async deleteRecord(id: number): Promise<void> {
    const success = await TimeRecordDao.getInstance().delete(id);
    if (success > 0) {
      await this.loadRecords();
    }
  }

  getProjectById(id: number): Project | undefined {
    return this.projects.find(p => p.id === id);
  }

  getTaskTypeById(id: number): TaskType | undefined {
    return this.taskTypes.find(t => t.id === id);
  }

  formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
  }

  formatTime(timestamp: number): string {
    const date = new Date(timestamp);
    return `${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`;
  }

  formatDuration(ms: number): string {
    const hours = Math.floor(ms / (1000 * 60 * 60));
    const minutes = Math.floor((ms % (1000 * 60 * 60)) / (1000 * 60));
    const seconds = Math.floor((ms % (1000 * 60)) / 1000);

    if (hours > 0) {
      return `${hours}小时${minutes}分钟`;
    } else if (minutes > 0) {
      return `${minutes}分钟${seconds}秒`;
    } else {
      return `${seconds}秒`;
    }
  }

  getTotalDuration(): number {
    return this.records.reduce((total, record) => total + record.duration, 0);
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

        Text('历史记录')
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

      this.buildSummarySection();

      this.buildRecordList();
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
            { value: '本月', icon: '' },
            { value: '全部', icon: '' }
          ])
            .selected(this.selectedDateRange === 'today' ? 0 : 
              this.selectedDateRange === 'thisWeek' ? 1 : 
              this.selectedDateRange === 'thisMonth' ? 2 : 3)
            .value(this.selectedDateRange === 'today' ? '今天' : 
              this.selectedDateRange === 'thisWeek' ? '本周' : 
              this.selectedDateRange === 'thisMonth' ? '本月' : '全部')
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
                case 3:
                  this.selectedDateRange = 'all';
                  break;
              }
              this.updateDateRange();
              this.loadRecords();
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
              this.loadRecords();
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
              this.loadRecords();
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
      Row() {
        Column() {
          Text(this.records.length.toString())
            .fontSize(20)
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
          Text(this.formatDuration(this.getTotalDuration()))
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.success_color'));
          Text('总时长')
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
  buildRecordList() {
    Column() {
      Text('记录列表')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 16 });

      if (this.records.length === 0) {
        Column() {
          Text('暂无记录')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'));
        }
        .width('100%')
        .height(200)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
      } else {
        List() {
          ForEach(this.records, (record: TimeRecord) => {
            ListItem() {
              Column() {
                Row() {
                  Column() {
                    Text(record.taskName)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor($r('app.color.text_primary'))
                      .margin({ bottom: 8 });

                    Row() {
                      const project = this.getProjectById(record.projectId);
                      const taskType = this.getTaskTypeById(record.taskTypeId);

                      if (project) {
                        Row() {
                          Text('')
                            .width(8)
                            .height(8)
                            .borderRadius(4)
                            .backgroundColor(project.color);
                          Text(project.name)
                            .fontSize(12)
                            .fontColor($r('app.color.text_secondary'))
                            .margin({ left: 4 });
                        }
                        .margin({ right: 12 });
                      }

                      if (taskType) {
                        Row() {
                          Text('')
                            .width(8)
                            .height(8)
                            .borderRadius(4)
                            .backgroundColor(taskType.color);
                          Text(taskType.name)
                            .fontSize(12)
                            .fontColor($r('app.color.text_secondary'))
                            .margin({ left: 4 });
                        }
                      }
                    }
                    .width('100%');
                  }
                  .layoutWeight(1);

                  Column() {
                    Text(this.formatDuration(record.duration))
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor($r('app.color.primary_color'));
                    Text(`${this.formatTime(record.startTime)} - ${this.formatTime(record.endTime)}`)
                      .fontSize(12)
                      .fontColor($r('app.color.text_secondary'))
                      .margin({ top: 4 });
                  }
                  .alignItems(HorizontalAlign.End);

                  Button({ type: ButtonType.Circle }) {
                    Text('删除')
                      .fontSize(10)
                      .fontColor(Color.White);
                  }
                  .width(44)
                  .height(44)
                  .backgroundColor($r('app.color.secondary_color'))
                  .margin({ left: 12 })
                  .onClick(() => {
                    this.deleteRecord(record.id);
                  });
                }
                .width('100%');

                if (record.description && record.description.trim().length > 0) {
                  Text(record.description)
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'))
                    .width('100%')
                    .margin({ top: 8 });
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor($r('app.color.card_background'))
              .borderRadius(12)
              .margin({ bottom: 12 });
            }
          });
        }
        .width('100%')
        .layoutWeight(1);
      }
    }
    .width('100%')
    .padding(20)
    .layoutWeight(1);
  }
}

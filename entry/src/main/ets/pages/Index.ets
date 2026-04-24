import common from '@ohos.app.ability.common';
import router from '@ohos.router';
import { DatabaseHelper } from '../database/DatabaseHelper';
import { ProjectDao } from '../database/ProjectDao';
import { TaskTypeDao } from '../database/TaskTypeDao';
import { TimeRecordDao } from '../database/TimeRecordDao';
import { Project } from '../model/Project';
import { TaskType } from '../model/TaskType';
import { TimeRecord } from '../model/TimeRecord';
import { TimerService } from '../service/TimerService';

@Entry
@Component
struct Index {
  @State isRunning: boolean = false;
  @State elapsedTime: number = 0;
  @State projects: Project[] = [];
  @State taskTypes: TaskType[] = [];
  @State todayRecords: TimeRecord[] = [];
  @State selectedProjectId: number = 0;
  @State selectedTaskTypeId: number = 0;
  @State taskName: string = '';
  private context: common.UIAbilityContext | null = null;
  private timerService: TimerService = TimerService.getInstance();

  async aboutToAppear(): Promise<void> {
    this.context = getContext(this) as common.UIAbilityContext;
    await DatabaseHelper.getInstance().initDatabase(this.context);

    await this.loadProjects();
    await this.loadTaskTypes();
    await this.loadTodayRecords();

    this.isRunning = this.timerService.isRunning();
    if (this.isRunning) {
      this.elapsedTime = this.timerService.getElapsedTime();
      this.startTickCallback();
    }
  }

  aboutToDisappear(): void {
    this.timerService.setOnTickCallback(null);
  }

  async loadProjects(): Promise<void> {
    this.projects = await ProjectDao.getInstance().findAll();
    if (this.projects.length > 0) {
      this.selectedProjectId = this.projects[0].id;
    }
  }

  async loadTaskTypes(): Promise<void> {
    this.taskTypes = await TaskTypeDao.getInstance().findAll();
    if (this.taskTypes.length > 0) {
      this.selectedTaskTypeId = this.taskTypes[0].id;
    }
  }

  async loadTodayRecords(): Promise<void> {
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const startTime = today.getTime();
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);
    const endTime = tomorrow.getTime();

    this.todayRecords = await TimeRecordDao.getInstance().findByDateRange(startTime, endTime);
  }

  startTickCallback(): void {
    this.timerService.setOnTickCallback((elapsedTime: number) => {
      this.elapsedTime = elapsedTime;
    });
  }

  startTimer(): void {
    if (!this.taskName.trim()) {
      return;
    }

    this.timerService.startTimer(
      this.selectedProjectId,
      this.selectedTaskTypeId,
      this.taskName.trim()
    );
    this.isRunning = true;
    this.elapsedTime = 0;
    this.startTickCallback();
  }

  async stopTimer(): Promise<void> {
    const success = await this.timerService.stopTimer();
    if (success) {
      this.isRunning = false;
      this.elapsedTime = 0;
      this.taskName = '';
      this.timerService.setOnTickCallback(null);
      await this.loadTodayRecords();
    }
  }

  formatTime(ms: number): string {
    return this.timerService.formatTime(ms);
  }

  getTotalTodayDuration(): number {
    return this.todayRecords.reduce((total, record) => total + record.duration, 0);
  }

  getTodayRecordCount(): number {
    return this.todayRecords.length;
  }

  build() {
    Column() {
      Column() {
        Text('时间记录')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 20, bottom: 20 });
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor($r('app.color.primary_color'))
      .height(80);

      Scroll() {
        Column() {
          if (this.isRunning) {
            this.buildRunningTimer();
          } else {
            this.buildTimerForm();
          }

          this.buildTodayOverview();

          this.buildRecentRecords();
        }
        .padding(20)
        .width('100%');
      }
      .layoutWeight(1)
      .width('100%');

      this.buildBottomNavigation();
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_color'));
  }

  @Builder
  buildRunningTimer() {
    Column() {
      Text('正在计时')
        .fontSize(18)
        .fontColor($r('app.color.text_secondary'))
        .margin({ bottom: 10 });

      Text(this.formatTime(this.elapsedTime))
        .fontSize(48)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary_color'))
        .margin({ bottom: 20 });

      Button('结束计时')
        .width('100%')
        .height(50)
        .backgroundColor($r('app.color.secondary_color'))
        .fontSize(18)
        .onClick(() => {
          this.stopTimer();
        });
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(16)
    .margin({ bottom: 20 })
    .alignItems(HorizontalAlign.Center);
  }

  @Builder
  buildTimerForm() {
    Column() {
      Text('开始计时')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 20 });

      Column() {
        Text('任务名称')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ bottom: 8 });

        TextInput({ text: this.taskName, placeholder: '请输入任务名称' })
          .width('100%')
          .height(48)
          .fontSize(16)
          .onChange((value: string) => {
            this.taskName = value;
          });
      }
      .margin({ bottom: 16 });

      Column() {
        Text('项目')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ bottom: 8 });

        Select(this.projects.map(project => {
          return { value: project.name, icon: '' };
        }))
          .selected(this.projects.findIndex(p => p.id === this.selectedProjectId))
          .value(this.projects.find(p => p.id === this.selectedProjectId)?.name || '')
          .width('100%')
          .height(48)
          .fontSize(16)
          .onSelect((index: number) => {
            if (this.projects[index]) {
              this.selectedProjectId = this.projects[index].id;
            }
          });
      }
      .margin({ bottom: 16 });

      Column() {
        Text('任务类型')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ bottom: 8 });

        Select(this.taskTypes.map(taskType => {
          return { value: taskType.name, icon: '' };
        }))
          .selected(this.taskTypes.findIndex(t => t.id === this.selectedTaskTypeId))
          .value(this.taskTypes.find(t => t.id === this.selectedTaskTypeId)?.name || '')
          .width('100%')
          .height(48)
          .fontSize(16)
          .onSelect((index: number) => {
            if (this.taskTypes[index]) {
              this.selectedTaskTypeId = this.taskTypes[index].id;
            }
          });
      }
      .margin({ bottom: 20 });

      Button('开始计时')
        .width('100%')
        .height(50)
        .backgroundColor($r('app.color.primary_color'))
        .fontSize(18)
        .enabled(this.taskName.trim().length > 0)
        .opacity(this.taskName.trim().length > 0 ? 1 : 0.5)
        .onClick(() => {
          this.startTimer();
        });
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(16)
    .margin({ bottom: 20 });
  }

  @Builder
  buildTodayOverview() {
    Column() {
      Text('今日概览')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 16 });

      Row() {
        Column() {
          Text(this.timerService.formatTime(this.getTotalTodayDuration()))
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary_color'));
          Text('总时长')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 });
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center);

        Column() {
          Text(this.getTodayRecordCount().toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.success_color'));
          Text('任务数')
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
  buildRecentRecords() {
    Column() {
      Row() {
        Text('今日记录')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1);

        Text('查看全部')
          .fontSize(14)
          .fontColor($r('app.color.primary_color'))
          .onClick(() => {
            router.pushUrl({ url: 'pages/History' });
          });
      }
      .width('100%')
      .margin({ bottom: 16 });

      if (this.todayRecords.length === 0) {
        Column() {
          Text('暂无记录')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'));
        }
        .width('100%')
        .height(100)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
      } else {
        List() {
          ForEach(this.todayRecords.slice(0, 5), (record: TimeRecord) => {
            ListItem() {
              Column() {
                Row() {
                  Text(record.taskName)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1);

                  Text(record.getDurationString())
                    .fontSize(14)
                    .fontColor($r('app.color.primary_color'));
                }
                .width('100%')
                .margin({ bottom: 8 });

                Row() {
                  Text(`${record.getStartTimeString()} - ${record.getEndTimeString()}`)
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'));
                }
                .width('100%');
              }
              .width('100%')
              .padding({ top: 12, bottom: 12, left: 0, right: 0 });
            }
          });
        }
        .width('100%')
        .height(Math.min(this.todayRecords.length * 80, 400));
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(16);
  }

  @Builder
  buildBottomNavigation() {
    Row() {
      Column() {
        Text('首页')
          .fontSize(12)
          .fontColor($r('app.color.primary_color'));
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
      .padding({ top: 10, bottom: 10 });

      Column() {
        Button({ type: ButtonType.Circle }) {
          Text('+')
            .fontSize(24)
            .fontColor(Color.White);
        }
        .width(56)
        .height(56)
        .backgroundColor($r('app.color.primary_color'))
        .onClick(() => {
          router.pushUrl({ url: 'pages/AddRecord' });
        });
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center);

      Column() {
        Text('统计')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .onClick(() => {
            router.pushUrl({ url: 'pages/Statistics' });
          });
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
      .padding({ top: 10, bottom: 10 });
    }
    .width('100%')
    .height(80)
    .backgroundColor($r('app.color.card_background'))
    .justifyContent(FlexAlign.SpaceEvenly);
  }
}

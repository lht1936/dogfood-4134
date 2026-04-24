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
struct AddRecord {
  @State projects: Project[] = [];
  @State taskTypes: TaskType[] = [];
  @State selectedProjectId: number = 0;
  @State selectedTaskTypeId: number = 0;
  @State taskName: string = '';
  @State description: string = '';
  @State startTime: number = Date.now();
  @State endTime: number = Date.now();
  @State startTimeText: string = '';
  @State endTimeText: string = '';
  private context: common.UIAbilityContext | null = null;

  async aboutToAppear(): Promise<void> {
    this.context = getContext(this) as common.UIAbilityContext;
    await this.loadProjects();
    await this.loadTaskTypes();
    this.updateTimeTexts();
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

  updateTimeTexts(): void {
    const startDate = new Date(this.startTime);
    const endDate = new Date(this.endTime);
    
    this.startTimeText = `${startDate.getFullYear()}-${String(startDate.getMonth() + 1).padStart(2, '0')}-${String(startDate.getDate()).padStart(2, '0')} ${String(startDate.getHours()).padStart(2, '0')}:${String(startDate.getMinutes()).padStart(2, '0')}`;
    
    this.endTimeText = `${endDate.getFullYear()}-${String(endDate.getMonth() + 1).padStart(2, '0')}-${String(endDate.getDate()).padStart(2, '0')} ${String(endDate.getHours()).padStart(2, '0')}:${String(endDate.getMinutes()).padStart(2, '0')}`;
  }

  async saveRecord(): Promise<void> {
    if (!this.taskName.trim()) {
      return;
    }

    if (this.endTime <= this.startTime) {
      return;
    }

    const record = TimeRecord.create(
      this.selectedProjectId,
      this.selectedTaskTypeId,
      this.taskName.trim(),
      this.startTime,
      this.endTime,
      this.description.trim()
    );

    const recordId = await TimeRecordDao.getInstance().insert(record);
    if (recordId > 0) {
      router.back();
    }
  }

  build() {
    Column() {
      Row() {
        Button({ type: ButtonType.Normal, stateEffect: true }) {
          Text('取消')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'));
        }
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          router.back();
        });

        Text('添加记录')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center);

        Button({ type: ButtonType.Normal, stateEffect: true }) {
          Text('保存')
            .fontSize(16)
            .fontColor($r('app.color.primary_color'));
        }
        .backgroundColor(Color.Transparent)
        .enabled(this.taskName.trim().length > 0 && this.endTime > this.startTime)
        .opacity(this.taskName.trim().length > 0 && this.endTime > this.startTime ? 1 : 0.5)
        .onClick(() => {
          this.saveRecord();
        });
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.card_background'))
      .alignItems(VerticalAlign.Center);

      Scroll() {
        Column() {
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
          .margin({ bottom: 20 });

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
          .margin({ bottom: 20 });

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

          Column() {
            Text('开始时间')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ bottom: 8 });

            Text(this.startTimeText)
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .width('100%')
              .height(48)
              .padding({ left: 16, right: 16 })
              .backgroundColor($r('app.color.background_color'))
              .borderRadius(8)
              .textAlign(TextAlign.Start)
              .onClick(() => {
                const now = Date.now();
                const oneHourAgo = now - 60 * 60 * 1000;
                this.startTime = oneHourAgo;
                this.updateTimeTexts();
              });
          }
          .margin({ bottom: 20 });

          Column() {
            Text('结束时间')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ bottom: 8 });

            Text(this.endTimeText)
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .width('100%')
              .height(48)
              .padding({ left: 16, right: 16 })
              .backgroundColor($r('app.color.background_color'))
              .borderRadius(8)
              .textAlign(TextAlign.Start)
              .onClick(() => {
                const now = Date.now();
                this.endTime = now;
                this.updateTimeTexts();
              });
          }
          .margin({ bottom: 20 });

          Column() {
            Text('描述（可选）')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ bottom: 8 });

            TextArea({ text: this.description, placeholder: '请输入任务描述' })
              .width('100%')
              .height(120)
              .fontSize(16)
              .onChange((value: string) => {
                this.description = value;
              });
          }
          .margin({ bottom: 20 });

          if (this.endTime > this.startTime) {
            Column() {
              Text('预计时长')
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .margin({ bottom: 8 });

              const duration = this.endTime - this.startTime;
              const hours = Math.floor(duration / (1000 * 60 * 60));
              const minutes = Math.floor((duration % (1000 * 60 * 60)) / (1000 * 60));

              Text(hours > 0 ? `${hours}小时${minutes}分钟` : `${minutes}分钟`)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.primary_color'));
            }
            .width('100%')
            .padding(20)
            .backgroundColor($r('app.color.background_color'))
            .borderRadius(16)
            .alignItems(HorizontalAlign.Center);
          }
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
}

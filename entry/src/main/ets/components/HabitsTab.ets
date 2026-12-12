import { Habit, habitMeta } from '../model/HabitModel';
import { WaterLimit } from '../model/WaterModel';
import { Theme } from '../utils/Theme';
import { NumberStepper } from './NumberStepper';

@Component
export struct HabitsTab {
  @Prop waterGoal: number = WaterLimit.DEFAULT_GOAL;
  @Prop habits: Habit[] = [];
  onGoalChange: (value: number) => void = (value: number): void => {
    if (value < 0) {
      return;
    }
  };
  onEdit: (id: string) => void = (id: string): void => {
    if (id.length === 0) {
      return;
    }
  };
  onAdd: () => void = (): void => {
  };

  build() {
    Column() {
      Scroll() {
        Column() {
          Text('习惯')
            .width('100%')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.ink)
          Text('把想坚持的事放在这里')
            .width('100%')
            .fontSize(13)
            .fontColor(Theme.muted)
            .margin({ top: 4 })

          Column() {
            Text('每日饮水目标')
              .width('100%')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(Theme.ink)
            Text('进度环和喝水习惯共用这个数')
              .width('100%')
              .fontSize(12)
              .fontColor(Theme.muted)
              .margin({ top: 4, bottom: 12 })
            NumberStepper({
              value: this.waterGoal,
              min: WaterLimit.MIN_GOAL,
              max: WaterLimit.MAX_GOAL,
              step: WaterLimit.GOAL_STEP,
              unit: 'ml',
              onCommit: (next: number): void => this.onGoalChange(next)
            })
          }
          .width('100%')
          .padding(16)
          .margin({ top: 18 })
          .alignItems(HorizontalAlign.Start)
          .backgroundColor(Theme.card)
          .borderRadius(18)
          .border({ width: 1, color: Theme.line })

          if (this.habits.length === 0) {
            Text('还没有习惯')
              .width('100%')
              .fontSize(14)
              .fontColor(Theme.muted)
              .margin({ top: 18 })
          } else {
            Column() {
              ForEach(this.habits, (item: Habit) => {
                this.habitRow(item)
              }, (item: Habit) => item.id)
            }
            .width('100%')
            .margin({ top: 16 })
          }
        }
        .width('100%')
        .padding({
          left: 20,
          right: 20,
          top: 12,
          bottom: 12
        })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .align(Alignment.TopStart)

      Column() {
        Row() {
          Text('添加习惯')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(Theme.card)
        }
        .width('100%')
        .height(48)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(Theme.ink)
        .borderRadius(24)
        .onClick(() => {
          this.onAdd();
        })
      }
      .width('100%')
      .padding({
        left: 20,
        right: 20,
        bottom: 12
      })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  habitRow(habit: Habit) {
    Row() {
      Text(habit.icon)
        .fontSize(20)
        .width(40)
        .height(40)
        .textAlign(TextAlign.Center)
        .backgroundColor(Theme.paper)
        .borderRadius(12)
      Column() {
        Text(habit.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(Theme.ink)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(habitMeta(habit))
          .fontSize(12)
          .fontColor(Theme.muted)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 })
      Text('编辑')
        .fontSize(13)
        .fontColor(Theme.water)
    }
    .width('100%')
    .padding(14)
    .margin({ bottom: 10 })
    .backgroundColor(Theme.card)
    .borderRadius(16)
    .border({ width: 1, color: Theme.line })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.onEdit(habit.id);
    })
  }
}

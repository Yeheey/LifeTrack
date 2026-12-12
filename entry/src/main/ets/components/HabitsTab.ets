import { Habit, habitMeta } from '../model/HabitModel';
import { WaterLimit } from '../model/WaterModel';
import { Layout } from '../utils/Layout';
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
            .fontSize(Layout.fontHeadline)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.ink)
          Text('把想坚持的事放在这里')
            .width('100%')
            .fontSize(Layout.fontBody)
            .fontColor(Theme.muted)
            .margin({ top: Layout.space4 })

          Column() {
            Text('每日饮水目标')
              .width('100%')
              .fontSize(Layout.fontSubtitle)
              .fontWeight(FontWeight.Medium)
              .fontColor(Theme.ink)
            Text('进度环和喝水习惯共用这个数')
              .width('100%')
              .fontSize(Layout.fontCaption)
              .fontColor(Theme.muted)
              .margin({ top: Layout.space4, bottom: Layout.space12 })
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
          .padding(Layout.space16)
          .margin({ top: Layout.space16 })
          .alignItems(HorizontalAlign.Start)
          .backgroundColor(Theme.card)
          .borderRadius(Layout.radius16)
          .border({ width: 1, color: Theme.line })

          if (this.habits.length === 0) {
            Text('还没有习惯')
              .width('100%')
              .fontSize(Layout.fontBody)
              .fontColor(Theme.muted)
              .margin({ top: Layout.space16 })
          } else {
            GridRow({
              columns: { xs: 4, sm: 4, md: 8, lg: 12, xl: 12, xxl: 12 },
              gutter: { x: Layout.space12, y: Layout.space12 },
              breakpoints: { reference: BreakpointsReference.ComponentSize }
            }) {
              ForEach(this.habits, (item: Habit) => {
                GridCol({ span: { xs: 4, sm: 4, md: 4, lg: 6, xl: 6, xxl: 4 } }) {
                  this.habitRow(item)
                }
              }, (item: Habit) => item.id)
            }
            .width('100%')
            .margin({ top: Layout.space16 })
          }
        }
        .width('100%')
        .constraintSize({ maxWidth: Layout.contentMax })
        .padding({
          left: Layout.space16,
          right: Layout.space16,
          top: Layout.space16,
          bottom: Layout.space12
        })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .align(Alignment.Top)

      Column() {
        Row() {
          Text('添加习惯')
            .fontSize(Layout.fontSubtitle)
            .fontWeight(FontWeight.Medium)
            .fontColor(Theme.card)
        }
        .width('100%')
        .constraintSize({ maxWidth: Layout.controlMax })
        .height(Layout.button)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(Theme.ink)
        .borderRadius(Layout.radius20)
        .onClick(() => {
          this.onAdd();
        })
      }
      .width('100%')
      .constraintSize({ maxWidth: Layout.contentMax })
      .padding({
        left: Layout.space16,
        right: Layout.space16,
        top: Layout.space8,
        bottom: Layout.space12
      })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  habitRow(habit: Habit) {
    Row() {
      Text(habit.icon)
        .fontSize(20)
        .width(Layout.touch)
        .height(Layout.touch)
        .textAlign(TextAlign.Center)
        .backgroundColor(Theme.paper)
        .borderRadius(Layout.radius12)
      Column() {
        Text(habit.name)
          .fontSize(Layout.fontSubtitle)
          .fontWeight(FontWeight.Medium)
          .fontColor(Theme.ink)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(habitMeta(habit))
          .fontSize(Layout.fontCaption)
          .fontColor(Theme.muted)
          .margin({ top: Layout.space4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: Layout.space12 })
      Text('编辑')
        .fontSize(Layout.fontBody)
        .fontColor(Theme.water)
        .constraintSize({ minHeight: Layout.touch })
        .padding({ left: Layout.space8 })
    }
    .width('100%')
    .padding(Layout.space16)
    .backgroundColor(Theme.card)
    .borderRadius(Layout.radius16)
    .border({ width: 1, color: Theme.line })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.onEdit(habit.id);
    })
  }
}

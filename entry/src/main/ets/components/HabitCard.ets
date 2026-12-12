import { Habit, HabitType, habitHint } from '../model/HabitModel';
import { Layout } from '../utils/Layout';
import { Theme } from '../utils/Theme';

@Component
export struct HabitCard {
  @Prop habit: Habit = new Habit();
  @Prop action: string = 'check';
  onToggle: () => void = (): void => {
  };
  onStep: (delta: number) => void = (delta: number): void => {
    if (delta === 0) {
      return;
    }
  };

  private barValue(): number {
    if (this.habit.currentCount < 0) {
      return 0;
    }
    if (this.habit.currentCount > this.habit.targetCount) {
      return this.habit.targetCount;
    }
    return this.habit.currentCount;
  }

  private safeTarget(): number {
    if (this.habit.targetCount <= 0) {
      return 1;
    }
    return this.habit.targetCount;
  }

  build() {
    Row() {
      Column()
        .width(4)
        .height(48)
        .borderRadius(2)
        .backgroundColor(this.habit.color)
      Column() {
        Text(this.habit.name)
          .fontSize(Layout.fontSubtitle)
          .fontWeight(FontWeight.Medium)
          .fontColor(Theme.ink)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(habitHint(this.habit))
          .fontSize(Layout.fontCaption)
          .fontColor(Theme.muted)
          .maxLines(2)
          .margin({ top: Layout.space4 })
        Progress({ value: this.barValue(), total: this.safeTarget(), type: ProgressType.Linear })
          .width('100%')
          .height(6)
          .color(this.habit.isDoneToday ? Theme.good : this.habit.color)
          .backgroundColor(Theme.track)
          .style({ strokeWidth: 6 })
          .margin({ top: Layout.space8 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: Layout.space12, right: Layout.space8 })

      if (this.action === 'step') {
        this.stepper()
      } else if (this.action === 'check') {
        this.checkButton()
      } else if (this.habit.type === HabitType.WATER) {
        Text('饮水')
          .fontSize(Layout.fontCaption)
          .fontColor(Theme.water)
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding(Layout.space16)
    .margin({ bottom: Layout.space12 })
    .backgroundColor(this.habit.isDoneToday ? Theme.goodSoft : Theme.card)
    .borderRadius(Layout.radius16)
    .border({
      width: 1,
      color: this.habit.isDoneToday ? Theme.goodLine : Theme.line
    })
    .onClick(() => {
      if (this.action !== 'check') {
        return;
      }
      this.onToggle();
    })
  }

  @Builder
  checkButton() {
    Text(this.habit.isDoneToday ? '撤销' : '打卡')
      .fontSize(Layout.fontBody)
      .fontColor(this.habit.isDoneToday ? Theme.good : Theme.card)
      .textAlign(TextAlign.Center)
      .constraintSize({ minWidth: 64, minHeight: Layout.touch })
      .padding({
        left: Layout.space16,
        right: Layout.space16
      })
      .backgroundColor(this.habit.isDoneToday ? Theme.card : this.habit.color)
      .borderRadius(Layout.radius20)
      .onClick(() => {
        this.onToggle();
      })
  }

  @Builder
  stepper() {
    Row() {
      Text('−')
        .fontSize(18)
        .fontColor(Theme.ink)
        .width(Layout.touch)
        .height(Layout.touch)
        .textAlign(TextAlign.Center)
        .backgroundColor(Theme.paper)
        .borderRadius(Layout.radius20)
        .onClick(() => {
          this.onStep(-1);
        })
      Text(`${this.habit.currentCount}`)
        .fontSize(Layout.fontBody)
        .fontColor(Theme.ink)
        .width(28)
        .textAlign(TextAlign.Center)
      Text('+')
        .fontSize(18)
        .fontColor(Theme.ink)
        .width(Layout.touch)
        .height(Layout.touch)
        .textAlign(TextAlign.Center)
        .backgroundColor(Theme.paper)
        .borderRadius(Layout.radius20)
        .onClick(() => {
          this.onStep(1);
        })
    }
  }
}

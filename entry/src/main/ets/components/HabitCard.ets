import { Habit, HabitType, habitHint } from '../model/HabitModel';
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
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(Theme.ink)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(habitHint(this.habit))
          .fontSize(12)
          .fontColor(Theme.muted)
          .maxLines(2)
          .margin({ top: 4 })
        Progress({ value: this.barValue(), total: this.safeTarget(), type: ProgressType.Linear })
          .width('100%')
          .height(6)
          .color(this.habit.isDoneToday ? Theme.good : this.habit.color)
          .backgroundColor(Theme.track)
          .style({ strokeWidth: 6 })
          .margin({ top: 10 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12, right: 8 })

      if (this.action === 'step') {
        this.stepper()
      } else if (this.action === 'check') {
        this.checkButton()
      } else if (this.habit.type === HabitType.WATER) {
        Text('饮水')
          .fontSize(12)
          .fontColor(Theme.water)
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding(14)
    .margin({ bottom: 12 })
    .backgroundColor(this.habit.isDoneToday ? Theme.goodSoft : Theme.card)
    .borderRadius(18)
    .border({
      width: 1,
      color: this.habit.isDoneToday ? '#D5E8DC' : Theme.line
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
      .fontSize(13)
      .fontColor(this.habit.isDoneToday ? Theme.good : Theme.card)
      .padding({
        left: 14,
        right: 14,
        top: 8,
        bottom: 8
      })
      .backgroundColor(this.habit.isDoneToday ? Theme.card : this.habit.color)
      .borderRadius(16)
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
        .width(32)
        .height(32)
        .textAlign(TextAlign.Center)
        .backgroundColor(Theme.paper)
        .borderRadius(16)
        .onClick(() => {
          this.onStep(-1);
        })
      Text(`${this.habit.currentCount}`)
        .fontSize(14)
        .fontColor(Theme.ink)
        .width(28)
        .textAlign(TextAlign.Center)
      Text('+')
        .fontSize(18)
        .fontColor(Theme.ink)
        .width(32)
        .height(32)
        .textAlign(TextAlign.Center)
        .backgroundColor(Theme.paper)
        .borderRadius(16)
        .onClick(() => {
          this.onStep(1);
        })
    }
  }
}

import { Habit, HabitType } from '../model/HabitModel';
import { Theme } from '../utils/Theme';
import { HabitCard } from './HabitCard';
import { ProgressRing } from './ProgressRing';

@Component
export struct DashboardTab {
  @Prop greeting: string = '';
  @Prop dateLabel: string = '';
  @Prop todayWater: number = 0;
  @Prop waterGoal: number = 2000;
  @Prop ringColor: string = Theme.water;
  @Prop habits: Habit[] = [];
  onAddWater: (amount: number) => void = (amount: number): void => {
    if (amount === 0) {
      return;
    }
  };
  onToggle: (id: string) => void = (id: string): void => {
    if (id.length === 0) {
      return;
    }
  };
  onStep: (id: string, delta: number) => void = (id: string, delta: number): void => {
    if (id.length === 0 || delta === 0) {
      return;
    }
  };

  private doneCount(): number {
    let count = 0;
    for (let i = 0; i < this.habits.length; i++) {
      if (!this.habits[i].isDoneToday) {
        continue;
      }
      count += 1;
    }
    return count;
  }

  private waterCaption(): string {
    if (this.waterGoal <= 0) {
      return '先设一个饮水目标';
    }
    if (this.todayWater >= this.waterGoal) {
      return '今天的水喝够了';
    }
    return `还差 ${this.waterGoal - this.todayWater} ml`;
  }

  private actionOf(habit: Habit): string {
    if (habit.type === HabitType.WATER) {
      return 'none';
    }
    if (habit.targetCount > 1) {
      return 'step';
    }
    return 'check';
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Text('生活轨迹')
            .fontSize(13)
            .fontColor(Theme.water)
            .letterSpacing(1)
          Blank()
          Text(this.dateLabel)
            .fontSize(12)
            .fontColor(Theme.muted)
        }
        .width('100%')

        Text(this.greeting)
          .width('100%')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)
          .margin({ top: 6 })

        Column() {
          Text('今日饮水')
            .width('100%')
            .fontSize(13)
            .fontColor(Theme.muted)
          ProgressRing({
            current: this.todayWater,
            total: this.waterGoal,
            color: this.ringColor
          })
            .margin({ top: 8 })
          Text(this.waterCaption())
            .fontSize(13)
            .fontColor(Theme.muted)
            .margin({ top: 8 })
          Row() {
            this.waterButton('+150', 150, false)
            this.waterButton('+250', 250, true)
            this.waterButton('+500', 500, false)
            this.waterButton('−250', -250, false)
          }
          .width('100%')
          .margin({ top: 16 })
        }
        .width('100%')
        .padding(18)
        .margin({ top: 18 })
        .alignItems(HorizontalAlign.Center)
        .backgroundColor(Theme.card)
        .borderRadius(24)
        .border({ width: 1, color: Theme.line })

        Row() {
          Text('今日习惯')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.ink)
          Blank()
          Text(`${this.doneCount()}/${this.habits.length}`)
            .fontSize(13)
            .fontColor(Theme.muted)
        }
        .width('100%')
        .margin({ top: 22, bottom: 12 })

        if (this.habits.length === 0) {
          Text('还没有习惯。到「习惯」页添加一个。')
            .width('100%')
            .fontSize(14)
            .fontColor(Theme.muted)
        } else {
          ForEach(this.habits, (item: Habit) => {
            HabitCard({
              habit: item,
              action: this.actionOf(item),
              onToggle: (): void => this.onToggle(item.id),
              onStep: (delta: number): void => this.onStep(item.id, delta)
            })
          }, (item: Habit) => item.id)
        }
      }
      .width('100%')
      .padding({
        left: 20,
        right: 20,
        top: 12,
        bottom: 24
      })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .align(Alignment.TopStart)
  }

  @Builder
  waterButton(label: string, amount: number, primary: boolean) {
    Text(label)
      .fontSize(14)
      .fontWeight(FontWeight.Medium)
      .fontColor(primary ? Theme.card : Theme.water)
      .textAlign(TextAlign.Center)
      .height(40)
      .layoutWeight(1)
      .margin({ left: 3, right: 3 })
      .backgroundColor(primary ? this.ringColor : Theme.waterSoft)
      .borderRadius(20)
      .onClick(() => {
        this.onAddWater(amount);
      })
  }
}

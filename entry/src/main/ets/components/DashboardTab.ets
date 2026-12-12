import { Habit, HabitType } from '../model/HabitModel';
import { Layout } from '../utils/Layout';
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
            .fontSize(Layout.fontBody)
            .fontColor(Theme.water)
          Blank()
          Text(this.dateLabel)
            .fontSize(Layout.fontCaption)
            .fontColor(Theme.muted)
        }
        .width('100%')

        Text(this.greeting)
          .width('100%')
          .fontSize(Layout.fontHeadline)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)
          .margin({ top: Layout.space8 })

        GridRow({
          columns: { xs: 4, sm: 4, md: 8, lg: 12, xl: 12, xxl: 12 },
          gutter: { x: Layout.space16, y: Layout.space16 },
          breakpoints: { reference: BreakpointsReference.ComponentSize }
        }) {
          GridCol({ span: { xs: 4, sm: 4, md: 4, lg: 5, xl: 4, xxl: 4 } }) {
            this.waterCard()
          }
          GridCol({ span: { xs: 4, sm: 4, md: 4, lg: 7, xl: 8, xxl: 8 } }) {
            this.habitList()
          }
        }
        .width('100%')
        .margin({ top: Layout.space16 })
      }
      .width('100%')
      .constraintSize({ maxWidth: Layout.contentMax })
      .padding({
        left: Layout.space16,
        right: Layout.space16,
        top: Layout.space16,
        bottom: Layout.space24
      })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .align(Alignment.Top)
  }

  @Builder
  waterCard() {
    Column() {
      Text('今日饮水')
        .width('100%')
        .fontSize(Layout.fontBody)
        .fontColor(Theme.muted)
      ProgressRing({
        current: this.todayWater,
        total: this.waterGoal,
        color: this.ringColor
      })
        .margin({ top: Layout.space12 })
      Text(this.waterCaption())
        .fontSize(Layout.fontBody)
        .fontColor(Theme.muted)
        .margin({ top: Layout.space8 })
      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
        this.waterButton('+150', 150, false)
        this.waterButton('+250', 250, true)
        this.waterButton('+500', 500, false)
        this.waterButton('−250', -250, false)
      }
      .width('100%')
      .margin({ top: Layout.space8 })
    }
    .width('100%')
    .padding(Layout.space16)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(Theme.card)
    .borderRadius(Layout.radius16)
    .border({ width: 1, color: Theme.line })
  }

  @Builder
  habitList() {
    Column() {
      Row() {
        Text('今日习惯')
          .fontSize(Layout.fontTitle)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)
        Blank()
        Text(`${this.doneCount()}/${this.habits.length}`)
          .fontSize(Layout.fontBody)
          .fontColor(Theme.muted)
      }
      .width('100%')
      .margin({ bottom: Layout.space12 })

      if (this.habits.length === 0) {
        Text('还没有习惯。到「习惯」页添加一个。')
          .width('100%')
          .fontSize(Layout.fontBody)
          .fontColor(Theme.muted)
          .padding({ top: Layout.space8, bottom: Layout.space8 })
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
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  waterButton(label: string, amount: number, primary: boolean) {
    Text(label)
      .fontSize(Layout.fontBody)
      .fontWeight(FontWeight.Medium)
      .fontColor(primary ? Theme.card : Theme.water)
      .textAlign(TextAlign.Center)
      .height(Layout.touch)
      .width('48%')
      .margin({ top: Layout.space8 })
      .backgroundColor(primary ? this.ringColor : Theme.waterSoft)
      .borderRadius(Layout.radius20)
      .onClick(() => {
        this.onAddWater(amount);
      })
  }
}

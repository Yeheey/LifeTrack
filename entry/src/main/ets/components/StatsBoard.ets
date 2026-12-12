import { DayMark, HabitStat } from '../model/StatsModel';
import { weekdayLabels } from '../utils/DateUtil';
import { Layout } from '../utils/Layout';
import { Theme } from '../utils/Theme';

@Component
export struct StatsBoard {
  @Prop rangeMode: string = 'week';
  @Prop label: string = '';
  @Prop completionRate: number = 0;
  @Prop waterRate: number = 0;
  @Prop bestStreak: number = 0;
  @Prop days: DayMark[] = [];
  @Prop habitStats: HabitStat[] = [];
  onWeek: () => void = (): void => {
  };
  onMonth: () => void = (): void => {
  };

  private calendarHeight(): number {
    if (this.days.length === 0) {
      return 0;
    }
    const rows = Math.ceil(this.days.length / 7);
    const cell = Layout.touch;
    if (rows <= 1) {
      return cell;
    }
    return rows * cell + (rows - 1) * Layout.space8;
  }

  private dayColor(item: DayMark): string {
    if (item.isPadding) {
      return Theme.clear;
    }
    if (item.isFuture || item.isBeforeStart) {
      return Theme.future;
    }
    if (item.isToday && item.ratio < 1) {
      return Theme.todaySoft;
    }
    if (item.ratio >= 1) {
      return Theme.good;
    }
    if (item.ratio > 0) {
      return Theme.partial;
    }
    return Theme.track;
  }

  private dayTextColor(item: DayMark): string {
    if (item.ratio >= 1 && !item.isFuture && !item.isBeforeStart && !item.isPadding) {
      return Theme.card;
    }
    return Theme.ink;
  }

  build() {
    Scroll() {
      Column() {
        Text('复盘')
          .width('100%')
          .fontSize(Layout.fontHeadline)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)
        Text('完成率只统计已经开始的日子')
          .width('100%')
          .fontSize(Layout.fontBody)
          .fontColor(Theme.muted)
          .margin({ top: Layout.space4 })

        Row() {
          this.rangeChip('本周', 'week')
          this.rangeChip('本月', 'month')
        }
        .width('100%')
        .constraintSize({ maxWidth: Layout.controlMax })
        .height(Layout.touch)
        .padding(Layout.space4)
        .margin({ top: Layout.space16 })
        .backgroundColor(Theme.line)
        .borderRadius(Layout.radius20)

        GridRow({
          columns: { xs: 4, sm: 4, md: 8, lg: 12, xl: 12, xxl: 12 },
          gutter: { x: Layout.space16, y: Layout.space16 },
          breakpoints: { reference: BreakpointsReference.ComponentSize }
        }) {
          GridCol({ span: { xs: 4, sm: 4, md: 8, lg: 7, xl: 7, xxl: 7 } }) {
            this.calendarBlock()
          }
          GridCol({ span: { xs: 4, sm: 4, md: 8, lg: 5, xl: 5, xxl: 5 } }) {
            this.habitBlock()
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
  calendarBlock() {
    Column() {
      Text(this.label)
        .width('100%')
        .fontSize(Layout.fontBody)
        .fontColor(Theme.muted)

      Row() {
        this.metric('完成率', `${this.completionRate}%`)
        this.metric('饮水达标', `${this.waterRate}%`)
        this.metric('最长连续', `${this.bestStreak}天`)
      }
      .width('100%')
      .margin({ top: Layout.space12 })

      Text('连续天数看到昨天为止；今天完成后会计入今天。漏打一天就重新开始。')
        .width('100%')
        .fontSize(Layout.fontCaption)
        .fontColor(Theme.muted)
        .margin({ top: Layout.space12 })

      Grid() {
        ForEach(weekdayLabels(), (label: string) => {
          GridItem() {
            Text(label)
              .width('100%')
              .fontSize(Layout.fontCaption)
              .fontColor(Theme.muted)
              .textAlign(TextAlign.Center)
          }
        }, (label: string) => label)
      }
      .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
      .width('100%')
      .height(20)
      .margin({ top: Layout.space16 })

      Grid() {
        ForEach(this.days, (item: DayMark, index: number) => {
          GridItem() {
            this.dayCell(item)
          }
        }, (item: DayMark, index: number) => `${index}_${item.date}`)
      }
      .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
      .columnsGap(Layout.space8)
      .rowsGap(Layout.space8)
      .width('100%')
      .height(this.calendarHeight())

      Flex({ wrap: FlexWrap.Wrap }) {
        this.legend(Theme.good, '全完成')
        this.legend(Theme.partial, '部分')
        this.legend(Theme.track, '未完成')
        this.legend(Theme.future, '未开始')
      }
      .width('100%')
      .margin({ top: Layout.space12 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  habitBlock() {
    Column() {
      Text('各习惯')
        .width('100%')
        .fontSize(Layout.fontTitle)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.ink)
        .margin({ bottom: Layout.space12 })

      if (this.habitStats.length === 0) {
        Text('还没有可统计的习惯')
          .width('100%')
          .fontSize(Layout.fontBody)
          .fontColor(Theme.muted)
      } else {
        ForEach(this.habitStats, (item: HabitStat) => {
          this.statRow(item)
        }, (item: HabitStat) => item.id)
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  rangeChip(title: string, mode: string) {
    Text(title)
      .fontSize(Layout.fontBody)
      .fontWeight(this.rangeMode === mode ? FontWeight.Medium : FontWeight.Normal)
      .fontColor(this.rangeMode === mode ? Theme.card : Theme.ink)
      .textAlign(TextAlign.Center)
      .layoutWeight(1)
      .height(32)
      .borderRadius(Layout.radius16)
      .backgroundColor(this.rangeMode === mode ? Theme.ink : Theme.clear)
      .onClick(() => {
        if (mode === 'month') {
          this.onMonth();
          return;
        }
        this.onWeek();
      })
  }

  @Builder
  metric(title: string, value: string) {
    Column() {
      Text(value)
        .fontSize(Layout.fontTitle)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.ink)
        .maxLines(1)
      Text(title)
        .fontSize(Layout.fontCaption)
        .fontColor(Theme.muted)
        .margin({ top: Layout.space4 })
        .maxLines(1)
    }
    .layoutWeight(1)
    .padding({ top: Layout.space12, bottom: Layout.space12, left: Layout.space4, right: Layout.space4 })
    .margin({ left: Layout.space4, right: Layout.space4 })
    .backgroundColor(Theme.card)
    .borderRadius(Layout.radius12)
    .border({ width: 1, color: Theme.line })
  }

  @Builder
  dayCell(item: DayMark) {
    Text(item.isPadding ? '' : item.label)
      .fontSize(Layout.fontBody)
      .fontWeight(item.isToday ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(this.dayTextColor(item))
      .width('100%')
      .height(Layout.touch)
      .textAlign(TextAlign.Center)
      .borderRadius(Layout.radius8)
      .backgroundColor(this.dayColor(item))
      .border({
        width: item.isToday ? 1 : 0,
        color: Theme.ink
      })
  }

  @Builder
  legend(color: string, title: string) {
    Row() {
      Column()
        .width(8)
        .height(8)
        .borderRadius(4)
        .backgroundColor(color)
      Text(title)
        .fontSize(Layout.fontCaption)
        .fontColor(Theme.muted)
        .margin({ left: Layout.space4 })
    }
    .margin({ right: Layout.space12, bottom: Layout.space4 })
  }

  @Builder
  statRow(item: HabitStat) {
    Column() {
      Row() {
        Text(item.icon)
          .fontSize(18)
        Text(item.name)
          .fontSize(Layout.fontSubtitle)
          .fontColor(Theme.ink)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ left: Layout.space8 })
        Text(item.streak > 0 ? `连续 ${item.streak} 天` : '还没连续')
          .fontSize(Layout.fontCaption)
          .fontColor(Theme.muted)
        Text(`${item.rate}%`)
          .fontSize(Layout.fontSubtitle)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)
          .margin({ left: Layout.space8 })
      }
      .width('100%')
      Text(item.totalDays === 0 ? '这段时间还没开始' : `${item.doneDays}/${item.totalDays} 天`)
        .width('100%')
        .fontSize(Layout.fontCaption)
        .fontColor(Theme.muted)
        .margin({ top: Layout.space8 })
      Progress({ value: item.rate, total: 100, type: ProgressType.Linear })
        .width('100%')
        .height(6)
        .color(item.color)
        .backgroundColor(Theme.track)
        .style({ strokeWidth: 6 })
        .margin({ top: Layout.space8 })
    }
    .width('100%')
    .padding(Layout.space16)
    .margin({ bottom: Layout.space12 })
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(Theme.card)
    .borderRadius(Layout.radius16)
    .border({ width: 1, color: Theme.line })
  }
}

import { DayMark, HabitStat } from '../model/StatsModel';
import { weekdayLabels } from '../utils/DateUtil';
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
    if (rows <= 1) {
      return 36;
    }
    return rows * 36 + (rows - 1) * 6;
  }

  private dayColor(item: DayMark): string {
    if (item.isPadding) {
      return '#00000000';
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
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)
        Text('完成率只统计已经开始的日子')
          .width('100%')
          .fontSize(13)
          .fontColor(Theme.muted)
          .margin({ top: 4 })

        Row() {
          this.rangeChip('本周', 'week')
          this.rangeChip('本月', 'month')
        }
        .width('100%')
        .height(40)
        .padding(3)
        .margin({ top: 16 })
        .backgroundColor(Theme.line)
        .borderRadius(20)

        Text(this.label)
          .width('100%')
          .fontSize(13)
          .fontColor(Theme.muted)
          .margin({ top: 14 })

        Row() {
          this.metric('完成率', `${this.completionRate}%`)
          this.metric('饮水达标', `${this.waterRate}%`)
          this.metric('最长连续', `${this.bestStreak}天`)
        }
        .width('100%')
        .margin({ top: 10 })

        Text('连续天数看到昨天为止；今天完成后会计入今天。漏打一天就重新开始。')
          .width('100%')
          .fontSize(12)
          .fontColor(Theme.muted)
          .margin({ top: 12 })

        Grid() {
          ForEach(weekdayLabels(), (label: string) => {
            GridItem() {
              Text(label)
                .width('100%')
                .fontSize(11)
                .fontColor(Theme.muted)
                .textAlign(TextAlign.Center)
            }
          }, (label: string) => label)
        }
        .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
        .width('100%')
        .height(18)
        .margin({ top: 16 })

        Grid() {
          ForEach(this.days, (item: DayMark, index: number) => {
            GridItem() {
              this.dayCell(item)
            }
          }, (item: DayMark, index: number) => `${index}_${item.date}`)
        }
        .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
        .columnsGap(6)
        .rowsGap(6)
        .width('100%')
        .height(this.calendarHeight())

        Row() {
          this.legend(Theme.good, '全完成')
          this.legend(Theme.partial, '部分')
          this.legend(Theme.track, '未完成')
          this.legend(Theme.future, '未开始')
        }
        .width('100%')
        .margin({ top: 12 })

        Text('各习惯')
          .width('100%')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)
          .margin({ top: 22, bottom: 12 })

        if (this.habitStats.length === 0) {
          Text('还没有可统计的习惯')
            .width('100%')
            .fontSize(14)
            .fontColor(Theme.muted)
        } else {
          ForEach(this.habitStats, (item: HabitStat) => {
            this.statRow(item)
          }, (item: HabitStat) => item.id)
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
  rangeChip(title: string, mode: string) {
    Text(title)
      .fontSize(14)
      .fontWeight(this.rangeMode === mode ? FontWeight.Medium : FontWeight.Normal)
      .fontColor(this.rangeMode === mode ? Theme.card : Theme.ink)
      .textAlign(TextAlign.Center)
      .layoutWeight(1)
      .height(34)
      .borderRadius(17)
      .backgroundColor(this.rangeMode === mode ? Theme.ink : '#00000000')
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
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.ink)
      Text(title)
        .fontSize(12)
        .fontColor(Theme.muted)
        .margin({ top: 4 })
    }
    .layoutWeight(1)
    .padding({ top: 12, bottom: 12 })
    .margin({ left: 4, right: 4 })
    .backgroundColor(Theme.card)
    .borderRadius(16)
    .border({ width: 1, color: Theme.line })
  }

  @Builder
  dayCell(item: DayMark) {
    Text(item.isPadding ? '' : item.label)
      .fontSize(13)
      .fontWeight(item.isToday ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(this.dayTextColor(item))
      .width('100%')
      .height(36)
      .textAlign(TextAlign.Center)
      .borderRadius(10)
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
        .fontSize(11)
        .fontColor(Theme.muted)
        .margin({ left: 4 })
    }
    .margin({ right: 12 })
  }

  @Builder
  statRow(item: HabitStat) {
    Column() {
      Row() {
        Text(item.icon)
          .fontSize(18)
        Text(item.name)
          .fontSize(15)
          .fontColor(Theme.ink)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ left: 8 })
        Text(item.streak > 0 ? `连续 ${item.streak} 天` : '还没连续')
          .fontSize(12)
          .fontColor(Theme.muted)
        Text(`${item.rate}%`)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)
          .margin({ left: 8 })
      }
      .width('100%')
      Text(item.totalDays === 0 ? '这段时间还没开始' : `${item.doneDays}/${item.totalDays} 天`)
        .width('100%')
        .fontSize(12)
        .fontColor(Theme.muted)
        .margin({ top: 6 })
      Progress({ value: item.rate, total: 100, type: ProgressType.Linear })
        .width('100%')
        .height(6)
        .color(item.color)
        .backgroundColor(Theme.track)
        .style({ strokeWidth: 6 })
        .margin({ top: 8 })
    }
    .width('100%')
    .padding(14)
    .margin({ bottom: 10 })
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(Theme.card)
    .borderRadius(16)
    .border({ width: 1, color: Theme.line })
  }
}

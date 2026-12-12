import { Theme } from '../utils/Theme';

@Component
export struct ProgressRing {
  @Prop current: number = 0;
  @Prop total: number = 2000;
  @Prop color: string = Theme.water;

  private safeTotal(): number {
    if (this.total <= 0) {
      return 1;
    }
    return this.total;
  }

  private shown(): number {
    if (this.current < 0) {
      return 0;
    }
    return this.current;
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Progress({ value: this.shown(), total: this.safeTotal(), type: ProgressType.Ring })
        .width(168)
        .height(168)
        .color(this.color)
        .backgroundColor(Theme.track)
        .style({ strokeWidth: 12, enableScanEffect: false })
      Column() {
        Text(`${this.shown()}`)
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)
        Text(`/ ${this.total} ml`)
          .fontSize(12)
          .fontColor(Theme.muted)
          .margin({ top: 2 })
      }
    }
    .width(168)
    .height(168)
  }
}

import { Layout } from '../utils/Layout';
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
        .width('100%')
        .height('100%')
        .color(this.color)
        .backgroundColor(Theme.track)
        .style({ strokeWidth: 12, enableScanEffect: false })
      Column() {
        Text(`${this.shown()}`)
          .fontSize(Layout.fontDisplay)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)
        Text(`/ ${this.total} ml`)
          .fontSize(Layout.fontCaption)
          .fontColor(Theme.muted)
          .margin({ top: Layout.space4 })
      }
    }
    .width('70%')
    .aspectRatio(1)
    .constraintSize({ minWidth: 140, maxWidth: 200 })
  }
}

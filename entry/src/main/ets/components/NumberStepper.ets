import { Layout } from '../utils/Layout';
import { Theme } from '../utils/Theme';

@Component
export struct NumberStepper {
  @Prop value: number = 0;
  @Prop min: number = 1;
  @Prop max: number = 20;
  @Prop step: number = 1;
  @Prop unit: string = '';
  onCommit: (next: number) => void = (next: number): void => {
    if (next < 0) {
      return;
    }
  };

  private bump(delta: number): void {
    const next = this.value + delta;
    if (next < this.min) {
      return;
    }
    if (next > this.max) {
      return;
    }
    this.onCommit(next);
  }

  private label(): string {
    if (this.unit.length === 0) {
      return `${this.value}`;
    }
    return `${this.value} ${this.unit}`;
  }

  build() {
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
          this.bump(-this.step);
        })
      Text(this.label())
        .fontSize(Layout.fontSubtitle)
        .fontWeight(FontWeight.Medium)
        .fontColor(Theme.ink)
        .constraintSize({ minWidth: 72 })
        .textAlign(TextAlign.Center)
        .margin({ left: Layout.space4, right: Layout.space4 })
      Text('+')
        .fontSize(18)
        .fontColor(Theme.ink)
        .width(Layout.touch)
        .height(Layout.touch)
        .textAlign(TextAlign.Center)
        .backgroundColor(Theme.paper)
        .borderRadius(Layout.radius20)
        .onClick(() => {
          this.bump(this.step);
        })
    }
    .alignItems(VerticalAlign.Center)
  }
}

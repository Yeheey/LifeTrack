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
        .width(36)
        .height(36)
        .textAlign(TextAlign.Center)
        .backgroundColor(Theme.paper)
        .borderRadius(18)
        .onClick(() => {
          this.bump(-this.step);
        })
      Text(this.label())
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(Theme.ink)
        .width(92)
        .textAlign(TextAlign.Center)
      Text('+')
        .fontSize(18)
        .fontColor(Theme.ink)
        .width(36)
        .height(36)
        .textAlign(TextAlign.Center)
        .backgroundColor(Theme.paper)
        .borderRadius(18)
        .onClick(() => {
          this.bump(this.step);
        })
    }
    .alignItems(VerticalAlign.Center)
  }
}

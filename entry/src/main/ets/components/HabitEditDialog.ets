import {
  HabitType,
  TypeChoice,
  colorChoices,
  iconChoices,
  typeChoices
} from '../model/HabitModel';
import { WaterLimit } from '../model/WaterModel';
import { Theme } from '../utils/Theme';
import { NumberStepper } from './NumberStepper';

@CustomDialog
export struct HabitEditDialog {
  controller: CustomDialogController;
  @Link name: string;
  @Link target: number;
  @Link typeValue: string;
  @Link icon: string;
  @Link color: string;
  @Link editing: boolean;
  onSave: () => void = (): void => {
  };
  onDelete: () => void = (): void => {
  };

  private closeDialog(): void {
    this.controller.close();
  }

  private selectType(type: string): void {
    const previous = this.typeValue;
    this.typeValue = type;
    if (type === HabitType.WATER) {
      this.icon = '💧';
      this.color = Theme.water;
      if (this.target < WaterLimit.MIN_GOAL) {
        this.target = WaterLimit.DEFAULT_GOAL;
      }
      return;
    }
    if (previous === HabitType.WATER && this.target >= WaterLimit.MIN_GOAL) {
      this.target = 1;
    }
    if (type === HabitType.DIET) {
      this.icon = '🥗';
      this.color = Theme.diet;
      return;
    }
    if (type === HabitType.SLEEP) {
      this.icon = '🌙';
      this.color = Theme.sleep;
      return;
    }
    this.icon = '✨';
    this.color = Theme.custom;
  }

  build() {
    Scroll() {
      Column() {
        Text(this.editing ? '编辑习惯' : '新习惯')
          .width('100%')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)

        this.sectionLabel('名称')
        TextInput({ text: this.name, placeholder: '例如：拉伸 10 分钟' })
          .width('100%')
          .height(44)
          .fontSize(16)
          .fontColor(Theme.ink)
          .placeholderColor(Theme.muted)
          .caretColor(Theme.water)
          .backgroundColor(Theme.paper)
          .borderRadius(12)
          .padding({ left: 12, right: 12 })
          .maxLength(12)
          .onChange((value: string) => {
            this.name = value;
          })

        this.sectionLabel('类型')
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(typeChoices(), (item: TypeChoice) => {
            Text(item.label)
              .fontSize(13)
              .fontColor(this.typeValue === item.value ? Theme.card : Theme.ink)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .margin({ right: 8, bottom: 8 })
              .backgroundColor(this.typeValue === item.value ? Theme.ink : Theme.paper)
              .borderRadius(14)
              .onClick(() => {
                this.selectType(item.value);
              })
          }, (item: TypeChoice) => item.value)
        }
        .width('100%')

        this.sectionLabel('图标')
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(iconChoices(), (item: string) => {
            Text(item)
              .fontSize(18)
              .width(36)
              .height(36)
              .textAlign(TextAlign.Center)
              .margin({ right: 8, bottom: 8 })
              .backgroundColor(this.icon === item ? Theme.ink : Theme.paper)
              .borderRadius(10)
              .onClick(() => {
                this.icon = item;
              })
          }, (item: string) => item)
        }
        .width('100%')

        this.sectionLabel('颜色')
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(colorChoices(), (item: string) => {
            Stack({ alignContent: Alignment.Center }) {
              Circle()
                .width(22)
                .height(22)
                .fill(item)
            }
            .width(34)
            .height(34)
            .margin({ right: 8, bottom: 8 })
            .borderRadius(17)
            .border({
              width: this.color === item ? 2 : 0,
              color: Theme.ink
            })
            .onClick(() => {
              this.color = item;
            })
          }, (item: string) => item)
        }
        .width('100%')

        Row() {
          Text(this.typeValue === HabitType.WATER ? '每日毫升' : '每日次数')
            .fontSize(14)
            .fontColor(Theme.ink)
            .layoutWeight(1)
          NumberStepper({
            value: this.target,
            min: this.typeValue === HabitType.WATER ? WaterLimit.MIN_GOAL : 1,
            max: this.typeValue === HabitType.WATER ? WaterLimit.MAX_GOAL : 20,
            step: this.typeValue === HabitType.WATER ? WaterLimit.GOAL_STEP : 1,
            onCommit: (next: number): void => {
              this.target = next;
            }
          })
        }
        .width('100%')
        .margin({ top: 8 })
        .alignItems(VerticalAlign.Center)

        Row() {
          Text('取消')
            .layoutWeight(1)
            .height(44)
            .textAlign(TextAlign.Center)
            .fontSize(15)
            .fontColor(Theme.muted)
            .onClick(() => {
              this.closeDialog();
            })
          Text('保存')
            .layoutWeight(1)
            .height(44)
            .textAlign(TextAlign.Center)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(Theme.card)
            .backgroundColor(Theme.ink)
            .borderRadius(22)
            .onClick(() => {
              this.onSave();
            })
        }
        .width('100%')
        .margin({ top: 18 })

        if (this.editing) {
          Text('删除这个习惯')
            .fontSize(14)
            .fontColor(Theme.diet)
            .margin({ top: 16 })
            .onClick(() => {
              this.onDelete();
            })
        }
      }
      .width(300)
      .padding(22)
      .backgroundColor(Theme.card)
      .borderRadius(24)
    }
    .constraintSize({ maxHeight: 560 })
    .scrollBar(BarState.Off)
  }

  @Builder
  sectionLabel(text: string) {
    Text(text)
      .width('100%')
      .fontSize(12)
      .fontColor(Theme.muted)
      .margin({ top: 14, bottom: 8 })
  }
}

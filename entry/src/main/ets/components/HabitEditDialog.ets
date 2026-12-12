import {
  HabitType,
  TypeChoice,
  colorChoices,
  iconChoices,
  typeChoices
} from '../model/HabitModel';
import { WaterLimit } from '../model/WaterModel';
import { Layout } from '../utils/Layout';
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
          .fontSize(Layout.fontTitle)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.ink)

        this.sectionLabel('名称')
        TextInput({ text: this.name, placeholder: '例如：拉伸 10 分钟' })
          .width('100%')
          .height(Layout.button)
          .fontSize(Layout.fontSubtitle)
          .fontColor(Theme.ink)
          .placeholderColor(Theme.muted)
          .caretColor(Theme.water)
          .backgroundColor(Theme.paper)
          .borderRadius(Layout.radius12)
          .padding({ left: Layout.space12, right: Layout.space12 })
          .maxLength(12)
          .onChange((value: string) => {
            this.name = value;
          })

        this.sectionLabel('类型')
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(typeChoices(), (item: TypeChoice) => {
            Text(item.label)
              .fontSize(Layout.fontBody)
              .fontColor(this.typeValue === item.value ? Theme.card : Theme.ink)
              .textAlign(TextAlign.Center)
              .constraintSize({ minHeight: 36 })
              .padding({ left: Layout.space16, right: Layout.space16 })
              .margin({ right: Layout.space8, bottom: Layout.space8 })
              .backgroundColor(this.typeValue === item.value ? Theme.ink : Theme.paper)
              .borderRadius(Layout.radius20)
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
              .width(Layout.touch)
              .height(Layout.touch)
              .textAlign(TextAlign.Center)
              .margin({ right: Layout.space8, bottom: Layout.space8 })
              .backgroundColor(this.icon === item ? Theme.ink : Theme.paper)
              .borderRadius(Layout.radius12)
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
            .width(Layout.touch)
            .height(Layout.touch)
            .margin({ right: Layout.space8, bottom: Layout.space8 })
            .borderRadius(Layout.radius20)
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
            .fontSize(Layout.fontBody)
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
        .margin({ top: Layout.space8 })
        .alignItems(VerticalAlign.Center)

        Row() {
          Text('取消')
            .layoutWeight(1)
            .height(Layout.button)
            .textAlign(TextAlign.Center)
            .fontSize(Layout.fontSubtitle)
            .fontColor(Theme.muted)
            .onClick(() => {
              this.closeDialog();
            })
          Text('保存')
            .layoutWeight(1)
            .height(Layout.button)
            .textAlign(TextAlign.Center)
            .fontSize(Layout.fontSubtitle)
            .fontWeight(FontWeight.Medium)
            .fontColor(Theme.card)
            .backgroundColor(Theme.ink)
            .borderRadius(Layout.radius20)
            .onClick(() => {
              this.onSave();
            })
        }
        .width('100%')
        .margin({ top: Layout.space16 })

        if (this.editing) {
          Text('删除这个习惯')
            .fontSize(Layout.fontBody)
            .fontColor(Theme.diet)
            .height(Layout.touch)
            .margin({ top: Layout.space8 })
            .onClick(() => {
              this.onDelete();
            })
        }
      }
      .width('100%')
      .padding(Layout.space16)
      .backgroundColor(Theme.card)
      .borderRadius(Layout.radius16)
    }
    .width('88%')
    .constraintSize({ maxWidth: Layout.dialogMax, maxHeight: '80%' })
    .scrollBar(BarState.Off)
  }

  @Builder
  sectionLabel(text: string) {
    Text(text)
      .width('100%')
      .fontSize(Layout.fontCaption)
      .fontColor(Theme.muted)
      .margin({ top: Layout.space16, bottom: Layout.space8 })
  }
}

import { hilog } from '@kit.PerformanceAnalysisKit';
import { DashboardTab } from '../components/DashboardTab';
import { HabitEditDialog } from '../components/HabitEditDialog';
import { HabitsTab } from '../components/HabitsTab';
import { StatsBoard } from '../components/StatsBoard';
import {
  Habit,
  HabitType,
  MAX_HABITS,
  MAX_NAME_LENGTH,
  habitsFromPersist,
  normalizeTarget,
  parseHabitType,
  parseStore
} from '../model/HabitModel';
import { HabitStore } from '../model/HabitStore';
import { DayMark, HabitStat } from '../model/StatsModel';
import { WaterLimit } from '../model/WaterModel';
import { greeting, today } from '../utils/DateUtil';
import { GlobalContext } from '../utils/GlobalContext';
import { Layout } from '../utils/Layout';
import { flushStoreNow, readStore, writeStore } from '../utils/StorageUtil';
import { Theme } from '../utils/Theme';

const TAG = 'LifeTrack';

@Preview
@Entry
@Component
struct Index {
  @State habits: Habit[] = [];
  @State todayWater: number = 0;
  @State waterGoal: number = WaterLimit.DEFAULT_GOAL;
  @State greetingText: string = '';
  @State dateLabel: string = '';
  @State ringColor: string = Theme.water;
  @State loaded: boolean = false;
  @State currentTab: number = 0;
  @State rangeMode: string = 'week';
  @State viewLabel: string = '';
  @State viewRate: number = 0;
  @State viewWaterRate: number = 0;
  @State viewStreak: number = 0;
  @State viewDays: DayMark[] = [];
  @State viewHabits: HabitStat[] = [];
  @State draftName: string = '';
  @State draftTarget: number = 1;
  @State draftType: string = HabitType.CUSTOM;
  @State draftIcon: string = '✨';
  @State draftColor: string = Theme.custom;
  @State editing: boolean = false;

  private store: HabitStore = new HabitStore();
  private editingId: string = '';
  private dayTimer: number = -1;
  private dialogController: CustomDialogController = new CustomDialogController({
    builder: HabitEditDialog({
      name: $draftName,
      target: $draftTarget,
      typeValue: $draftType,
      icon: $draftIcon,
      color: $draftColor,
      editing: $editing,
      onSave: (): void => this.saveDraft(),
      onDelete: (): void => this.deleteEditing()
    }),
    autoCancel: true,
    customStyle: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    this.loadData();
    this.armDayWatch();
  }

  onPageShow(): void {
    this.loadData();
  }

  onPageHide(): void {
    flushStoreNow();
  }

  aboutToDisappear(): void {
    this.disarmDayWatch();
    flushStoreNow();
  }

  build() {
    Column() {
      if (this.loaded) {
        Tabs({ barPosition: BarPosition.End, index: this.currentTab }) {
          TabContent() {
            DashboardTab({
              greeting: this.greetingText,
              dateLabel: this.dateLabel,
              todayWater: this.todayWater,
              waterGoal: this.waterGoal,
              ringColor: this.ringColor,
              habits: this.habits,
              onAddWater: (amount: number): void => this.addWater(amount),
              onToggle: (id: string): void => this.toggleHabit(id),
              onStep: (id: string, delta: number): void => this.stepHabit(id, delta)
            })
          }
          .tabBar(this.tabBuilder('今日', 0))

          TabContent() {
            HabitsTab({
              waterGoal: this.waterGoal,
              habits: this.habits,
              onGoalChange: (value: number): void => this.onWaterGoalChange(value),
              onEdit: (id: string): void => this.openEdit(id),
              onAdd: (): void => this.openAdd()
            })
          }
          .tabBar(this.tabBuilder('习惯', 1))

          TabContent() {
            StatsBoard({
              rangeMode: this.rangeMode,
              label: this.viewLabel,
              completionRate: this.viewRate,
              waterRate: this.viewWaterRate,
              bestStreak: this.viewStreak,
              days: this.viewDays,
              habitStats: this.viewHabits,
              onWeek: (): void => this.selectRange('week'),
              onMonth: (): void => this.selectRange('month')
            })
          }
          .tabBar(this.tabBuilder('统计', 2))
        }
        .barStyle(TabBarStyle.SIDEBAR_ADAPTABLE)
        .barDisplayModeBreakpoint({
          sm: TabBarDisplayMode.BOTTOM_TABBAR,
          md: TabBarDisplayMode.SIDEBAR,
          lg: TabBarDisplayMode.SIDEBAR
        })
        .sidebarPosition(BarPosition.Start)
        .sidebarDisplayStyle(TabsSidebarDisplayStyle.DISPLACE)
        .sidebarWidth(96)
        .minSidebarWidth(72)
        .maxSidebarWidth(160)
        .barMode(BarMode.Fixed)
        .barBackgroundColor(Theme.card)
        .scrollable(true)
        .animationDuration(200)
        .onChange((index: number) => {
          this.currentTab = index;
        })
        .width('100%')
        .layoutWeight(1)
      } else {
        Column() {
          Text('正在整理今天的记录')
            .fontSize(Layout.fontSubtitle)
            .fontColor(Theme.muted)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.paper)
  }

  @Builder
  tabBuilder(title: string, index: number) {
    Column() {
      Text(title)
        .fontSize(Layout.fontBody)
        .fontWeight(this.currentTab === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.currentTab === index ? Theme.water : Theme.muted)
    }
    .width('100%')
    .height(Layout.button)
    .justifyContent(FlexAlign.Center)
    .margin({
      left: Layout.space8,
      right: Layout.space8,
      top: Layout.space4,
      bottom: Layout.space4
    })
    .borderRadius(Layout.radius12)
    .backgroundColor(this.currentTab === index ? Theme.waterSoft : Theme.clear)
  }

  private loadData(): void {
    const current = today();
    if (this.loaded && this.store.loadedDate === current) {
      this.greetingText = greeting(new Date().getHours());
      return;
    }
    if (!GlobalContext.hasContext()) {
      this.store.usePreview(current);
      this.publish();
      return;
    }
    const read = readStore();
    if (!read.ok) {
      this.store.useDefaults(current);
      this.publish();
      return;
    }
    if (read.raw.length === 0) {
      this.store.useDefaults(current);
      this.publish();
      this.persist();
      return;
    }
    const data = parseStore(read.raw);
    if (data === null) {
      this.store.useDefaults(current);
      this.publish();
      this.persist();
      return;
    }
    const createdAt = data.createdAt.length === 0 ? current : data.createdAt;
    this.store.load(createdAt, data.waterGoal, habitsFromPersist(data.habits), data.records);
    this.store.recompute(current);
    this.publish();
  }

  private addWater(amount: number): void {
    if (!this.store.addWater(amount, today())) {
      return;
    }
    this.publish();
    this.persist();
  }

  private toggleHabit(id: string): void {
    if (!this.store.toggleHabit(id, today())) {
      return;
    }
    this.publish();
    this.persist();
  }

  private stepHabit(id: string, delta: number): void {
    if (!this.store.stepHabit(id, delta, today())) {
      return;
    }
    this.publish();
    this.persist();
  }

  private onWaterGoalChange(value: number): void {
    this.store.setWaterGoal(value);
    this.store.recompute(today());
    this.publish();
    this.persist();
  }

  private openAdd(): void {
    if (this.store.habits.length >= MAX_HABITS) {
      this.toast('最多添加 20 个习惯');
      return;
    }
    this.editingId = '';
    this.editing = false;
    this.draftName = '';
    this.draftTarget = 1;
    this.draftType = HabitType.CUSTOM;
    this.draftIcon = '✨';
    this.draftColor = Theme.custom;
    this.dialogController.open();
  }

  private openEdit(id: string): void {
    const habit = this.store.findHabit(id);
    if (habit === null) {
      return;
    }
    this.editingId = habit.id;
    this.editing = true;
    this.draftName = habit.name;
    this.draftTarget = habit.targetCount;
    this.draftType = habit.type;
    this.draftIcon = habit.icon;
    this.draftColor = habit.color;
    this.dialogController.open();
  }

  private saveDraft(): void {
    const name = this.draftName.trim();
    if (name.length === 0) {
      this.toast('先写一个习惯名称');
      return;
    }
    if (name.length > MAX_NAME_LENGTH) {
      this.toast('名称最多 12 个字');
      return;
    }
    const type = parseHabitType(this.draftType);
    const target = normalizeTarget(type, this.draftTarget);
    if (type === HabitType.WATER && this.store.hasOtherWater(this.editingId)) {
      this.toast('饮水习惯只能保留一个');
      return;
    }
    if (this.editingId.length === 0 && this.store.habits.length >= MAX_HABITS) {
      this.toast('最多添加 20 个习惯');
      return;
    }
    if (this.editingId.length === 0) {
      this.store.insertHabit(name, type, target, this.draftIcon, this.draftColor, today());
      this.finishEdit(type, target);
      return;
    }
    if (!this.store.updateHabit(this.editingId, name, type, target, this.draftIcon, this.draftColor)) {
      this.toast('没找到这个习惯');
      return;
    }
    this.finishEdit(type, target);
  }

  private finishEdit(type: HabitType, target: number): void {
    if (type === HabitType.WATER) {
      this.store.setWaterGoal(target);
    }
    this.dialogController.close();
    this.store.recompute(today());
    this.publish();
    this.persist();
  }

  private deleteEditing(): void {
    if (this.editingId.length === 0) {
      return;
    }
    this.store.deleteHabit(this.editingId);
    this.editingId = '';
    this.editing = false;
    this.dialogController.close();
    this.store.recompute(today());
    this.publish();
    this.persist();
  }

  private selectRange(mode: string): void {
    if (!this.store.selectRange(mode)) {
      return;
    }
    this.publish();
  }

  private publish(): void {
    this.habits = this.store.habits;
    this.todayWater = this.store.todayWater;
    this.waterGoal = this.store.waterGoal;
    this.greetingText = this.store.greetingText;
    this.dateLabel = this.store.dateLabel;
    this.ringColor = this.store.ringColor;
    this.rangeMode = this.store.rangeMode;
    const pack = this.store.activeStats;
    this.viewLabel = pack.label;
    this.viewRate = pack.completionRate;
    this.viewWaterRate = pack.waterRate;
    this.viewStreak = pack.bestStreak;
    this.viewDays = pack.days;
    this.viewHabits = pack.habits;
    this.loaded = true;
  }

  private persist(): void {
    if (!GlobalContext.hasContext()) {
      return;
    }
    writeStore(this.store.toJson(today()));
  }

  private armDayWatch(): void {
    this.disarmDayWatch();
    const now = new Date();
    const next = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1, 0, 0, 2);
    let delay = next.getTime() - now.getTime();
    if (delay < 1000) {
      delay = 1000;
    }
    this.dayTimer = setTimeout(() => {
      this.dayTimer = -1;
      if (this.store.rollTo(today())) {
        this.publish();
      }
      this.armDayWatch();
    }, delay);
  }

  private disarmDayWatch(): void {
    if (this.dayTimer < 0) {
      return;
    }
    clearTimeout(this.dayTimer);
    this.dayTimer = -1;
  }

  private toast(message: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({ message: message, duration: 1600 });
    } catch (err) {
      hilog.error(0x0000, TAG, 'toast failed: %{public}s', `${err}`);
    }
  }
}

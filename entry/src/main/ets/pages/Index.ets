import { hilog } from '@kit.PerformanceAnalysisKit';
import { DashboardTab } from '../components/DashboardTab';
import { HabitEditDialog } from '../components/HabitEditDialog';
import { HabitsTab } from '../components/HabitsTab';
import { StatsBoard } from '../components/StatsBoard';
import {
  DailyRecord,
  Habit,
  HabitCount,
  HabitType,
  MAX_HABITS,
  MAX_NAME_LENGTH,
  calcStreak,
  cloneHabit,
  countOf,
  createDefaultHabits,
  createId,
  findRecord,
  habitsFromPersist,
  normalizeTarget,
  parseHabitType,
  parseStore,
  pruneRecords,
  serializeStore
} from '../model/HabitModel';
import { DayMark, HabitStat, StatsPack, buildStats } from '../model/StatsModel';
import { WaterLimit, clampWater } from '../model/WaterModel';
import { addDays, formatTitle, greeting, today } from '../utils/DateUtil';
import { GlobalContext } from '../utils/GlobalContext';
import { readStore, writeStore } from '../utils/StorageUtil';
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

  private records: DailyRecord[] = [];
  private createdAt: string = '';
  private loadedDate: string = '';
  private editingId: string = '';
  private weekPack: StatsPack = new StatsPack();
  private monthPack: StatsPack = new StatsPack();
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
  }

  onPageShow(): void {
    this.loadData();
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
              waterGoal: $waterGoal,
              habits: this.habits,
              onGoalCommit: (): void => this.onWaterGoalCommit(),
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
        .barHeight(56)
        .barMode(BarMode.Fixed)
        .barBackgroundColor(Theme.paper)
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
            .fontSize(16)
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
        .fontSize(15)
        .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.currentTab === index ? Theme.water : Theme.muted)
      Column()
        .width(16)
        .height(3)
        .margin({ top: 4 })
        .borderRadius(2)
        .backgroundColor(this.currentTab === index ? Theme.water : '#00000000')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  private loadData(): void {
    const current = today();
    if (this.loaded && this.loadedDate === current) {
      this.greetingText = greeting(new Date().getHours());
      return;
    }
    if (!GlobalContext.hasContext()) {
      // 预览器没有 Ability 上下文，只放一份示例，不写 Preferences。
      this.applyPreview();
      return;
    }
    const read = readStore();
    if (!read.ok) {
      this.applyDefaults();
      return;
    }
    if (read.raw.length === 0) {
      this.applyDefaults();
      this.persist();
      return;
    }
    const data = parseStore(read.raw);
    if (data === null) {
      this.applyDefaults();
      this.persist();
      return;
    }
    this.createdAt = data.createdAt.length === 0 ? current : data.createdAt;
    this.waterGoal = data.waterGoal;
    this.habits = habitsFromPersist(data.habits);
    this.records = data.records;
    this.recompute();
  }

  private applyDefaults(): void {
    const current = today();
    this.createdAt = current;
    this.waterGoal = WaterLimit.DEFAULT_GOAL;
    this.habits = createDefaultHabits(current);
    this.records = [];
    this.recompute();
  }

  private applyPreview(): void {
    const current = today();
    const previous = addDays(current, -1);
    this.createdAt = previous;
    this.waterGoal = WaterLimit.DEFAULT_GOAL;
    this.habits = createDefaultHabits(previous);
    const yesterdayRecord = new DailyRecord();
    yesterdayRecord.date = previous;
    yesterdayRecord.totalWater = WaterLimit.DEFAULT_GOAL;
    const todayRecord = new DailyRecord();
    todayRecord.date = current;
    todayRecord.totalWater = 750;
    for (let i = 0; i < this.habits.length; i++) {
      const habit = this.habits[i];
      if (habit.type === HabitType.WATER || habit.type === HabitType.CUSTOM) {
        continue;
      }
      const yesterdayItem = new HabitCount();
      yesterdayItem.habitId = habit.id;
      yesterdayItem.count = habit.targetCount;
      yesterdayRecord.items.push(yesterdayItem);
      if (habit.type !== HabitType.DIET) {
        continue;
      }
      const todayItem = new HabitCount();
      todayItem.habitId = habit.id;
      todayItem.count = 1;
      todayRecord.items.push(todayItem);
    }
    this.records = [yesterdayRecord, todayRecord];
    this.recompute();
  }

  private addWater(amount: number): void {
    if (amount === 0) {
      return;
    }
    this.rollDateIfNeeded();
    const record = this.getOrCreateToday();
    const next = clampWater(record.totalWater, amount);
    if (next === record.totalWater) {
      return;
    }
    record.totalWater = next;
    this.recompute();
    this.persist();
  }

  private toggleHabit(id: string): void {
    const habit = this.findHabit(id);
    if (habit === null || habit.type === HabitType.WATER) {
      return;
    }
    this.rollDateIfNeeded();
    const record = this.getOrCreateToday();
    const item = this.getOrCreateItem(record, id);
    if (habit.targetCount <= 1) {
      item.count = item.count >= 1 ? 0 : 1;
      this.recompute();
      this.persist();
      return;
    }
    if (item.count >= habit.targetCount) {
      item.count = 0;
      this.recompute();
      this.persist();
      return;
    }
    item.count += 1;
    this.recompute();
    this.persist();
  }

  private stepHabit(id: string, delta: number): void {
    if (delta === 0) {
      return;
    }
    const habit = this.findHabit(id);
    if (habit === null) {
      return;
    }
    if (habit.type === HabitType.WATER) {
      this.addWater(delta);
      return;
    }
    this.rollDateIfNeeded();
    const record = this.getOrCreateToday();
    const item = this.getOrCreateItem(record, id);
    let next = item.count + delta;
    if (next < 0) {
      next = 0;
    }
    if (next > habit.targetCount) {
      next = habit.targetCount;
    }
    if (next === item.count) {
      return;
    }
    item.count = next;
    this.recompute();
    this.persist();
  }

  private onWaterGoalCommit(): void {
    this.recompute();
    this.persist();
  }

  private openAdd(): void {
    if (this.habits.length >= MAX_HABITS) {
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
    const habit = this.findHabit(id);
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
    if (type === HabitType.WATER && this.hasOtherWater(this.editingId)) {
      this.toast('饮水习惯只能保留一个');
      return;
    }
    if (this.editingId.length === 0 && this.habits.length >= MAX_HABITS) {
      this.toast('最多添加 20 个习惯');
      return;
    }
    if (this.editingId.length === 0) {
      this.insertHabit(name, type, target);
      this.finishEdit(type, target);
      return;
    }
    if (!this.updateHabit(name, type, target)) {
      this.toast('没找到这个习惯');
      return;
    }
    this.finishEdit(type, target);
  }

  private finishEdit(type: HabitType, target: number): void {
    if (type === HabitType.WATER) {
      this.waterGoal = target;
    }
    this.dialogController.close();
    this.recompute();
    this.persist();
  }

  private deleteEditing(): void {
    if (this.editingId.length === 0) {
      return;
    }
    const removedId = this.editingId;
    const next: Habit[] = [];
    for (let i = 0; i < this.habits.length; i++) {
      if (this.habits[i].id === removedId) {
        continue;
      }
      next.push(this.habits[i]);
    }
    this.habits = next;
    this.stripHabit(removedId);
    this.editingId = '';
    this.editing = false;
    this.dialogController.close();
    this.recompute();
    this.persist();
  }

  private insertHabit(name: string, type: HabitType, target: number): void {
    const habit = new Habit();
    habit.id = createId();
    habit.name = name;
    habit.type = type;
    habit.targetCount = target;
    habit.icon = this.draftIcon;
    habit.color = this.draftColor;
    habit.createdDate = today();
    const next: Habit[] = [];
    for (let i = 0; i < this.habits.length; i++) {
      next.push(this.habits[i]);
    }
    next.push(habit);
    this.habits = next;
  }

  private updateHabit(name: string, type: HabitType, target: number): boolean {
    const next: Habit[] = [];
    let found = false;
    for (let i = 0; i < this.habits.length; i++) {
      const current = this.habits[i];
      if (current.id !== this.editingId) {
        next.push(current);
        continue;
      }
      const copy = cloneHabit(current);
      copy.name = name;
      copy.type = type;
      copy.targetCount = target;
      copy.icon = this.draftIcon;
      copy.color = this.draftColor;
      next.push(copy);
      found = true;
    }
    if (!found) {
      return false;
    }
    this.habits = next;
    return true;
  }

  private rollDateIfNeeded(): void {
    if (this.loadedDate === today()) {
      return;
    }
    this.recompute();
  }

  // 改数组里某个对象的字段，V1 不一定会刷新界面。这里换成新数组，进度环和卡片才会跟着变。
  private recompute(): void {
    const current = today();
    this.loadedDate = current;
    this.greetingText = greeting(new Date().getHours());
    this.dateLabel = formatTitle(current);
    const todayRecord = findRecord(this.records, current);
    const water = todayRecord === null ? 0 : todayRecord.totalWater;
    const next: Habit[] = [];
    let color = Theme.water;
    for (let i = 0; i < this.habits.length; i++) {
      const copy = cloneHabit(this.habits[i]);
      if (copy.type === HabitType.WATER) {
        copy.targetCount = this.waterGoal;
        copy.currentCount = water;
        copy.isDoneToday = water >= this.waterGoal && this.waterGoal > 0;
        color = copy.color;
      } else {
        copy.currentCount = countOf(todayRecord, copy.id);
        copy.isDoneToday = copy.targetCount > 0 && copy.currentCount >= copy.targetCount;
      }
      copy.streak = calcStreak(copy, this.records, current, this.waterGoal);
      next.push(copy);
    }
    this.habits = next;
    this.todayWater = water;
    this.ringColor = color;
    this.weekPack = buildStats('week', current, this.createdAt, this.waterGoal, next, this.records);
    this.monthPack = buildStats('month', current, this.createdAt, this.waterGoal, next, this.records);
    this.publishStats();
    this.loaded = true;
  }

  private publishStats(): void {
    const pack = this.rangeMode === 'month' ? this.monthPack : this.weekPack;
    this.viewLabel = pack.label;
    this.viewRate = pack.completionRate;
    this.viewWaterRate = pack.waterRate;
    this.viewStreak = pack.bestStreak;
    this.viewDays = pack.days;
    this.viewHabits = pack.habits;
  }

  private selectRange(mode: string): void {
    if (this.rangeMode === mode) {
      return;
    }
    this.rangeMode = mode;
    this.publishStats();
  }

  private persist(): void {
    if (!GlobalContext.hasContext()) {
      return;
    }
    this.records = pruneRecords(this.records, today());
    const json = serializeStore(this.createdAt, this.waterGoal, this.habits, this.records);
    writeStore(json);
  }

  private getOrCreateToday(): DailyRecord {
    const current = today();
    const found = findRecord(this.records, current);
    if (found !== null) {
      return found;
    }
    const created = new DailyRecord();
    created.date = current;
    this.records.push(created);
    return created;
  }

  private getOrCreateItem(record: DailyRecord, habitId: string): HabitCount {
    for (let i = 0; i < record.items.length; i++) {
      if (record.items[i].habitId !== habitId) {
        continue;
      }
      return record.items[i];
    }
    const created = new HabitCount();
    created.habitId = habitId;
    record.items.push(created);
    return created;
  }

  private findHabit(id: string): Habit | null {
    for (let i = 0; i < this.habits.length; i++) {
      if (this.habits[i].id === id) {
        return this.habits[i];
      }
    }
    return null;
  }

  private hasOtherWater(editingId: string): boolean {
    for (let i = 0; i < this.habits.length; i++) {
      const habit = this.habits[i];
      if (habit.type !== HabitType.WATER) {
        continue;
      }
      if (habit.id === editingId) {
        continue;
      }
      return true;
    }
    return false;
  }

  private stripHabit(id: string): void {
    for (let i = 0; i < this.records.length; i++) {
      const record = this.records[i];
      const kept: HabitCount[] = [];
      for (let j = 0; j < record.items.length; j++) {
        if (record.items[j].habitId === id) {
          continue;
        }
        kept.push(record.items[j]);
      }
      record.items = kept;
    }
  }

  private toast(message: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({ message: message, duration: 1600 });
    } catch (err) {
      hilog.error(0x0000, TAG, 'toast failed: %{public}s', `${err}`);
    }
  }
}

import { HashMap } from '@kit.ArkTS';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { addDays, formatTitle, greeting } from '../utils/DateUtil';
import { Theme } from '../utils/Theme';
import {
  DailyRecord,
  Habit,
  HabitCount,
  HabitType,
  calcStreak,
  cloneHabit,
  countOf,
  createDefaultHabits,
  createId,
  indexRecords,
  lookupRecord,
  pruneRecords,
  serializeStore
} from './HabitModel';
import { StatsPack, buildStats } from './StatsModel';
import { WaterLimit, clampGoal, clampWater } from './WaterModel';

const TAG = 'LifeTrack';

export class HabitStore {
  records: DailyRecord[] = [];
  createdAt: string = '';
  waterGoal: number = WaterLimit.DEFAULT_GOAL;
  habits: Habit[] = [];
  loadedDate: string = '';
  rangeMode: string = 'week';
  greetingText: string = '';
  dateLabel: string = '';
  todayWater: number = 0;
  ringColor: string = Theme.water;
  activeStats: StatsPack = new StatsPack();

  private recordIndex: HashMap<string, DailyRecord> = new HashMap<string, DailyRecord>();
  private generation: number = 0;
  private weekGen: number = -1;
  private monthGen: number = -1;
  private weekPack: StatsPack = new StatsPack();
  private monthPack: StatsPack = new StatsPack();

  load(createdAt: string, waterGoal: number, habits: Habit[], records: DailyRecord[]): void {
    this.createdAt = createdAt;
    this.waterGoal = waterGoal;
    this.habits = habits;
    this.records = records;
  }

  useDefaults(current: string): void {
    this.createdAt = current;
    this.waterGoal = WaterLimit.DEFAULT_GOAL;
    this.habits = createDefaultHabits(current);
    this.records = [];
    this.recompute(current);
  }

  usePreview(current: string): void {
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
    this.recompute(current);
  }

  addWater(amount: number, current: string): boolean {
    if (amount === 0) {
      return false;
    }
    this.rollTo(current);
    const record = this.getOrCreate(current);
    const next = clampWater(record.totalWater, amount);
    if (next === record.totalWater) {
      return false;
    }
    record.totalWater = next;
    this.recompute(current);
    return true;
  }

  toggleHabit(id: string, current: string): boolean {
    const habit = this.findHabit(id);
    if (habit === null || habit.type === HabitType.WATER) {
      return false;
    }
    this.rollTo(current);
    const record = this.getOrCreate(current);
    const item = this.getOrCreateItem(record, id);
    if (habit.targetCount <= 1) {
      item.count = item.count >= 1 ? 0 : 1;
      this.recompute(current);
      return true;
    }
    if (item.count >= habit.targetCount) {
      item.count = 0;
      this.recompute(current);
      return true;
    }
    item.count += 1;
    this.recompute(current);
    return true;
  }

  stepHabit(id: string, delta: number, current: string): boolean {
    if (delta === 0) {
      return false;
    }
    const habit = this.findHabit(id);
    if (habit === null) {
      return false;
    }
    if (habit.type === HabitType.WATER) {
      return this.addWater(delta, current);
    }
    this.rollTo(current);
    const record = this.getOrCreate(current);
    const item = this.getOrCreateItem(record, id);
    let next = item.count + delta;
    if (next < 0) {
      next = 0;
    }
    if (next > habit.targetCount) {
      next = habit.targetCount;
    }
    if (next === item.count) {
      return false;
    }
    item.count = next;
    this.recompute(current);
    return true;
  }

  setWaterGoal(value: number): void {
    this.waterGoal = clampGoal(value);
  }

  insertHabit(name: string, type: HabitType, target: number, icon: string, color: string, current: string): void {
    const habit = new Habit();
    habit.id = createId();
    habit.name = name;
    habit.type = type;
    habit.targetCount = target;
    habit.icon = icon;
    habit.color = color;
    habit.createdDate = current;
    const next: Habit[] = [];
    for (let i = 0; i < this.habits.length; i++) {
      next.push(this.habits[i]);
    }
    next.push(habit);
    this.habits = next;
  }

  updateHabit(id: string, name: string, type: HabitType, target: number, icon: string, color: string): boolean {
    const next: Habit[] = [];
    let found = false;
    for (let i = 0; i < this.habits.length; i++) {
      const current = this.habits[i];
      if (current.id !== id) {
        next.push(current);
        continue;
      }
      const copy = cloneHabit(current);
      copy.name = name;
      copy.type = type;
      copy.targetCount = target;
      copy.icon = icon;
      copy.color = color;
      next.push(copy);
      found = true;
    }
    if (!found) {
      return false;
    }
    this.habits = next;
    return true;
  }

  deleteHabit(id: string): void {
    const next: Habit[] = [];
    for (let i = 0; i < this.habits.length; i++) {
      if (this.habits[i].id === id) {
        continue;
      }
      next.push(this.habits[i]);
    }
    this.habits = next;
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

  findHabit(id: string): Habit | null {
    for (let i = 0; i < this.habits.length; i++) {
      if (this.habits[i].id === id) {
        return this.habits[i];
      }
    }
    return null;
  }

  hasOtherWater(editingId: string): boolean {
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

  rollTo(current: string): boolean {
    if (this.loadedDate === current) {
      return false;
    }
    this.recompute(current);
    return true;
  }

  selectRange(mode: string): boolean {
    if (mode !== 'week' && mode !== 'month') {
      return false;
    }
    if (this.rangeMode === mode && this.isStatsFresh(mode)) {
      return false;
    }
    this.rangeMode = mode;
    this.ensureStats(mode);
    this.activeStats = mode === 'month' ? this.monthPack : this.weekPack;
    return true;
  }

  recompute(current: string): void {
    this.loadedDate = current;
    this.generation += 1;
    this.rebuildIndex();
    this.greetingText = greeting(new Date().getHours());
    this.dateLabel = formatTitle(current);
    const todayRecord = lookupRecord(this.recordIndex, current);
    const water = todayRecord === null ? 0 : todayRecord.totalWater;
    // V1 改对象字段不一定刷新界面，这里换成新数组再赋回页面。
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
      copy.streak = calcStreak(copy, this.recordIndex, current, this.waterGoal);
      next.push(copy);
    }
    this.habits = next;
    this.todayWater = water;
    this.ringColor = color;
    this.ensureStats(this.rangeMode);
    this.activeStats = this.rangeMode === 'month' ? this.monthPack : this.weekPack;
  }

  toJson(current: string): string {
    this.records = pruneRecords(this.records, current);
    this.rebuildIndex();
    return serializeStore(this.createdAt, this.waterGoal, this.habits, this.records);
  }

  private ensureStats(mode: string): void {
    if (mode === 'month') {
      if (this.monthGen === this.generation) {
        return;
      }
      this.monthPack = buildStats('month', this.loadedDate, this.createdAt, this.waterGoal, this.habits,
        this.recordIndex);
      this.monthGen = this.generation;
      return;
    }
    if (this.weekGen === this.generation) {
      return;
    }
    this.weekPack = buildStats('week', this.loadedDate, this.createdAt, this.waterGoal, this.habits, this.recordIndex);
    this.weekGen = this.generation;
  }

  private isStatsFresh(mode: string): boolean {
    if (mode === 'month') {
      return this.monthGen === this.generation;
    }
    return this.weekGen === this.generation;
  }

  private rebuildIndex(): void {
    this.recordIndex = indexRecords(this.records);
  }

  private getOrCreate(current: string): DailyRecord {
    const found = lookupRecord(this.recordIndex, current);
    if (found !== null) {
      return found;
    }
    const created = new DailyRecord();
    created.date = current;
    this.records.push(created);
    try {
      this.recordIndex.set(current, created);
    } catch (err) {
      hilog.error(0x0000, TAG, 'index today failed: %{public}s', `${err}`);
    }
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
}

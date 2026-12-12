import { HashMap, util } from '@kit.ArkTS';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { addDays, isDateKey, today } from '../utils/DateUtil';
import { Theme } from '../utils/Theme';
import { clampGoal } from './WaterModel';

const TAG = 'LifeTrack';

export enum HabitType {
  WATER = 'WATER',
  DIET = 'DIET',
  SLEEP = 'SLEEP',
  CUSTOM = 'CUSTOM'
}

export const MAX_HABITS: number = 20;
export const MAX_NAME_LENGTH: number = 12;
export const HISTORY_DAYS: number = 180;
const STREAK_LIMIT: number = 400;

export class HabitCount {
  habitId: string = '';
  count: number = 0;
}

export class DailyRecord {
  date: string = '';
  totalWater: number = 0;
  items: HabitCount[] = [];
}

export class Habit {
  id: string = '';
  name: string = '';
  type: HabitType = HabitType.CUSTOM;
  targetCount: number = 1;
  icon: string = '';
  color: string = '';
  createdDate: string = '';
  currentCount: number = 0;
  streak: number = 0;
  isDoneToday: boolean = false;
}

export class PersistHabit {
  id: string = '';
  name: string = '';
  type: string = HabitType.CUSTOM;
  targetCount: number = 1;
  icon: string = '';
  color: string = '';
  createdDate: string = '';
}

export class PersistRoot {
  version: number = 1;
  createdAt: string = '';
  waterGoal: number = 2000;
  habits: PersistHabit[] = [];
  records: DailyRecord[] = [];
}

export class TypeChoice {
  value: string = '';
  label: string = '';
}

export function createId(): string {
  return util.generateRandomUUID(true);
}

export function createDefaultHabits(createdDate: string): Habit[] {
  return [
    makeHabit('喝水', HabitType.WATER, 2000, '💧', Theme.water, createdDate),
    makeHabit('低糖低脂饮食', HabitType.DIET, 1, '🥗', Theme.diet, createdDate),
    makeHabit('早睡', HabitType.SLEEP, 1, '🌙', Theme.sleep, createdDate),
    makeHabit('自制饮品', HabitType.CUSTOM, 1, '☕', Theme.custom, createdDate)
  ];
}

export function cloneHabit(src: Habit): Habit {
  const copy = new Habit();
  copy.id = src.id;
  copy.name = src.name;
  copy.type = src.type;
  copy.targetCount = src.targetCount;
  copy.icon = src.icon;
  copy.color = src.color;
  copy.createdDate = src.createdDate;
  copy.currentCount = src.currentCount;
  copy.streak = src.streak;
  copy.isDoneToday = src.isDoneToday;
  return copy;
}

export function parseHabitType(value: string): HabitType {
  if (value === HabitType.WATER) {
    return HabitType.WATER;
  }
  if (value === HabitType.DIET) {
    return HabitType.DIET;
  }
  if (value === HabitType.SLEEP) {
    return HabitType.SLEEP;
  }
  return HabitType.CUSTOM;
}

export function normalizeTarget(type: HabitType, target: number): number {
  if (type === HabitType.WATER) {
    return clampGoal(target);
  }
  if (!Number.isFinite(target) || target < 1) {
    return 1;
  }
  if (target > 20) {
    return 20;
  }
  return Math.round(target);
}

export function habitHint(habit: Habit): string {
  const remain = habit.targetCount - habit.currentCount;
  if (habit.type === HabitType.WATER) {
    if (habit.isDoneToday) {
      return `今日达标 · 连续 ${habit.streak} 天`;
    }
    if (habit.streak > 0 && remain > 0) {
      return `连续 ${habit.streak} 天 · 还差 ${remain} ml`;
    }
    if (remain > 0) {
      return `还差 ${remain} ml`;
    }
    return '今天还没开始喝';
  }
  if (habit.isDoneToday) {
    return `已完成 · 连续 ${habit.streak} 天`;
  }
  if (habit.targetCount > 1) {
    if (habit.streak > 0) {
      return `${habit.currentCount}/${habit.targetCount} 次 · 连续 ${habit.streak} 天`;
    }
    return `${habit.currentCount}/${habit.targetCount} 次`;
  }
  if (habit.streak > 0) {
    return `连续 ${habit.streak} 天，今天待打卡`;
  }
  return '今天待打卡';
}

export function habitMeta(habit: Habit): string {
  if (habit.type === HabitType.WATER) {
    return `每天 ${habit.targetCount} ml`;
  }
  if (habit.targetCount <= 1) {
    return '每天 1 次';
  }
  return `每天 ${habit.targetCount} 次`;
}

export function typeChoices(): TypeChoice[] {
  return [
    makeChoice(HabitType.WATER, '饮水'),
    makeChoice(HabitType.DIET, '饮食'),
    makeChoice(HabitType.SLEEP, '睡眠'),
    makeChoice(HabitType.CUSTOM, '自定义')
  ];
}

export function iconChoices(): string[] {
  return ['💧', '🥗', '🌙', '☕', '✨', '🏃', '📖', '🧘'];
}

export function colorChoices(): string[] {
  return [Theme.water, Theme.diet, Theme.sleep, Theme.custom, Theme.good, Theme.rose];
}

export function findRecord(records: DailyRecord[], date: string): DailyRecord | null {
  for (let i = 0; i < records.length; i++) {
    if (records[i].date === date) {
      return records[i];
    }
  }
  return null;
}

export function indexRecords(records: DailyRecord[]): HashMap<string, DailyRecord> {
  const index = new HashMap<string, DailyRecord>();
  for (let i = 0; i < records.length; i++) {
    try {
      index.set(records[i].date, records[i]);
    } catch (err) {
      hilog.error(0x0000, TAG, 'index record failed: %{public}s', `${err}`);
    }
  }
  return index;
}

export function lookupRecord(index: HashMap<string, DailyRecord>, date: string): DailyRecord | null {
  try {
    if (!index.hasKey(date)) {
      return null;
    }
    return index.get(date);
  } catch (err) {
    hilog.error(0x0000, TAG, 'lookup record failed: %{public}s', `${err}`);
    return null;
  }
}

export function countOf(record: DailyRecord | null, habitId: string): number {
  if (record === null) {
    return 0;
  }
  for (let i = 0; i < record.items.length; i++) {
    if (record.items[i].habitId === habitId) {
      return record.items[i].count;
    }
  }
  return 0;
}

export function isHabitDone(habit: Habit, record: DailyRecord | null, waterGoal: number): boolean {
  if (record === null) {
    return false;
  }
  if (habit.type === HabitType.WATER) {
    return record.totalWater >= waterGoal && waterGoal > 0;
  }
  if (habit.targetCount <= 0) {
    return false;
  }
  return countOf(record, habit.id) >= habit.targetCount;
}

// 不在点击时直接 streak++。从今天往回看连续完成的日子，漏掉的那天会把连续天数打断。
export function calcStreak(habit: Habit, records: HashMap<string, DailyRecord>, today: string,
  waterGoal: number): number {
  if (!isDateKey(habit.createdDate)) {
    return 0;
  }
  let cursor = today;
  if (!isHabitDone(habit, lookupRecord(records, today), waterGoal)) {
    cursor = addDays(today, -1);
  }
  let streak = 0;
  while (streak < STREAK_LIMIT) {
    if (cursor < habit.createdDate) {
      return streak;
    }
    if (!isHabitDone(habit, lookupRecord(records, cursor), waterGoal)) {
      return streak;
    }
    streak += 1;
    cursor = addDays(cursor, -1);
  }
  return streak;
}

export function pruneRecords(records: DailyRecord[], today: string): DailyRecord[] {
  const limit = addDays(today, -HISTORY_DAYS);
  const kept: DailyRecord[] = [];
  for (let i = 0; i < records.length; i++) {
    if (records[i].date < limit) {
      continue;
    }
    kept.push(records[i]);
  }
  return kept;
}

export function serializeStore(createdAt: string, waterGoal: number, habits: Habit[], records: DailyRecord[]): string {
  const root = new PersistRoot();
  root.version = 1;
  root.createdAt = createdAt;
  root.waterGoal = waterGoal;
  for (let i = 0; i < habits.length; i++) {
    root.habits.push(toPersistHabit(habits[i]));
  }
  for (let i = 0; i < records.length; i++) {
    root.records.push(records[i]);
  }
  return JSON.stringify(root);
}

export function parseStore(raw: string): PersistRoot | null {
  if (raw.length === 0) {
    return null;
  }
  let parsed: PersistRoot;
  try {
    parsed = JSON.parse(raw) as PersistRoot;
  } catch (err) {
    hilog.error(0x0000, TAG, 'parse store failed: %{public}s', `${err}`);
    return null;
  }
  if (parsed === null || parsed === undefined || typeof parsed !== 'object') {
    return null;
  }
  return sanitize(parsed);
}

export function habitsFromPersist(items: PersistHabit[]): Habit[] {
  const habits: Habit[] = [];
  for (let i = 0; i < items.length; i++) {
    const src = items[i];
    if (src.id.length === 0 || src.name.length === 0) {
      continue;
    }
    const habit = new Habit();
    habit.id = src.id;
    habit.name = src.name;
    habit.type = parseHabitType(src.type);
    habit.targetCount = normalizeTarget(habit.type, src.targetCount);
    habit.icon = src.icon.length === 0 ? '✨' : src.icon;
    habit.color = src.color.length === 0 ? Theme.custom : src.color;
    habit.createdDate = isDateKey(src.createdDate) ? src.createdDate : today();
    habits.push(habit);
  }
  return habits;
}

function makeHabit(name: string, type: HabitType, target: number, icon: string, color: string,
  createdDate: string): Habit {
  const habit = new Habit();
  habit.id = createId();
  habit.name = name;
  habit.type = type;
  habit.targetCount = target;
  habit.icon = icon;
  habit.color = color;
  habit.createdDate = createdDate;
  return habit;
}

function makeChoice(value: string, label: string): TypeChoice {
  const item = new TypeChoice();
  item.value = value;
  item.label = label;
  return item;
}

function toPersistHabit(habit: Habit): PersistHabit {
  const item = new PersistHabit();
  item.id = habit.id;
  item.name = habit.name;
  item.type = habit.type;
  item.targetCount = habit.targetCount;
  item.icon = habit.icon;
  item.color = habit.color;
  item.createdDate = habit.createdDate;
  return item;
}

function sanitize(source: PersistRoot): PersistRoot {
  const root = new PersistRoot();
  root.version = numberOf(source.version, 1);
  const createdAt = textOf(source.createdAt);
  root.createdAt = isDateKey(createdAt) ? createdAt : today();
  root.waterGoal = clampGoal(numberOf(source.waterGoal, 2000));
  if (Array.isArray(source.habits)) {
    for (let i = 0; i < source.habits.length; i++) {
      const habit = copyHabit(source.habits[i], root.createdAt);
      if (habit === null) {
        continue;
      }
      root.habits.push(habit);
    }
  }
  if (!Array.isArray(source.records)) {
    return root;
  }
  for (let i = 0; i < source.records.length; i++) {
    const record = copyRecord(source.records[i]);
    if (record === null) {
      continue;
    }
    replaceRecord(root.records, record);
  }
  return root;
}

function copyHabit(source: PersistHabit, fallbackDate: string): PersistHabit | null {
  if (source === null || source === undefined) {
    return null;
  }
  const id = textOf(source.id);
  const name = textOf(source.name);
  if (id.length === 0 || name.length === 0) {
    return null;
  }
  const habit = new PersistHabit();
  habit.id = id;
  habit.name = name;
  habit.type = textOf(source.type);
  if (habit.type.length === 0) {
    habit.type = HabitType.CUSTOM;
  }
  habit.targetCount = numberOf(source.targetCount, 1);
  habit.icon = textOf(source.icon);
  if (habit.icon.length === 0) {
    habit.icon = '✨';
  }
  habit.color = textOf(source.color);
  if (habit.color.length === 0) {
    habit.color = Theme.custom;
  }
  const createdDate = textOf(source.createdDate);
  habit.createdDate = isDateKey(createdDate) ? createdDate : fallbackDate;
  if (!isDateKey(habit.createdDate)) {
    habit.createdDate = today();
  }
  return habit;
}

function copyRecord(source: DailyRecord): DailyRecord | null {
  if (source === null || source === undefined) {
    return null;
  }
  const date = textOf(source.date);
  if (!isDateKey(date)) {
    return null;
  }
  const record = new DailyRecord();
  record.date = date;
  record.totalWater = nonNegative(numberOf(source.totalWater, 0));
  if (!Array.isArray(source.items)) {
    return record;
  }
  for (let i = 0; i < source.items.length; i++) {
    const count = copyCount(source.items[i]);
    if (count === null) {
      continue;
    }
    record.items.push(count);
  }
  return record;
}

function copyCount(source: HabitCount): HabitCount | null {
  if (source === null || source === undefined) {
    return null;
  }
  const habitId = textOf(source.habitId);
  if (habitId.length === 0) {
    return null;
  }
  const item = new HabitCount();
  item.habitId = habitId;
  item.count = nonNegative(numberOf(source.count, 0));
  return item;
}

function replaceRecord(records: DailyRecord[], record: DailyRecord): void {
  for (let i = 0; i < records.length; i++) {
    if (records[i].date !== record.date) {
      continue;
    }
    records[i] = record;
    return;
  }
  records.push(record);
}

function textOf(value: string): string {
  if (typeof value !== 'string') {
    return '';
  }
  return value;
}

function numberOf(value: number, fallback: number): number {
  if (typeof value !== 'number' || !Number.isFinite(value)) {
    return fallback;
  }
  return value;
}

function nonNegative(value: number): number {
  if (value < 0) {
    return 0;
  }
  return Math.round(value);
}

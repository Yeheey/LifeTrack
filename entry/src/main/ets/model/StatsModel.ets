import {
  addDays,
  daysInMonth,
  formatMonthLabel,
  formatSlash,
  parseDate,
  startOfMonth,
  startOfWeek
} from '../utils/DateUtil';
import { HashMap } from '@kit.ArkTS';
import { DailyRecord, Habit, isHabitDone, lookupRecord } from './HabitModel';

export class DayMark {
  date: string = '';
  label: string = '';
  ratio: number = 0;
  isToday: boolean = false;
  isFuture: boolean = false;
  isBeforeStart: boolean = false;
  isPadding: boolean = false;
}

export class HabitStat {
  id: string = '';
  name: string = '';
  icon: string = '';
  color: string = '';
  streak: number = 0;
  rate: number = 0;
  doneDays: number = 0;
  totalDays: number = 0;
}

export class StatsPack {
  label: string = '';
  completionRate: number = 0;
  waterRate: number = 0;
  bestStreak: number = 0;
  days: DayMark[] = [];
  habits: HabitStat[] = [];
}

export function buildStats(mode: string, today: string, appCreatedAt: string, waterGoal: number, habits: Habit[],
  records: HashMap<string, DailyRecord>): StatsPack {
  const pack = new StatsPack();
  const dates = rangeDates(mode, today);
  const startDate = dates[0];
  const endDate = dates[dates.length - 1];
  if (startDate === undefined || endDate === undefined) {
    return pack;
  }
  if (mode === 'month') {
    pack.label = formatMonthLabel(today);
    pack.days = monthMarks(today, appCreatedAt, waterGoal, habits, records);
  } else {
    pack.label = `${formatSlash(startDate)} - ${formatSlash(endDate)}`;
    pack.days = marksFor(dates, today, appCreatedAt, waterGoal, habits, records);
  }
  pack.completionRate = completionRate(dates, today, appCreatedAt, waterGoal, habits, records);
  pack.waterRate = waterRate(dates, today, appCreatedAt, waterGoal, records);
  pack.bestStreak = bestStreak(habits);
  pack.habits = habitStats(dates, today, appCreatedAt, waterGoal, habits, records);
  return pack;
}

function rangeDates(mode: string, today: string): string[] {
  if (mode === 'month') {
    const start = startOfMonth(today);
    const total = daysInMonth(today);
    const dates: string[] = [];
    for (let day = 1; day <= total; day++) {
      dates.push(addDays(start, day - 1));
    }
    return dates;
  }
  const start = startOfWeek(today);
  const dates: string[] = [];
  for (let i = 0; i < 7; i++) {
    dates.push(addDays(start, i));
  }
  return dates;
}

function monthMarks(today: string, appCreatedAt: string, waterGoal: number, habits: Habit[],
  records: HashMap<string, DailyRecord>): DayMark[] {
  const marks: DayMark[] = [];
  const start = startOfMonth(today);
  const weekday = parseDate(start).getDay();
  const leading = weekday === 0 ? 6 : weekday - 1;
  for (let i = 0; i < leading; i++) {
    const pad = new DayMark();
    pad.isPadding = true;
    marks.push(pad);
  }
  const dates = rangeDates('month', today);
  const filled = marksFor(dates, today, appCreatedAt, waterGoal, habits, records);
  for (let i = 0; i < filled.length; i++) {
    marks.push(filled[i]);
  }
  return marks;
}

function marksFor(dates: string[], today: string, appCreatedAt: string, waterGoal: number, habits: Habit[],
  records: HashMap<string, DailyRecord>): DayMark[] {
  const marks: DayMark[] = [];
  for (let i = 0; i < dates.length; i++) {
    marks.push(makeMark(dates[i], today, appCreatedAt, waterGoal, habits, records));
  }
  return marks;
}

function makeMark(date: string, today: string, appCreatedAt: string, waterGoal: number, habits: Habit[],
  records: HashMap<string, DailyRecord>): DayMark {
  const mark = new DayMark();
  mark.date = date;
  mark.label = `${parseDate(date).getDate()}`;
  mark.isToday = date === today;
  if (date > today) {
    mark.isFuture = true;
    return mark;
  }
  if (date < appCreatedAt) {
    mark.isBeforeStart = true;
    return mark;
  }
  const record = lookupRecord(records, date);
  let eligible = 0;
  let done = 0;
  for (let i = 0; i < habits.length; i++) {
    const habit = habits[i];
    if (date < habit.createdDate) {
      continue;
    }
    eligible += 1;
    if (!isHabitDone(habit, record, waterGoal)) {
      continue;
    }
    done += 1;
  }
  if (eligible === 0) {
    mark.isBeforeStart = true;
    return mark;
  }
  mark.ratio = done / eligible;
  return mark;
}

function completionRate(dates: string[], today: string, appCreatedAt: string, waterGoal: number, habits: Habit[],
  records: HashMap<string, DailyRecord>): number {
  let done = 0;
  let total = 0;
  for (let i = 0; i < dates.length; i++) {
    const date = dates[i];
    if (date > today || date < appCreatedAt) {
      continue;
    }
    const record = lookupRecord(records, date);
    for (let j = 0; j < habits.length; j++) {
      const habit = habits[j];
      if (date < habit.createdDate) {
        continue;
      }
      total += 1;
      if (!isHabitDone(habit, record, waterGoal)) {
        continue;
      }
      done += 1;
    }
  }
  return percent(done, total);
}

function waterRate(dates: string[], today: string, appCreatedAt: string, waterGoal: number,
  records: HashMap<string, DailyRecord>): number {
  let hit = 0;
  let total = 0;
  for (let i = 0; i < dates.length; i++) {
    const date = dates[i];
    if (date > today || date < appCreatedAt) {
      continue;
    }
    total += 1;
    const record = lookupRecord(records, date);
    if (record === null || record.totalWater < waterGoal) {
      continue;
    }
    hit += 1;
  }
  return percent(hit, total);
}

function habitStats(dates: string[], today: string, appCreatedAt: string, waterGoal: number, habits: Habit[],
  records: HashMap<string, DailyRecord>): HabitStat[] {
  const stats: HabitStat[] = [];
  for (let i = 0; i < habits.length; i++) {
    const habit = habits[i];
    const stat = new HabitStat();
    stat.id = habit.id;
    stat.name = habit.name;
    stat.icon = habit.icon;
    stat.color = habit.color;
    stat.streak = habit.streak;
    let done = 0;
    let total = 0;
    for (let j = 0; j < dates.length; j++) {
      const date = dates[j];
      if (date > today || date < appCreatedAt || date < habit.createdDate) {
        continue;
      }
      total += 1;
      if (!isHabitDone(habit, lookupRecord(records, date), waterGoal)) {
        continue;
      }
      done += 1;
    }
    stat.doneDays = done;
    stat.totalDays = total;
    stat.rate = percent(done, total);
    stats.push(stat);
  }
  return stats;
}

function bestStreak(habits: Habit[]): number {
  let best = 0;
  for (let i = 0; i < habits.length; i++) {
    if (habits[i].streak <= best) {
      continue;
    }
    best = habits[i].streak;
  }
  return best;
}

function percent(done: number, total: number): number {
  if (total <= 0) {
    return 0;
  }
  return Math.round(done * 100 / total);
}

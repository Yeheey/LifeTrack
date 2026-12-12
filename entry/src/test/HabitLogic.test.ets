import { describe, it, expect } from '@ohos/hypium';
import { DailyRecord, Habit, HabitCount, HabitType, calcStreak, indexRecords, parseStore } from '../main/ets/model/HabitModel';
import { HabitStore } from '../main/ets/model/HabitStore';

function makeHabit(id: string, type: HabitType, target: number, created: string): Habit {
  const habit = new Habit();
  habit.id = id;
  habit.name = id;
  habit.type = type;
  habit.targetCount = target;
  habit.createdDate = created;
  return habit;
}

function makeRecord(date: string, water: number, habitId: string, count: number): DailyRecord {
  const record = new DailyRecord();
  record.date = date;
  record.totalWater = water;
  if (count <= 0) {
    return record;
  }
  const item = new HabitCount();
  item.habitId = habitId;
  item.count = count;
  record.items = [item];
  return record;
}

export default function habitLogicTest() {
  describe('calcStreak', () => {
    it('counts_today_and_yesterday', 0, () => {
      const habit = makeHabit('diet', HabitType.DIET, 1, '2026-12-01');
      const records = [
        makeRecord('2026-12-11', 0, 'diet', 1),
        makeRecord('2026-12-12', 0, 'diet', 1)
      ];
      const streak = calcStreak(habit, indexRecords(records), '2026-12-12', 2000);
      expect(streak).assertEqual(2);
    });

    it('restarts_when_yesterday_missed', 0, () => {
      const habit = makeHabit('diet', HabitType.DIET, 1, '2026-12-01');
      const records = [makeRecord('2026-12-12', 0, 'diet', 1)];
      const streak = calcStreak(habit, indexRecords(records), '2026-12-12', 2000);
      expect(streak).assertEqual(1);
    });

    it('keeps_yesterday_when_today_is_open', 0, () => {
      const habit = makeHabit('diet', HabitType.DIET, 1, '2026-12-01');
      const records = [makeRecord('2026-12-11', 0, 'diet', 1)];
      const streak = calcStreak(habit, indexRecords(records), '2026-12-12', 2000);
      expect(streak).assertEqual(1);
    });

    it('stops_when_created_date_is_empty', 0, () => {
      const habit = makeHabit('diet', HabitType.DIET, 1, '');
      const records = [makeRecord('2026-12-12', 0, 'diet', 1)];
      const streak = calcStreak(habit, indexRecords(records), '2026-12-12', 2000);
      expect(streak).assertEqual(0);
    });
  });

  describe('parseStore', () => {
    it('fills_empty_created_date_from_created_at', 0, () => {
      const raw = '{"version":1,"createdAt":"2026-12-01","waterGoal":2000,' +
        '"habits":[{"id":"a","name":"喝水","type":"WATER","targetCount":2000,"icon":"💧","color":"#1F6F8B","createdDate":""}],' +
        '"records":[]}';
      const parsed = parseStore(raw);
      if (parsed === null) {
        expect(false).assertTrue();
        return;
      }
      if (parsed.habits.length === 0) {
        expect(false).assertTrue();
        return;
      }
      const stored = parsed.habits[0];
      if (stored === undefined) {
        expect(false).assertTrue();
        return;
      }
      expect(stored.createdDate).assertEqual('2026-12-01');
    });
  });

  describe('crossDay', () => {
    it('clears_today_and_keeps_yesterday_streak', 0, () => {
      const habit = makeHabit('diet', HabitType.DIET, 1, '2026-12-10');
      const store = new HabitStore();
      store.load('2026-12-10', 2000, [habit], [makeRecord('2026-12-11', 0, 'diet', 1)]);
      store.recompute('2026-12-12');
      const shown = store.habits[0];
      if (shown === undefined) {
        expect(false).assertTrue();
        return;
      }
      expect(store.todayWater).assertEqual(0);
      expect(shown.isDoneToday).assertEqual(false);
      expect(shown.streak).assertEqual(1);
    });
  });
}

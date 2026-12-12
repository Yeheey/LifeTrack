export class WaterLimit {
  static readonly DEFAULT_GOAL: number = 2000;
  static readonly MIN_GOAL: number = 500;
  static readonly MAX_GOAL: number = 5000;
  static readonly GOAL_STEP: number = 100;
  static readonly MAX_INTAKE: number = 9999;
}

export function clampWater(current: number, delta: number): number {
  const next = current + delta;
  if (next < 0) {
    return 0;
  }
  if (next > WaterLimit.MAX_INTAKE) {
    return WaterLimit.MAX_INTAKE;
  }
  return next;
}

export function clampGoal(goal: number): number {
  if (!Number.isFinite(goal)) {
    return WaterLimit.DEFAULT_GOAL;
  }
  if (goal < WaterLimit.MIN_GOAL) {
    return WaterLimit.MIN_GOAL;
  }
  if (goal > WaterLimit.MAX_GOAL) {
    return WaterLimit.MAX_GOAL;
  }
  return Math.round(goal);
}

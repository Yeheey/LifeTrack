export function today(): string {
  return formatDate(new Date());
}

export function formatDate(date: Date): string {
  const year = date.getFullYear();
  const month = date.getMonth() + 1;
  const day = date.getDate();
  return `${year}-${pad2(month)}-${pad2(day)}`;
}

export function parseDate(dateStr: string): Date {
  const parts = dateStr.split('-');
  if (parts.length !== 3) {
    return new Date();
  }
  const year = Number(parts[0]);
  const month = Number(parts[1]);
  const day = Number(parts[2]);
  if (!Number.isFinite(year) || !Number.isFinite(month) || !Number.isFinite(day)) {
    return new Date();
  }
  return new Date(year, month - 1, day);
}

export function addDays(dateStr: string, delta: number): string {
  const date = parseDate(dateStr);
  date.setDate(date.getDate() + delta);
  return formatDate(date);
}

export function startOfWeek(dateStr: string): string {
  const day = parseDate(dateStr).getDay();
  if (day === 0) {
    return addDays(dateStr, -6);
  }
  return addDays(dateStr, 1 - day);
}

export function startOfMonth(dateStr: string): string {
  const date = parseDate(dateStr);
  return formatDate(new Date(date.getFullYear(), date.getMonth(), 1));
}

export function daysInMonth(dateStr: string): number {
  const date = parseDate(dateStr);
  return new Date(date.getFullYear(), date.getMonth() + 1, 0).getDate();
}

export function formatTitle(dateStr: string): string {
  const date = parseDate(dateStr);
  return `${date.getMonth() + 1}月${date.getDate()}日 ${weekName(date.getDay())}`;
}

export function formatSlash(dateStr: string): string {
  const date = parseDate(dateStr);
  return `${pad2(date.getMonth() + 1)}/${pad2(date.getDate())}`;
}

export function formatMonthLabel(dateStr: string): string {
  const date = parseDate(dateStr);
  return `${date.getFullYear()}年${date.getMonth() + 1}月`;
}

export function weekdayLabels(): string[] {
  return ['一', '二', '三', '四', '五', '六', '日'];
}

export function greeting(hour: number): string {
  if (hour < 5) {
    return '夜深了，喝口水再休息';
  }
  if (hour < 11) {
    return '早上好，从一杯水开始';
  }
  if (hour < 14) {
    return '中午好，记得吃得干净一点';
  }
  if (hour < 18) {
    return '下午好，把没做完的小事补上';
  }
  return '晚上了，给今天收个尾';
}

export function isDateKey(value: string): boolean {
  if (value.length !== 10) {
    return false;
  }
  const parts = value.split('-');
  if (parts.length !== 3) {
    return false;
  }
  if (parts[0].length !== 4 || parts[1].length !== 2 || parts[2].length !== 2) {
    return false;
  }
  return true;
}

function weekName(day: number): string {
  if (day === 0) {
    return '周日';
  }
  if (day === 1) {
    return '周一';
  }
  if (day === 2) {
    return '周二';
  }
  if (day === 3) {
    return '周三';
  }
  if (day === 4) {
    return '周四';
  }
  if (day === 5) {
    return '周五';
  }
  return '周六';
}

function pad2(value: number): string {
  if (value < 10) {
    return `0${value}`;
  }
  return `${value}`;
}

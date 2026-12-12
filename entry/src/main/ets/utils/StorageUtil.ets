import { preferences } from '@kit.ArkData';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { GlobalContext } from './GlobalContext';

const TAG = 'LifeTrack';
const STORE_NAME = 'lifetrack';
const DATA_KEY = 'store';
const FLUSH_DELAY_MS: number = 500;

let flushTimer: number = -1;

export class StoreRead {
  ok: boolean = false;
  raw: string = '';
}

function openStore(): preferences.Preferences | null {
  if (!GlobalContext.hasContext()) {
    return null;
  }
  try {
    const options: preferences.Options = { name: STORE_NAME };
    return preferences.getPreferencesSync(GlobalContext.getContext(), options);
  } catch (err) {
    hilog.error(0x0000, TAG, 'open store failed: %{public}s', `${err}`);
    return null;
  }
}

export function readStore(): StoreRead {
  const result = new StoreRead();
  if (!GlobalContext.hasContext()) {
    return result;
  }
  try {
    const store = openStore();
    if (store === null) {
      return result;
    }
    const value = store.getSync(DATA_KEY, '');
    result.ok = true;
    if (typeof value !== 'string') {
      return result;
    }
    result.raw = value;
    return result;
  } catch (err) {
    hilog.error(0x0000, TAG, 'read store failed: %{public}s', `${err}`);
    return result;
  }
}

export function writeStore(json: string): void {
  if (!GlobalContext.hasContext()) {
    return;
  }
  try {
    const store = openStore();
    if (store === null) {
      return;
    }
    store.putSync(DATA_KEY, json);
    scheduleFlush();
  } catch (err) {
    hilog.error(0x0000, TAG, 'write store failed: %{public}s', `${err}`);
  }
}

export function flushStoreNow(): void {
  if (flushTimer >= 0) {
    clearTimeout(flushTimer);
    flushTimer = -1;
  }
  if (!GlobalContext.hasContext()) {
    return;
  }
  try {
    const store = openStore();
    if (store === null) {
      return;
    }
    store.flushSync();
  } catch (err) {
    hilog.error(0x0000, TAG, 'flush store failed: %{public}s', `${err}`);
  }
}

function scheduleFlush(): void {
  if (flushTimer >= 0) {
    clearTimeout(flushTimer);
  }
  flushTimer = setTimeout(() => {
    flushTimer = -1;
    flushStoreNow();
  }, FLUSH_DELAY_MS);
}

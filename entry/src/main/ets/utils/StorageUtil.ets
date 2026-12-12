import { preferences } from '@kit.ArkData';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { GlobalContext } from './GlobalContext';

const TAG = 'LifeTrack';
const STORE_NAME = 'lifetrack';
const DATA_KEY = 'store';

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
    // flushSync 把今天的记录立刻落盘，杀进程后还能读回来。
    store.flushSync();
  } catch (err) {
    hilog.error(0x0000, TAG, 'write store failed: %{public}s', `${err}`);
  }
}

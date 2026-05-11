import { preferences } from '@kit.ArkData';
import { TomatoRecord, TomatoType } from '../model/TomatoTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;
const TAG = 'RdbService';
const STORE_NAME = 'tomato_records';
const KEY_TOMATOES = 'all_tomatoes';

export async function initDb(context: Context): Promise<void> {
  try {
    const p = await preferences.getPreferences(context, STORE_NAME);
    await p.put('_init', '1');
    await p.flush();
    hilog.info(DOMAIN, TAG, 'initDb success');
  } catch (e) {
    hilog.error(DOMAIN, TAG, 'initDb failed: %{public}s', JSON.stringify(e));
  }
}

export async function insertTomato(context: Context, record: TomatoRecord): Promise<void> {
  try {
    const p = await preferences.getPreferences(context, STORE_NAME);
    const all = await getAllTomatoes(context);
    all.unshift(record);
    await p.put(KEY_TOMATOES, JSON.stringify(all));
    await p.flush();
    hilog.info(DOMAIN, TAG, 'insertTomato success: %{public}s', record.type);
  } catch (e) {
    hilog.error(DOMAIN, TAG, 'insertTomato failed: %{public}s', JSON.stringify(e));
  }
}

export async function getAllTomatoes(context: Context): Promise<TomatoRecord[]> {
  try {
    const p = await preferences.getPreferences(context, STORE_NAME);
    const value = await p.get(KEY_TOMATOES, '[]');
    return JSON.parse(value as string) as TomatoRecord[];
  } catch (e) {
    hilog.error(DOMAIN, TAG, 'getAllTomatoes failed: %{public}s', JSON.stringify(e));
    return [];
  }
}

export async function getTodayTomatoes(context: Context): Promise<TomatoRecord[]> {
  try {
    const all = await getAllTomatoes(context);
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const startOfDay = today.getTime();
    return all.filter(t => !t.abandoned && t.completedAt >= startOfDay);
  } catch (e) {
    hilog.error(DOMAIN, TAG, 'getTodayTomatoes failed: %{public}s', JSON.stringify(e));
    return [];
  }
}

export interface TomatoCounts {
  normal: number;
  big: number;
  golden: number;
  rotten: number;
}

export async function getTomatoCounts(context: Context): Promise<TomatoCounts> {
  const all = await getAllTomatoes(context);
  const counts: TomatoCounts = { normal: 0, big: 0, golden: 0, rotten: 0 };
  for (const t of all) {
    if (t.type === TomatoType.NORMAL) counts.normal++;
    else if (t.type === TomatoType.BIG) counts.big++;
    else if (t.type === TomatoType.GOLDEN) counts.golden++;
    else if (t.type === TomatoType.ROTTEN) counts.rotten++;
  }
  return counts;
}

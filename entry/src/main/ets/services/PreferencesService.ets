import { preferences } from '@kit.ArkData';
import { UserSettings, DEFAULT_SETTINGS, cloneSettings } from '../model/TomatoTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;
const TAG = 'PreferencesService';
const STORE_NAME = 'tomato_settings';
const KEY_SETTINGS = 'user_settings';

let dataPreferences: preferences.Preferences | null = null;

async function getPreferences(context: Context): Promise<preferences.Preferences> {
  if (!dataPreferences) {
    dataPreferences = await preferences.getPreferences(context, STORE_NAME);
  }
  return dataPreferences;
}

export async function loadSettings(context: Context): Promise<UserSettings> {
  try {
    const prefs = await getPreferences(context);
    const value = await prefs.get(KEY_SETTINGS, JSON.stringify(DEFAULT_SETTINGS));
    return JSON.parse(value as string) as UserSettings;
  } catch (e) {
    hilog.error(DOMAIN, TAG, 'loadSettings failed: %{public}s', JSON.stringify(e));
    return cloneSettings(DEFAULT_SETTINGS);
  }
}

export async function saveSettings(context: Context, settings: UserSettings): Promise<void> {
  try {
    const prefs = await getPreferences(context);
    await prefs.put(KEY_SETTINGS, JSON.stringify(settings));
    await prefs.flush();
    hilog.info(DOMAIN, TAG, 'saveSettings success');
  } catch (e) {
    hilog.error(DOMAIN, TAG, 'saveSettings failed: %{public}s', JSON.stringify(e));
  }
}

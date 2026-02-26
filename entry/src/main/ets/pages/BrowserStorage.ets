// =====================================================
// BrowserStorage.ets
// 浏览器数据持久化层（用户首选项）
//
// 使用方式：
//   1. App 启动时：await BrowserStorage.init(context)
//   2. 读取数据：  await BrowserStorage.load(state)
//   3. 保存数据：  await BrowserStorage.save(state)  或各个单项 saveXxx
// =====================================================

import { preferences } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { BrowserState, BookmarkItem, HistoryItem, ShortcutItem, DEFAULT_SHORTCUTS } from './BrowserState';

// 存储文件名
const DB_NAME = 'browser.db';

// 所有 key 定义
const KEY_ACCENT            = 'accentColor';
const KEY_BG_URI            = 'homeBgImageUri';
const KEY_BG_HISTORY        = 'bgImageHistory';
const KEY_DARK_MODE         = 'darkMode';
const KEY_DARK_MODE_OPTION  = 'darkModeOption';
const KEY_USER_AGENT        = 'userAgent';
const KEY_SEARCH_ENGINE     = 'searchEngineId';
const KEY_CUSTOM_SEARCH_URL = 'customSearchUrl';
const KEY_SHORTCUTS         = 'shortcuts';
const KEY_SHOW_SHORTCUTS    = 'showShortcuts';
const KEY_SMART_GRIP        = 'smartGripEnabled';
const KEY_BOOKMARKS    = 'bookmarks';
const KEY_HISTORY      = 'history';

// 单例 pref 实例
let pref: preferences.Preferences | null = null;

export class BrowserStorage {
  static async saveSmartGrip(state: BrowserState): Promise<void> {
    if (!pref) return;
    try {
      await pref.put(KEY_SMART_GRIP, state.smartGripEnabled);
      await pref.flush();
    } catch (e) {
      const err = e as BusinessError;
      console.error('[BrowserStorage] saveSmartGrip failed:', err.message);
    }
  }

  // --------------------------------------------------
  // 初始化（App 启动时调用一次）
  // --------------------------------------------------
  static async init(context: Context): Promise<void> {
    try {
      pref = await preferences.getPreferences(context, DB_NAME);
    } catch (e) {
      const err = e as BusinessError;
      console.error('[BrowserStorage] init failed:', err.message);
    }
  }

  // --------------------------------------------------
  // 一次性读取所有持久化字段，写入 state
  // --------------------------------------------------
  static async load(state: BrowserState): Promise<void> {
    if (!pref) return;
    try {
      state.accentColor      = await pref.get(KEY_ACCENT,           '#2B5CE6') as string;
      state.homeBgImageUri   = await pref.get(KEY_BG_URI,           '')        as string;
      const bgHistoryJson    = await pref.get(KEY_BG_HISTORY, '') as string;
      if (bgHistoryJson) {
        const raw = JSON.parse(bgHistoryJson) as Array<Record<string, string>>;
        state.bgImageHistory = raw.map(r => r['v'] as string).filter(v => !!v);
      }
      state.darkMode         = await pref.get(KEY_DARK_MODE,        false)     as boolean;
      state.darkModeOption   = await pref.get(KEY_DARK_MODE_OPTION, 0)         as number;
      state.userAgent        = await pref.get(KEY_USER_AGENT,       '')        as string;
      state.searchEngineId   = await pref.get(KEY_SEARCH_ENGINE,    'baidu')   as string;
      state.customSearchUrl  = await pref.get(KEY_CUSTOM_SEARCH_URL,'')        as string;
      state.showShortcuts    = await pref.get(KEY_SHOW_SHORTCUTS,   true)      as boolean;
      state.smartGripEnabled = await pref.get(KEY_SMART_GRIP,       true)      as boolean;
      const shortcutsJson    = await pref.get(KEY_SHORTCUTS, '') as string;
      if (shortcutsJson) {
        try {
          const raw = JSON.parse(shortcutsJson) as Array<Record<string, number | string>>;
          state.shortcuts = raw.map((s: Record<string, number | string>) =>
          new ShortcutItem(s['id'] as number, s['name'] as string, s['url'] as string)
          );
        } catch (_) {
          state.shortcuts = DEFAULT_SHORTCUTS.map(s => new ShortcutItem(s.id, s.name, s.url));
        }
      }

      const bookmarksJson  = await pref.get(KEY_BOOKMARKS, '') as string;
      const historyJson    = await pref.get(KEY_HISTORY,   '') as string;

      if (bookmarksJson) {
        try {
          const raw = JSON.parse(bookmarksJson) as Array<Record<string, number | string>>;
          if (Array.isArray(raw) && raw.length > 0) {
            state.bookmarks = raw.map((s: Record<string, number | string>) => {
              const item = new BookmarkItem();
              item.id    = s['id']    as number;
              item.title = s['title'] as string;
              item.url   = s['url']   as string;
              return item;
            });
          }
        } catch (_) {}
      }

      if (historyJson) {
        try {
          const raw = JSON.parse(historyJson) as Array<Record<string, number | string>>;
          if (Array.isArray(raw) && raw.length > 0) {
            state.history = raw.map((s: Record<string, number | string>) => {
              const item = new HistoryItem();
              item.id    = s['id']    as number;
              item.title = s['title'] as string;
              item.url   = s['url']   as string;
              item.time  = s['time']  as string;
              return item;
            });
            state.nextHistoryId = state.history.reduce((max, h) => Math.max(max, h.id + 1), 1);
          }
        } catch (_) {}
      }

    } catch (e) {
      const err = e as BusinessError;
      console.error('[BrowserStorage] load failed:', err.message);
    }
  }

  // --------------------------------------------------
  // 保存全部（一次 flush）
  // --------------------------------------------------
  static async saveAll(state: BrowserState): Promise<void> {
    if (!pref) return;
    try {
      await pref.put(KEY_ACCENT,           state.accentColor.toString());
      await pref.put(KEY_BG_URI,           state.homeBgImageUri);
      // 添加类型声明解决未类型化的对象字面量问题
      interface BgHistoryEntry {
        v: string;
      }
      await pref.put(KEY_BG_HISTORY, JSON.stringify(state.bgImageHistory.map(v => ({ v } as BgHistoryEntry))));
      await pref.put(KEY_DARK_MODE,        state.darkMode);
      await pref.put(KEY_DARK_MODE_OPTION, state.darkModeOption);
      await pref.put(KEY_USER_AGENT,       state.userAgent);
      await pref.put(KEY_SEARCH_ENGINE,    state.searchEngineId);
      await pref.put(KEY_CUSTOM_SEARCH_URL,state.customSearchUrl);
      await pref.put(KEY_SHOW_SHORTCUTS,   state.showShortcuts);
      await pref.put(KEY_SHORTCUTS,        JSON.stringify(state.shortcuts));
      await pref.put(KEY_BOOKMARKS,   JSON.stringify(state.bookmarks));
      await pref.put(KEY_HISTORY,     JSON.stringify(state.history));
      await pref.flush();
    } catch (e) {
      const err = e as BusinessError;
      console.error('[BrowserStorage] saveAll failed:', err.message);
    }
  }

  // --------------------------------------------------
  // 单项保存（各自 flush，适合频繁变动的字段）
  // --------------------------------------------------
  static async saveTheme(state: BrowserState): Promise<void> {
    if (!pref) return;
    try {
      await pref.put(KEY_ACCENT,           state.accentColor.toString());
      await pref.put(KEY_BG_URI,           state.homeBgImageUri);
      // 添加类型声明解决未类型化的对象字面量问题
      interface BgHistoryEntry {
        v: string;
      }
      await pref.put(KEY_BG_HISTORY, JSON.stringify(state.bgImageHistory.map(v => ({ v } as BgHistoryEntry))));
      await pref.put(KEY_DARK_MODE,        state.darkMode);
      await pref.put(KEY_DARK_MODE_OPTION, state.darkModeOption);
      await pref.flush();
    } catch (e) {
      const err = e as BusinessError;
      console.error('[BrowserStorage] saveTheme failed:', err.message);
    }
  }

  static async saveBookmarks(state: BrowserState): Promise<void> {
    if (!pref) return;
    try {
      await pref.put(KEY_BOOKMARKS, JSON.stringify(state.bookmarks));
      await pref.flush();
    } catch (e) {
      const err = e as BusinessError;
      console.error('[BrowserStorage] saveBookmarks failed:', err.message);
    }
  }

  static async saveUserAgent(state: BrowserState): Promise<void> {
    if (!pref) return;
    try {
      await pref.put(KEY_USER_AGENT, state.userAgent);
      await pref.flush();
    } catch (e) {
      const err = e as BusinessError;
      console.error('[BrowserStorage] saveUserAgent failed:', err.message);
    }
  }

  static async saveHistory(state: BrowserState): Promise<void> {
    if (!pref) return;
    try {
      await pref.put(KEY_HISTORY, JSON.stringify(state.history));
      await pref.flush();
    } catch (e) {
      const err = e as BusinessError;
      console.error('[BrowserStorage] saveHistory failed:', err.message);
    }
  }

  static async saveSearchEngine(state: BrowserState): Promise<void> {
    if (!pref) return;
    try {
      await pref.put(KEY_SEARCH_ENGINE,     state.searchEngineId);
      await pref.put(KEY_CUSTOM_SEARCH_URL, state.customSearchUrl);
      await pref.flush();
    } catch (e) {
      const err = e as BusinessError;
      console.error('[BrowserStorage] saveSearchEngine failed:', err.message);
    }
  }

  static async saveShortcuts(state: BrowserState): Promise<void> {
    if (!pref) return;
    try {
      await pref.put(KEY_SHORTCUTS,      JSON.stringify(state.shortcuts));
      await pref.put(KEY_SHOW_SHORTCUTS, state.showShortcuts);
      await pref.flush();
    } catch (e) {
      const err = e as BusinessError;
      console.error('[BrowserStorage] saveShortcuts failed:', err.message);
    }
  }
}
import web_webview from '@ohos.web.webview';

// =====================================================
// 数据类
// =====================================================

export class TabItem {
  id: number = 0;
  title: string = '';
  url: string = '';
}

export class BookmarkItem {
  id: number = 0;
  title: string = '';
  url: string = '';
}

export class HistoryItem {
  id: number = 0;
  title: string = '';
  url: string = '';
  time: string = '';
}

// 下载状态枚举
export const enum DownloadStatus {
  DOWNLOADING = 'downloading',
  FINISHED    = 'finished',
  FAILED      = 'failed',
  PAUSED      = 'paused',
}

export class DownloadItem {
  guid: string = '';
  fileName: string = '';
  filePath: string = '';
  url: string = '';
  totalBytes: number = 0;
  receivedBytes: number = 0;
  speed: number = 0;           // bytes/s
  percent: number = 0;
  status: string = DownloadStatus.DOWNLOADING;
  time: string = '';
  errorCode: number = 0;
}

export interface MenuItem {
  icon: Resource;
  label: string;
  action: () => void;
}

// 快捷访问项
export class ShortcutItem {
  id: number;
  name: string;
  url: string;

  constructor(id: number = 0, name: string = '', url: string = '') {
    this.id = id;
    this.name = name;
    this.url = url;
  }
}

// 默认快捷访问列表
export const DEFAULT_SHORTCUTS: ShortcutItem[] = [
  new ShortcutItem(1, '百度',  'https://www.baidu.com'),
  new ShortcutItem(2, 'B站',   'https://www.bilibili.com'),
  new ShortcutItem(3, '知乎',  'https://www.zhihu.com'),
  new ShortcutItem(4, '微博',  'https://www.weibo.com'),
  new ShortcutItem(5, '淘宝',  'https://www.taobao.com'),
  new ShortcutItem(6, 'GitHub','https://github.com'),
  new ShortcutItem(7, '书签',  'BOOKMARK'),
  new ShortcutItem(8, '历史',  'HISTORY'),
];

// =====================================================
// 浏览器共享状态（@Observed，通过 @Provide/@Consume 跨组件共享）
// =====================================================

@Observed
export class BrowserState {
  pathStack: NavPathStack = new NavPathStack();
  controller: web_webview.WebviewController = new web_webview.WebviewController();
  accentColor: ResourceColor = '#2B5CE6';
  homeBgImageUri: string = '';
  bgImageHistory: string[] = [];   // 最近使用过的背景图（最多5张，不含当前）
  userAgent: string = '';
  darkModeOption: number = 0;
  darkMode: boolean = false;
  searchEngineId: string = 'baidu';
  customSearchUrl: string = '';
  showShortcuts: boolean = true;
  shortcuts: ShortcutItem[] = DEFAULT_SHORTCUTS.map(s => new ShortcutItem(s.id, s.name, s.url));
  smartGripEnabled: boolean = true;
  isLeftHandHeld: boolean = false; // 运行时感知，不持久化

  // 根据当前搜索引擎拼接搜索 URL
  buildSearchUrl(keyword: string): string {
    const engines: Record<string, string> = {
      'baidu':  'https://www.baidu.com/s?wd={q}',
      'quark':  'https://quark.sm.cn/s?q={q}',
      'google': 'https://www.google.com/search?q={q}',
      'sogou':  'https://www.sogou.com/web?query={q}',
      'yandex': 'https://yandex.com/search/?text={q}',
      'custom': this.customSearchUrl || 'https://www.baidu.com/s?wd={q}',
    };
    const tpl = engines[this.searchEngineId] ?? engines['baidu'];
    return tpl.replace('{q}', encodeURIComponent(keyword));
  }

  // 当前搜索引擎名称（用于 UI 显示）
  get searchEngineName(): string {
    const names: Record<string, string> = {
      'baidu': '百度', 'quark': '夸克', 'google': 'Google',
      'sogou': '搜狗', 'yandex': 'Yandex', 'custom': '自定义',
    };
    return names[this.searchEngineId] ?? '百度';
  }
  currentUrl: string = 'about:blank';
  inputUrl: string = '';
  canGoBack: boolean = false;
  canGoForward: boolean = false;
  isLoading: boolean = false;
  loadProgress: number = 0;
  pageTitle: string = '';
  browserTabs: TabItem[] = [{ id: 1, title: '', url: 'about:blank' }];
  activeBrowserTabId: number = 1;
  nextTabId: number = 2;

  bookmarks: BookmarkItem[] = [
    { id: 1, title: '百度', url: 'https://www.baidu.com' },
    { id: 2, title: 'B站', url: 'https://www.bilibili.com' },
    { id: 3, title: '知乎', url: 'https://www.zhihu.com' },
    { id: 4, title: '微博', url: 'https://www.weibo.com' },
  ];
  isBookmarked: boolean = false;
  history: HistoryItem[] = [];
  nextHistoryId: number = 1;
  downloads: DownloadItem[] = [];

  isMenuSheetShow: boolean = false;
  isBookmarkSheetShow: boolean = false;
  isHistorySheetShow: boolean = false;
  isTabsSheetShow: boolean = false;

  // =====================================================
  // 深色模式语义色（统一管理，所有组件从这里取色）
  // =====================================================

  // 图标按钮背景：浅蓝 / 深色下用 accentColor 10%
  get iconBgColor(): string {
    return this.darkMode ? this.accentColor.toString() + '1A' : '#EEF3FF';
  }

  // Tab/列表选中行背景
  get selectedRowBg(): string {
    return this.darkMode ? this.accentColor.toString() + '26' : '#F0F5FF';
  }

  // 进度条/环形背景轨道
  get trackBgColor(): string {
    return this.darkMode ? '#33FFFFFF' : '#1A000000';
  }

  // 通用卡片背景（Sheet 内容区）
  get cardBg(): ResourceColor {
    return $r('sys.color.ohos_id_color_background');
  }

  // 次级背景（Sheet 页面底色）
  get pageBg(): ResourceColor {
    return $r('sys.color.ohos_id_color_sub_background');
  }

  // 状态栏/导航栏内容色：有背景图或深色模式时用白色，否则用深色
  get statusBarContentColor(): string {
    return (this.darkMode || this.homeBgImageUri.length > 0) ? '#FFFFFF' : '#182431';
  }

  // 主页搜索框阴影色
  get searchShadowColor(): string {
    return this.darkMode ? '#2A000000' : '#102B5CE6';
  }

  // 毛玻璃卡片背景（设置页背景图模式）
  get glassBg(): string {
    return this.darkMode ? 'rgba(0,0,0,0.35)' : 'rgba(255,255,255,0.45)';
  }

  // 毛玻璃分割线
  get glassDivider(): string {
    return this.darkMode ? 'rgba(255,255,255,0.1)' : 'rgba(255,255,255,0.15)';
  }

  // 毛玻璃图标背景
  get glassIconBg(): string {
    return this.darkMode ? 'rgba(255,255,255,0.12)' : 'rgba(255,255,255,0.2)';
  }

  // 毛玻璃文字色
  get glassTextColor(): string {
    return '#FFFFFF';
  }

  // 毛玻璃次要文字色
  get glassSecondaryColor(): string {
    return this.darkMode ? 'rgba(255,255,255,0.5)' : 'rgba(255,255,255,0.7)';
  }

  formatUrl(input: string): string {
    const t = input.trim();
    if (!t) return 'https://www.baidu.com';
    if (t.startsWith('http://') || t.startsWith('https://')) return t;
    if (t.includes('.') && !t.includes(' ') && t.length > 3) return 'https://' + t;
    return this.buildSearchUrl(t);
  }

  loadUrl(input: string) {
    const url = this.formatUrl(input);
    this.currentUrl = url;
    this.inputUrl = url;
    this.checkBookmark();
    try { this.controller.loadUrl(url); } catch (_) {}
  }

  checkBookmark() {
    this.isBookmarked = this.bookmarks.some(b => b.url === this.currentUrl);
  }

  toggleBookmark() {
    if (this.isBookmarked) {
      this.bookmarks = this.bookmarks.filter(b => b.url !== this.currentUrl);
      this.isBookmarked = false;
    } else if (this.currentUrl && this.currentUrl !== 'about:blank') {
      const nb = new BookmarkItem();
      nb.id = Date.now();
      nb.title = this.pageTitle || this.currentUrl;
      nb.url = this.currentUrl;
      this.bookmarks = [nb, ...this.bookmarks];
      this.isBookmarked = true;
    }
  }

  addHistory() {
    const url = this.currentUrl;
    if (!url || url === 'about:blank') return;
    const now = new Date();
    const t = `${now.getMonth()+1}/${now.getDate()} ${now.getHours()}:${String(now.getMinutes()).padStart(2,'0')}`;
    const nh = new HistoryItem();
    nh.id = this.nextHistoryId++;
    nh.title = this.pageTitle || url;
    nh.url = url;
    nh.time = t;
    this.history = [nh, ...this.history.filter(h => h.url !== url)].slice(0, 50);
  }

  addNewTab() {
    const nt = new TabItem();
    nt.id = this.nextTabId++;
    nt.title = '';
    nt.url = 'about:blank';
    this.browserTabs = [...this.browserTabs, nt];
    this.activeBrowserTabId = nt.id;
  }

  // 返回 true 表示需要回主页
  closeTab(tabId: number): boolean {
    if (this.browserTabs.length <= 1) {
      this.browserTabs = [{ id: this.activeBrowserTabId, title: '', url: 'about:blank' }];
      return true;
    }
    const idx = this.browserTabs.findIndex(t => t.id === tabId);
    this.browserTabs = this.browserTabs.filter(t => t.id !== tabId);
    if (tabId === this.activeBrowserTabId) {
      const next = this.browserTabs[Math.min(idx, this.browserTabs.length - 1)];
      this.activeBrowserTabId = next.id;
      if (next.url === 'about:blank') return true;
      this.loadUrl(next.url);
    }
    return false;
  }

  // 返回 true 表示需要回主页（空白页）
  switchTab(tabId: number): boolean {
    const tab = this.browserTabs.find(t => t.id === tabId);
    if (!tab) return false;
    this.activeBrowserTabId = tabId;
    this.isTabsSheetShow = false;
    if (tab.url === 'about:blank') return true;
    this.loadUrl(tab.url);
    return false;
  }

  updateActiveTab() {
    this.browserTabs = this.browserTabs.map(t => {
      if (t.id === this.activeBrowserTabId) {
        const u = new TabItem();
        u.id = t.id;
        u.title = this.pageTitle;
        u.url = this.currentUrl;
        return u;
      }
      return t;
    });
  }
}
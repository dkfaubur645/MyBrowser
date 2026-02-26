import web_webview from '@ohos.web.webview';
import { ComponentContent, window } from '@kit.ArkUI';

class TabItem {
  id: number = 0;
  title: string = '';
  url: string = '';
}
class BookmarkItem {
  id: number = 0;
  title: string = '';
  url: string = '';
}
class HistoryItem {
  id: number = 0;
  title: string = '';
  url: string = '';
  time: string = '';
}
class SheetParams {
  type: string = '';
  darkMode: boolean = false;
  tabs: TabItem[] = [];
  activeTabId: number = 0;
  bookmarks: BookmarkItem[] = [];
  history: HistoryItem[] = [];
  isBookmarked: boolean = false;
  onNavigate: (url: string) => void = (_u: string) => {};
  onClose: () => void = () => {};
  onAddTab: () => void = () => {};
  onCloseTab: (id: number) => void = (_id: number) => {};
  onSwitchTab: (id: number) => void = (_id: number) => {};
  onToggleDark: () => void = () => {};
  onToggleBookmark: () => void = () => {};
  onRefresh: () => void = () => {};
  onClearHistory: () => void = () => {};
  onGoHome: () => void = () => {};
  onOpenSheet: (type: string) => void = (_t: string) => {};
}

// =====================================================
// 全局 Builder（用于 ComponentContent 弹出底部面板）
// =====================================================

@Builder
function buildBottomSheet(p: SheetParams) {
  Column() {
    // 顶部拖拽指示条
    Row()
      .width(32).height(4)
      .backgroundColor(p.darkMode ? '#3D444D' : '#E2E6ED')
      .borderRadius(2)
      .margin({ top: 12, bottom: 8 })

    if (p.type === 'menu') { buildMenuSheet(p) }
    else if (p.type === 'tabs') { buildTabsSheet(p) }
    else if (p.type === 'bookmarks') { buildListSheet(p, 'bookmarks') }
    else if (p.type === 'history') { buildListSheet(p, 'history') }
  }
  .width('100%')
  .backgroundColor(p.darkMode ? '#1C2128' : '#F8F9FC')
  .borderRadius({ topLeft: 24, topRight: 24 })
  .clip(true)
  .padding({ bottom: 24 })
}

// ---- 菜单面板 ----
@Builder
function buildMenuSheet(p: SheetParams) {
  Column() {
    Text('工具')
      .fontSize(13).fontWeight(FontWeight.Medium)
      .fontColor(p.darkMode ? '#5C6470' : '#AAB4C8')
      .width('100%').textAlign(TextAlign.Center)
      .padding({ bottom: 14 })

    Row() {
      buildMenuCell($r('sys.symbol.book'), '书签', p.darkMode,
        () => { p.onClose(); p.onOpenSheet('bookmarks'); })
      buildMenuCell($r('sys.symbol.clock'), '历史', p.darkMode,
        () => { p.onClose(); p.onOpenSheet('history'); })
      buildMenuCell($r('sys.symbol.plus_square'), '新标签', p.darkMode,
        () => { p.onAddTab(); p.onClose(); })
      buildMenuCell($r('sys.symbol.arrow_clockwise'), '刷新', p.darkMode,
        () => { p.onRefresh(); p.onClose(); })
    }
    .width('100%').justifyContent(FlexAlign.SpaceAround)
    .padding({ left: 12, right: 12, bottom: 16 })

    Row() {
      buildMenuCell(
        p.darkMode ? $r('sys.symbol.sun_max') : $r('sys.symbol.moon'),
        p.darkMode ? '日间' : '夜间', p.darkMode,
        () => { p.onToggleDark(); p.onClose(); }
      )
      buildMenuCell(
        p.isBookmarked ? $r('sys.symbol.star_fill') : $r('sys.symbol.star'),
        p.isBookmarked ? '已收藏' : '收藏', p.darkMode,
        () => { p.onToggleBookmark(); p.onClose(); }
      )
      buildMenuCell($r('sys.symbol.house'), '主页', p.darkMode,
        () => { p.onGoHome(); p.onClose(); })
      buildMenuCell($r('sys.symbol.share'), '分享', p.darkMode,
        () => { p.onClose(); })
    }
    .width('100%').justifyContent(FlexAlign.SpaceAround)
    .padding({ left: 12, right: 12 })
  }
  .width('100%')
}

@Builder
function buildMenuCell(icon: Resource, label: string, dark: boolean, action: () => void) {
  Column({ space: 8 }) {
    SymbolGlyph(icon)
      .fontSize(26)
      .fontColor([dark ? '#8B949E' : '#2B5CE6'])
      .renderingStrategy(SymbolRenderingStrategy.SINGLE)
      .width(54).height(54)
      .backgroundColor(dark ? '#252B33' : '#F0F4FF')
      .borderRadius(16)
    Text(label)
      .fontSize(11)
      .fontColor(dark ? '#8B949E' : '#6B7A8D')
  }
  .alignItems(HorizontalAlign.Center)
  .layoutWeight(1)
  .padding({ top: 4, bottom: 4 })
  .onClick(action)
}

// ---- 标签页面板 ----
@Builder
function buildTabsSheet(p: SheetParams) {
  Column() {
    Row() {
      Text('标签页')
        .fontSize(16).fontWeight(FontWeight.Bold)
        .fontColor(p.darkMode ? '#E6EDF3' : '#182431')
        .layoutWeight(1)
      Row({ space: 6 }) {
        SymbolGlyph($r('sys.symbol.plus'))
          .fontSize(14).fontColor(['#2B5CE6'])
          .renderingStrategy(SymbolRenderingStrategy.SINGLE)
        Text('新建')
          .fontSize(14).fontColor('#2B5CE6').fontWeight(FontWeight.Medium)
      }
      .onClick(() => { p.onAddTab(); p.onClose(); })
    }
    .width('100%').padding({ left: 20, right: 20, top: 4, bottom: 12 })

    Scroll() {
      Column() {
        ForEach(p.tabs, (tab: TabItem) => {
          Row() {
            SymbolGlyph($r('sys.symbol.discover_circle_fill'))
              .fontSize(18).fontColor([p.darkMode ? '#8B949E' : '#2B5CE6'])
              .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
              .width(38).height(38)
              .backgroundColor(p.darkMode ? '#252B33' : '#F0F4FF')
              .borderRadius(10).margin({ right: 12 })
            Column() {
              Text(tab.title.length > 0 ? tab.title : '新标签页')
                .fontSize(14).fontColor(p.darkMode ? '#E6EDF3' : '#182431')
                .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                .fontWeight(p.activeTabId === tab.id ? FontWeight.Medium : FontWeight.Normal)
              Text(tab.url === 'about:blank' ? '空白页' : tab.url)
                .fontSize(11).fontColor(p.darkMode ? '#484F58' : '#AAB4C8')
                .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 2 })
            }
            .layoutWeight(1).alignItems(HorizontalAlign.Start)

            SymbolGlyph($r('sys.symbol.xmark'))
              .fontSize(13).fontColor([p.darkMode ? '#484F58' : '#C0C8D8'])
              .renderingStrategy(SymbolRenderingStrategy.SINGLE)
              .width(30).height(30)
              .onClick(() => { p.onCloseTab(tab.id); })
          }
          .width('100%')
          .padding({ left: 16, right: 10, top: 10, bottom: 10 })
          .backgroundColor(p.activeTabId === tab.id
            ? (p.darkMode ? '#1E2D4A' : '#EEF3FF') : Color.Transparent)
          .borderRadius(14)
          .margin({ left: 10, right: 10, bottom: 6 })
          .onClick(() => { p.onSwitchTab(tab.id); p.onClose(); })
        })
      }
      .width('100%')
    }
    .height(300).scrollBar(BarState.Off)
  }
  .width('100%')
}

// ---- 书签/历史面板 ----
@Builder
function buildListSheet(p: SheetParams, type: string) {
  Column() {
    Row() {
      Text(type === 'bookmarks' ? '书签' : '历史记录')
        .fontSize(16).fontWeight(FontWeight.Bold)
        .fontColor(p.darkMode ? '#E6EDF3' : '#182431')
        .layoutWeight(1)
      if (type === 'history' && p.history.length > 0) {
        Text('清空')
          .fontSize(13).fontColor('#FF6B6B')
          .onClick(() => { p.onClearHistory(); p.onClose(); })
      }
    }
    .width('100%').padding({ left: 20, right: 20, top: 4, bottom: 12 })

    if ((type === 'bookmarks' && p.bookmarks.length === 0) ||
        (type === 'history' && p.history.length === 0)) {
      Column({ space: 12 }) {
        SymbolGlyph(type === 'bookmarks' ? $r('sys.symbol.book') : $r('sys.symbol.clock'))
          .fontSize(40)
          .fontColor([p.darkMode ? '#484F58' : '#AAB4C8'])
          .renderingStrategy(SymbolRenderingStrategy.SINGLE)
        Text(type === 'bookmarks' ? '暂无书签' : '暂无历史')
          .fontSize(14).fontColor(p.darkMode ? '#484F58' : '#AAB4C8')
      }
      .width('100%').height(180)
      .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
    } else {
      Scroll() {
        Column() {
          if (type === 'bookmarks') {
            ForEach(p.bookmarks, (item: BookmarkItem) => {
              Row() {
                SymbolGlyph($r('sys.symbol.star_fill'))
                  .fontSize(18).fontColor(['#F5A623'])
                  .renderingStrategy(SymbolRenderingStrategy.SINGLE)
                  .width(38).height(38)
                  .backgroundColor(p.darkMode ? '#252B33' : '#FFFBEE')
                  .borderRadius(10).margin({ right: 12 })
                Column() {
                  Text(item.title)
                    .fontSize(14).fontColor(p.darkMode ? '#E6EDF3' : '#182431')
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(item.url)
                    .fontSize(11).fontColor(p.darkMode ? '#484F58' : '#AAB4C8')
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ top: 2 })
                }
                .layoutWeight(1).alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 11, bottom: 11 })
              .borderRadius(14).margin({ left: 10, right: 10, bottom: 4 })
              .backgroundColor(p.darkMode ? '#252B33' : '#FFFFFF')
              .onClick(() => { p.onNavigate(item.url); p.onClose(); })
            })
          } else {
            ForEach(p.history, (item: HistoryItem) => {
              Row() {
                SymbolGlyph($r('sys.symbol.clock'))
                  .fontSize(18).fontColor([p.darkMode ? '#8B949E' : '#6B7A8D'])
                  .renderingStrategy(SymbolRenderingStrategy.SINGLE)
                  .width(38).height(38)
                  .backgroundColor(p.darkMode ? '#252B33' : '#F4F6FB')
                  .borderRadius(10).margin({ right: 12 })
                Column() {
                  Text(item.title)
                    .fontSize(14).fontColor(p.darkMode ? '#E6EDF3' : '#182431')
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Row() {
                    Text(item.url)
                      .fontSize(11).fontColor(p.darkMode ? '#484F58' : '#AAB4C8')
                      .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                      .layoutWeight(1)
                    Text(item.time)
                      .fontSize(11).fontColor(p.darkMode ? '#3D444D' : '#C8D0DC')
                      .margin({ left: 8 })
                  }
                  .margin({ top: 2 })
                }
                .layoutWeight(1).alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 11, bottom: 11 })
              .borderRadius(14).margin({ left: 10, right: 10, bottom: 4 })
              .backgroundColor(p.darkMode ? '#252B33' : '#FFFFFF')
              .onClick(() => { p.onNavigate(item.url); p.onClose(); })
            })
          }
        }
        .width('100%')
      }
      .height(340).scrollBar(BarState.Off)
    }
  }
  .width('100%')
}

// =====================================================
// 主组件
// =====================================================

@Entry
@Component
struct Index {
  @State pageMode: string = 'home';
  @State darkMode: boolean = false;

  // Web 状态
  @State currentUrl: string = 'about:blank';
  @State inputUrl: string = '';
  @State isEditingUrl: boolean = false;
  @State canGoBack: boolean = false;
  @State canGoForward: boolean = false;
  @State isLoading: boolean = false;
  @State loadProgress: number = 0;
  @State pageTitle: string = '';

  // 主页状态
  @State homeSearchText: string = '';
  @State showSearchSuggestions: boolean = false;
  @State logoText: string = 'MyBrowser';

  // 多标签
  @State tabs: TabItem[] = [{ id: 1, title: '', url: 'about:blank' }];
  @State activeTabId: number = 1;
  @State nextTabId: number = 2;

  // 书签 & 历史
  @State bookmarks: BookmarkItem[] = [
    { id: 1, title: '百度', url: 'https://www.baidu.com' },
    { id: 2, title: 'B站', url: 'https://www.bilibili.com' },
    { id: 3, title: '知乎', url: 'https://www.zhihu.com' },
    { id: 4, title: '微博', url: 'https://www.weibo.com' },
  ];
  @State isBookmarked: boolean = false;
  @State history: HistoryItem[] = [];
  @State nextHistoryId: number = 1;

  @Provide('appPathStack') appPathStack: NavPathStack = new NavPathStack();
  controller: web_webview.WebviewController = new web_webview.WebviewController();
  private sheetContent: ComponentContent<SheetParams> | null = null;

  // ---- 颜色系统 ----
  get cBg(): string { return this.darkMode ? '#0D1117' : '#F5F7FF'; }
  get cSurface(): string { return this.darkMode ? '#161B22' : '#FFFFFF'; }
  get cSurfaceAlt(): string { return this.darkMode ? '#21262D' : '#F4F6FB'; }
  get cTextPri(): string { return this.darkMode ? '#E6EDF3' : '#182431'; }
  get cTextSec(): string { return this.darkMode ? '#8B949E' : '#6B7A8D'; }
  get cTextHint(): string { return this.darkMode ? '#484F58' : '#AAB4C8'; }
  get cBorder(): string { return this.darkMode ? '#21262D' : '#EDEEF2'; }
  get cAccent(): string { return '#2B5CE6'; }
  get cTabBg(): string { return this.darkMode ? '#161B22' : '#FFFFFF'; }
  get cTabIcon(): string { return this.darkMode ? '#8B949E' : '#6B7A8D'; }
  get cTabIconActive(): string { return this.darkMode ? '#E6EDF3' : '#182431'; }

  aboutToAppear() {
    web_webview.WebviewController.initializeWebEngine();
    this.updateSystemBarColor();
  }

  updateSystemBarColor() {
    try {
      window.getLastWindow(getContext(this), (err, win) => {
        if (err.code) { return; }
        win.setWindowSystemBarProperties({
          statusBarColor: '#00000000',
          statusBarContentColor: this.darkMode ? '#FFFFFF' : '#182431',
          navigationBarColor: '#00000000',
          navigationBarContentColor: this.darkMode ? '#FFFFFF' : '#182431',
        });
      });
    } catch (e) {}
  }

  formatUrl(input: string): string {
    const t = input.trim();
    if (!t) return 'https://www.baidu.com';
    if (t.startsWith('http://') || t.startsWith('https://')) return t;
    if (t.includes('.') && !t.includes(' ') && t.length > 3) return 'https://' + t;
    return 'https://www.baidu.com/s?wd=' + encodeURIComponent(t);
  }

  navigateTo(input: string) {
    const url = this.formatUrl(input);
    this.currentUrl = url;
    this.inputUrl = url;
    this.pageMode = 'web';
    this.isEditingUrl = false;
    this.showSearchSuggestions = false;
    this.checkBookmark(url);
    try { this.controller.loadUrl(url); } catch (e) {}
  }

  checkBookmark(url: string) {
    this.isBookmarked = this.bookmarks.some(b => b.url === url);
  }

  toggleBookmark() {
    if (this.isBookmarked) {
      this.bookmarks = this.bookmarks.filter(b => b.url !== this.currentUrl);
      this.isBookmarked = false;
    } else if (this.currentUrl && this.currentUrl !== 'about:blank') {
      const nb = new BookmarkItem();
      nb.id = Date.now(); nb.title = this.pageTitle || this.currentUrl; nb.url = this.currentUrl;
      this.bookmarks = [nb, ...this.bookmarks];
      this.isBookmarked = true;
    }
  }

  addHistory(title: string, url: string) {
    if (!url || url === 'about:blank') return;
    const now = new Date();
    const t = `${now.getMonth()+1}/${now.getDate()} ${now.getHours()}:${String(now.getMinutes()).padStart(2,'0')}`;
    const nh = new HistoryItem();
    nh.id = this.nextHistoryId++; nh.title = title || url; nh.url = url; nh.time = t;
    this.history = [nh, ...this.history.filter(h => h.url !== url)].slice(0, 50);
  }

  addNewTab() {
    const nt = new TabItem();
    nt.id = this.nextTabId++; nt.title = ''; nt.url = 'about:blank';
    this.tabs = [...this.tabs, nt];
    this.activeTabId = nt.id;
    this.pageMode = 'home'; this.currentUrl = 'about:blank';
    this.pageTitle = ''; this.homeSearchText = '';
    this.showSearchSuggestions = false;
  }

  closeTab(tabId: number) {
    if (this.tabs.length <= 1) {
      const r = new TabItem(); r.id = this.activeTabId; r.title = ''; r.url = 'about:blank';
      this.tabs = [r]; this.pageMode = 'home'; return;
    }
    const idx = this.tabs.findIndex(t => t.id === tabId);
    this.tabs = this.tabs.filter(t => t.id !== tabId);
    if (tabId === this.activeTabId) {
      const next = this.tabs[Math.min(idx, this.tabs.length - 1)];
      this.activeTabId = next.id;
      if (next.url === 'about:blank') this.pageMode = 'home';
      else this.navigateTo(next.url);
    }
  }

  switchToTab(tabId: number) {
    const tab = this.tabs.find(t => t.id === tabId);
    if (!tab) return;
    this.activeTabId = tabId;
    if (tab.url === 'about:blank') this.pageMode = 'home';
    else this.navigateTo(tab.url);
  }

  updateActiveTab() {
    this.tabs = this.tabs.map(t => {
      if (t.id === this.activeTabId) {
        const u = new TabItem(); u.id = t.id; u.title = this.pageTitle; u.url = this.currentUrl;
        return u;
      }
      return t;
    });
  }

  openSheet(type: string) {
    this.closeSheet();
    const p = new SheetParams();
    p.type = type; p.darkMode = this.darkMode;
    p.tabs = this.tabs; p.activeTabId = this.activeTabId;
    p.bookmarks = this.bookmarks; p.history = this.history;
    p.isBookmarked = this.isBookmarked;
    p.onNavigate = (url: string) => { this.navigateTo(url); };
    p.onClose = () => { this.closeSheet(); };
    p.onAddTab = () => { this.addNewTab(); };
    p.onCloseTab = (id: number) => { this.closeTab(id); };
    p.onSwitchTab = (id: number) => { this.switchToTab(id); };
    p.onToggleDark = () => { this.darkMode = !this.darkMode; this.updateSystemBarColor(); };
    p.onToggleBookmark = () => { this.toggleBookmark(); };
    p.onRefresh = () => { try { this.controller.refresh(); } catch (e) {} };
    p.onClearHistory = () => { this.history = []; };
    p.onGoHome = () => {
      this.pageMode = 'home';
      this.homeSearchText = '';
      this.showSearchSuggestions = false;
    };
    p.onOpenSheet = (t: string) => { this.openSheet(t); };

    const uiCtx = this.getUIContext();
    const content = new ComponentContent(uiCtx, wrapBuilder(buildBottomSheet), p);
    this.sheetContent = content;
    uiCtx.getPromptAction().openCustomDialog(content, {
      alignment: DialogAlignment.Bottom,
      autoCancel: true,
      maskColor: '#00000000',
      offset: { dx: 0, dy: 0 },
      transition: TransitionEffect.translate({ y: 400 })
        .animation({ duration: 280, curve: Curve.FastOutSlowIn }),
    }).catch(() => {});
  }

  closeSheet() {
    if (this.sheetContent !== null) {
      try { this.getUIContext().getPromptAction().closeCustomDialog(this.sheetContent); } catch (e) {}
      this.sheetContent = null;
    }
  }

  // =====================================================
  // 主页
  // =====================================================
  @Builder
  buildHomePage() {
    Column() {
      Blank().layoutWeight(1)

      // Logo
      Column({ space: 8 }) {
        Text(this.logoText)
          .fontSize(36).fontWeight(FontWeight.Bold)
          .fontColor(this.cTextPri).letterSpacing(1)
        Text('智能浏览器')
          .fontSize(14).fontColor(this.cTextHint).opacity(0.7)
      }
      .margin({ bottom: 40 })
      .alignItems(HorizontalAlign.Center)

      // 搜索框
      Column({ space: 12 }) {
        Row() {
          SymbolGlyph($r('sys.symbol.magnifyingglass'))
            .fontSize(20).fontColor([this.cTextHint])
            .renderingStrategy(SymbolRenderingStrategy.SINGLE)
            .margin({ left: 20, right: 12 }).opacity(0.6)

          TextInput({ text: this.homeSearchText, placeholder: '搜索或输入网址' })
            .layoutWeight(1).height(56).fontSize(16)
            .fontColor(this.cTextPri).placeholderColor(this.cTextHint)
            .backgroundColor(Color.Transparent).caretColor(this.cAccent)
            .onChange((v: string) => {
              this.homeSearchText = v;
              this.showSearchSuggestions = v.length > 0;
            })
            .onSubmit(() => {
              if (this.homeSearchText.trim()) this.navigateTo(this.homeSearchText);
            })

          if (this.homeSearchText.length > 0) {
            SymbolGlyph($r('sys.symbol.xmark_circle_fill'))
              .fontSize(18).fontColor([this.cTextHint])
              .renderingStrategy(SymbolRenderingStrategy.SINGLE)
              .width(32).height(32).margin({ right: 8 })
              .onClick(() => {
                this.homeSearchText = '';
                this.showSearchSuggestions = false;
              })
          }

          Text('搜索')
            .fontSize(15).fontColor(this.cAccent).fontWeight(FontWeight.Medium)
            .padding({ left: 16, right: 20 })
            .onClick(() => {
              if (this.homeSearchText.trim()) this.navigateTo(this.homeSearchText);
            })
        }
        .width('85%').height(60)
        .backgroundColor(this.cSurface).borderRadius(30)
        .shadow({ radius: 32, color: this.darkMode ? '#28000000' : '#142B5CE6', offsetX: 0, offsetY: 12 })

        // 搜索建议浮层
        if (this.showSearchSuggestions) {
          Column({ space: 8 }) {
            // 搜索建议
            Row({ space: 12 }) {
              SymbolGlyph($r('sys.symbol.magnifyingglass'))
                .fontSize(14).fontColor([this.cTextHint])
                .renderingStrategy(SymbolRenderingStrategy.SINGLE).opacity(0.6)
              Text(`搜索 "${this.homeSearchText}"`)
                .fontSize(14).fontColor(this.cTextPri).layoutWeight(1)
            }
            .width('85%').height(44).padding({ left: 20, right: 20 })
            .backgroundColor(this.cSurface).borderRadius(22)
            .onClick(() => { this.navigateTo(this.homeSearchText); })

            // 直达网址建议
            Row({ space: 12 }) {
              SymbolGlyph($r('sys.symbol.globe_badge_message'))
                .fontSize(14).fontColor([this.cTextHint])
                .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY).opacity(0.6)
              Text(`访问 ${this.homeSearchText}.com`)
                .fontSize(14).fontColor(this.cTextPri).layoutWeight(1)
            }
            .width('85%').height(44).padding({ left: 20, right: 20 })
            .backgroundColor(this.cSurface).borderRadius(22)
            .onClick(() => { this.navigateTo(`https://${this.homeSearchText}.com`); })
          }
        }
      }
      .alignItems(HorizontalAlign.Center)

      // 快捷方式
      Column({ space: 20 }) {
        Text('快捷访问')
          .fontSize(16).fontWeight(FontWeight.Medium)
          .fontColor(this.cTextPri).opacity(0.8)

        Grid() {
          GridItem() { this.buildShortcut('百度', $r('sys.symbol.magnifyingglass'), 'https://www.baidu.com') }
          GridItem() { this.buildShortcut('B站', $r('sys.symbol.play_circle'), 'https://www.bilibili.com') }
          GridItem() { this.buildShortcut('知乎', $r('sys.symbol.lightbulb'), 'https://www.zhihu.com') }
          GridItem() { this.buildShortcut('微博', $r('sys.symbol.message'), 'https://www.weibo.com') }
          GridItem() { this.buildShortcut('淘宝', $r('sys.symbol.bag'), 'https://www.taobao.com') }
          GridItem() { this.buildShortcut('GitHub', $r('sys.symbol.doc_plaintext'), 'https://github.com') }
          GridItem() { this.buildShortcut('书签', $r('sys.symbol.star'), '') }
          GridItem() { this.buildShortcut('历史', $r('sys.symbol.clock'), 'HISTORY') }
        }
        .columnsTemplate('1fr 1fr 1fr 1fr')
        .rowsGap(16).columnsGap(12)
        .width('85%')
      }
      .margin({ top: 40 }).alignItems(HorizontalAlign.Center)

      Blank().layoutWeight(1)
    }
    .width('100%').layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(this.cBg)
  }

  // 快捷方式卡片（BrowserHome: buildQuickLink 样式）
  @Builder
  buildShortcut(name: string, icon: Resource, url: string) {
    Column({ space: 8 }) {
      SymbolGlyph(icon)
        .fontSize(26).fontColor([this.darkMode ? '#8B949E' : '#2B5CE6'])
        .renderingStrategy(SymbolRenderingStrategy.SINGLE)
        .width(56).height(56)
        .backgroundColor(this.darkMode ? '#252B33' : '#FFFFFF')
        .borderRadius(16)
        .shadow({ radius: 8, color: this.darkMode ? '#20000000' : '#08000000', offsetX: 0, offsetY: 4 })
      Text(name)
        .fontSize(12).fontColor(this.cTextPri).opacity(0.8)
    }
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      if (url === '') { this.openSheet('bookmarks'); }
      else if (url === 'HISTORY') { this.openSheet('history'); }
      else { this.navigateTo(url); }
    })
  }

  // =====================================================
  // 浏览模式 - 地址栏
  // =====================================================
  @Builder
  buildWebNavBar() {
    Column() {
      Row() {
        // 安全锁 / 地球图标
        SymbolGlyph(this.currentUrl.startsWith('https') ? $r('sys.symbol.lock') : $r('sys.symbol.discover_circle_fill'))
          .fontSize(14).fontColor([this.cTextHint])
          .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
          .margin({ left: 12, right: 8 }).opacity(0.6)

        if (this.isEditingUrl) {
          TextInput({ text: this.inputUrl, placeholder: '搜索或输入网址' })
            .layoutWeight(1).height(34).fontSize(14)
            .fontColor(this.cTextPri).backgroundColor(this.cSurfaceAlt)
            .placeholderColor(this.cTextHint).borderRadius(10)
            .padding({ left: 10, right: 10 }).caretColor(this.cAccent)
            .onChange((v: string) => { this.inputUrl = v; })
            .onSubmit(() => { this.navigateTo(this.inputUrl); })
            .defaultFocus(true)
        } else {
          Column() {
            Text(this.pageTitle.length > 0 ? this.pageTitle : this.currentUrl)
              .fontSize(14).fontColor(this.cTextPri).fontWeight(FontWeight.Medium)
              .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(this.currentUrl)
              .fontSize(10).fontColor(this.cTextHint)
              .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 1 })
          }
          .layoutWeight(1).alignItems(HorizontalAlign.Start)
          .onClick(() => { this.inputUrl = this.currentUrl; this.isEditingUrl = true; })
        }

        // 收藏按钮 - 已收藏用 star_fill（金色），未收藏用 star
        SymbolGlyph(this.isBookmarked ? $r('sys.symbol.star_fill') : $r('sys.symbol.star'))
          .fontSize(20)
          .fontColor([this.isBookmarked ? '#F5A623' : this.cTextSec])
          .renderingStrategy(SymbolRenderingStrategy.SINGLE)
          .width(36).height(36)
          .onClick(() => { this.toggleBookmark(); })

        // 刷新/停止按钮
        SymbolGlyph(this.isLoading ? $r('sys.symbol.xmark') : $r('sys.symbol.arrow_clockwise'))
          .fontSize(18).fontColor([this.cAccent])
          .renderingStrategy(SymbolRenderingStrategy.SINGLE)
          .width(36).height(36).margin({ right: 4 })
          .onClick(() => {
            try {
              if (this.isLoading) this.controller.stop();
              else this.controller.refresh();
            } catch (e) {}
          })
      }
      .width('100%').height(50).backgroundColor(this.cSurface).alignItems(VerticalAlign.Center)

      if (this.isLoading) {
        Progress({ value: this.loadProgress, total: 100, type: ProgressType.Linear })
          .width('100%').height(2).color(this.cAccent).backgroundColor(Color.Transparent)
      }
    }
    .width('100%')
    .shadow({ radius: 6, color: this.darkMode ? '#1A000000' : '#06000000', offsetX: 0, offsetY: 2 })
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }

  // =====================================================
  // 底部 Tab 栏（BrowserHome 风格：SymbolGlyph + 文字标签）
  // =====================================================
  @Builder
  buildBottomBar() {
    Column() {
      Divider().strokeWidth(0.5).color(this.cBorder).width('100%')

      Row() {
        // 返回
        this.buildTabBtn($r('sys.symbol.arrowshape_turn_up_left'), this.canGoBack, '返回', () => {
          try { if (this.canGoBack) this.controller.backward(); } catch (e) {}
        })
        // 前进
        this.buildTabBtn($r('sys.symbol.arrowshape_turn_up_right'), this.canGoForward, '前进', () => {
          try { if (this.canGoForward) this.controller.forward(); } catch (e) {}
        })
        // 主页
        this.buildTabBtn($r('sys.symbol.house'), true, '主页', () => {
          this.pageMode = 'home';
          this.homeSearchText = '';
          this.showSearchSuggestions = false;
        })
        // 标签页计数器
        this.buildTabCounter()
        // 菜单
        this.buildTabBtn($r('sys.symbol.ellipsis_circle'), true, '菜单', () => {
          this.openSheet('menu');
        })
      }
      .width('100%').height(60)
      .backgroundColor(this.cTabBg)
      .justifyContent(FlexAlign.SpaceAround)
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16 })
    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
  }

  // Tab 按钮（图标 + 文字）
  @Builder
  buildTabBtn(icon: Resource, enabled: boolean, label: string, onClick: () => void) {
    Column({ space: 4 }) {
      SymbolGlyph(icon)
        .fontSize(22)
        .fontColor([enabled ? this.cTabIconActive : this.cTabIcon])
        .renderingStrategy(SymbolRenderingStrategy.SINGLE)
        .opacity(enabled ? 1 : 0.35)
      Text(label)
        .fontSize(10)
        .fontColor(enabled ? this.cTabIconActive : this.cTabIcon)
        .opacity(enabled ? 0.8 : 0.35)
    }
    .width(56).height(48)
    .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
    .onClick(() => { if (enabled) onClick(); })
  }

  // 标签页计数器（folder 图标 + 红色数字徽章）
  @Builder
  buildTabCounter() {
    Column({ space: 4 }) {
      Stack({ alignContent: Alignment.TopEnd }) {
        SymbolGlyph($r('sys.symbol.folder'))
          .fontSize(24).fontColor([this.cTabIconActive])
          .renderingStrategy(SymbolRenderingStrategy.SINGLE)

        // 红色数字徽章
        Text(this.tabs.length.toString())
          .fontSize(9).fontColor('#FFFFFF').fontWeight(FontWeight.Bold)
          .backgroundColor('#FF3B30').borderRadius(7)
          .padding({ left: 3, right: 3, top: 1, bottom: 1 })
          .offset({ x: 8, y: -4 })
      }
      .width(36).height(28)

      Text('标签页')
        .fontSize(10).fontColor(this.cTabIcon).opacity(0.8)
    }
    .width(56).height(48)
    .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
    .onClick(() => { this.openSheet('tabs'); })
  }

  // =====================================================
  // build
  // =====================================================
  build() {
    Column() {
      // ---- 主页模式 ----
      if (this.pageMode === 'home') {
        Row() {
          SymbolGlyph($r('sys.symbol.discover_circle_fill'))
            .fontSize(18).fontColor([this.cTextHint])
            .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
            .padding({ left: 20 })
          Text('主页')
            .fontSize(16).fontWeight(FontWeight.Medium).fontColor(this.cTextPri)
            .layoutWeight(1).textAlign(TextAlign.Center)
          // 日夜切换
          SymbolGlyph(this.darkMode ? $r('sys.symbol.sun_max') : $r('sys.symbol.moon'))
            .fontSize(18).fontColor([this.cTextSec])
            .renderingStrategy(SymbolRenderingStrategy.SINGLE)
            .padding({ right: 20 })
            .onClick(() => { this.darkMode = !this.darkMode; this.updateSystemBarColor(); })
        }
        .width('100%').height(46).backgroundColor(this.cBg).alignItems(VerticalAlign.Center)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])

        this.buildHomePage()
      }

      // ---- 浏览模式 ----
      if (this.pageMode === 'web') {
        this.buildWebNavBar()
        Web({ src: this.currentUrl, controller: this.controller })
          .layoutWeight(1).width('100%')
          .javaScriptAccess(true).domStorageAccess(true)
          .mixedMode(MixedMode.All).cacheMode(CacheMode.Default)
          .darkMode(this.darkMode ? WebDarkMode.On : WebDarkMode.Off)
          .forceDarkAccess(this.darkMode)
          .onPageBegin((event) => {
            this.isLoading = true; this.loadProgress = 10;
            if (event) { this.currentUrl = event.url; this.inputUrl = event.url; }
            try {
              this.canGoBack = this.controller.accessBackward();
              this.canGoForward = this.controller.accessForward();
            } catch (e) {}
          })
          .onPageEnd(() => {
            this.isLoading = false; this.loadProgress = 100;
            try {
              this.pageTitle = this.controller.getTitle();
              this.canGoBack = this.controller.accessBackward();
              this.canGoForward = this.controller.accessForward();
              this.currentUrl = this.controller.getUrl();
              this.inputUrl = this.currentUrl;
              this.checkBookmark(this.currentUrl);
              this.addHistory(this.pageTitle, this.currentUrl);
              this.updateActiveTab();
            } catch (e) {}
          })
          .onProgressChange((event) => { if (event) this.loadProgress = event.newProgress; })
          .onTitleReceive((event) => { if (event) this.pageTitle = event.title; })
          .onErrorReceive(() => { this.isLoading = false; })
      }

      // 底部栏始终显示
      this.buildBottomBar()
    }
    .width('100%').height('100%')
    .backgroundColor(this.cBg)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}

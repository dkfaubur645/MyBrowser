import { BrowserState, DownloadItem, DownloadStatus } from './BrowserState';
import { MenuSheet, TabsSheet, BookmarkSheet, HistorySheet, UaSheet, DownloadSheet, SearchSheet,CookieSheet } from './BrowserSheet';
import { BrowserStorage } from './BrowserStorage';
import { webview } from '@kit.ArkWeb';
import { picker } from '@kit.CoreFileKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';
import { hdsEffect } from '@kit.UIDesignKit';

@Component
export struct BrowserPage {
  @Consume('browserState') state: BrowserState;

  @State isSearchBarShow: boolean = false;
  @State searchText: string = '';
  private searchController: TextInputController = new TextInputController();

  // 导航栏自动隐藏
  @State navBarVisible: boolean = true;
  private lastScrollY: number = 0;
  private scrollTimer: number = 0;

  // 光效光源状态（按下导航按钮时点亮）
  @State lightSourceType: hdsEffect.PointLightSourceType = hdsEffect.PointLightSourceType.NONE;

  // 弹窗触发器
  @State menuTrigger: boolean = false;
  @State tabsTrigger: boolean = false;
  @State bookmarkTrigger: boolean = false;
  @State historyTrigger: boolean = false;
  @State uaTrigger: boolean = false;
  @State downloadTrigger: boolean = false;
  @State searchTrigger: boolean = false;
  @State cookieTrigger: boolean = false;
  // 下载代理
  private delegate: webview.WebDownloadDelegate = new webview.WebDownloadDelegate();

  // 待确认的下载项（用于弹窗展示）
  @State pendingDownloadItem: webview.WebDownloadItem | null = null;
  @State pendingFileName: string = '';
  @State showDownloadConfirm: boolean = false;

  // 弹出系统文件选择器，返回 URI 字符串（直接传给 item.start）
  getDownloadUri(suggestedName: string): Promise<string> {
    return new Promise<string>(resolve => {
      try {
        const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
        const opts = new picker.DocumentSaveOptions();
        opts.pickerMode = picker.DocumentPickerMode.DOWNLOAD;
        opts.newFileNames = [suggestedName];
        const docPicker = new picker.DocumentViewPicker(ctx);
        docPicker.save(opts).then((result: Array<string>) => {
          resolve((result && result.length > 0) ? result[0] : '');
        }).catch((_: BusinessError) => { resolve(''); });
      } catch (_) { resolve(''); }
    });
  }

  // 用户点「下载」后执行：弹选择器 → 记录 → 开始
  startDownload(item: webview.WebDownloadItem) {
    const suggestedName = item.getSuggestedFileName() || 'download';
    this.getDownloadUri(suggestedName).then((uri: string) => {
      if (!uri) { item.cancel(); return; }

      // 用文件名做展示（从 URI 取最后一段）
      const displayName = uri.split('/').pop() || suggestedName;

      const d = new DownloadItem();
      d.guid     = item.getGuid();
      d.fileName = displayName;
      d.filePath = uri;
      d.url      = item.getUrl();
      d.status   = DownloadStatus.DOWNLOADING;
      const now  = new Date();
      d.time     = `${now.getMonth()+1}/${now.getDate()} ${now.getHours()}:${String(now.getMinutes()).padStart(2,'0')}`;
      this.state.downloads = [d, ...this.state.downloads];

      item.start(uri);   // 直接传 URI，不转 path
    });
  }

  aboutToDisappear() {
  }

  aboutToAppear() {

    this.delegate.onBeforeDownload((item: webview.WebDownloadItem) => {
      // 先弹确认弹窗，不直接开始
      this.pendingDownloadItem = item;
      this.pendingFileName = item.getSuggestedFileName() || 'download';
      this.showDownloadConfirm = true;
    });

    this.delegate.onDownloadUpdated((item: webview.WebDownloadItem) => {
      const guid = item.getGuid();
      // 逐字段赋值，触发 @Observed 响应式更新
      this.state.downloads = this.state.downloads.map(d => {
        if (d.guid !== guid) return d;
        const u = new DownloadItem();
        u.guid          = d.guid;
        u.fileName      = d.fileName;
        u.filePath      = d.filePath;
        u.url           = d.url;
        u.time          = d.time;
        u.errorCode     = d.errorCode;
        u.status        = DownloadStatus.DOWNLOADING;
        u.percent       = item.getPercentComplete();
        u.speed         = item.getCurrentSpeed();
        u.receivedBytes = item.getReceivedBytes();
        u.totalBytes    = item.getTotalBytes();
        return u;
      });
    });

    this.delegate.onDownloadFinish((item: webview.WebDownloadItem) => {
      const guid = item.getGuid();
      this.state.downloads = this.state.downloads.map(d => {
        if (d.guid !== guid) return d;
        const u = new DownloadItem();
        u.guid      = d.guid;
        u.fileName  = d.fileName;
        u.filePath  = d.filePath;
        u.url       = d.url;
        u.time      = d.time;
        u.totalBytes = d.totalBytes;
        u.receivedBytes = d.totalBytes;
        u.percent   = 100;
        u.speed     = 0;
        u.errorCode = 0;
        u.status    = DownloadStatus.FINISHED;
        return u;
      });
    });

    this.delegate.onDownloadFailed((item: webview.WebDownloadItem) => {
      const guid = item.getGuid();
      this.state.downloads = this.state.downloads.map(d => {
        if (d.guid !== guid) return d;
        const u = new DownloadItem();
        u.guid      = d.guid;
        u.fileName  = d.fileName;
        u.filePath  = d.filePath;
        u.url       = d.url;
        u.time      = d.time;
        u.totalBytes = d.totalBytes;
        u.receivedBytes = d.receivedBytes;
        u.percent   = d.percent;
        u.speed     = 0;
        u.status    = DownloadStatus.FAILED;
        u.errorCode = item.getLastErrorCode();
        return u;
      });
    });

    try {
      this.state.controller.setDownloadDelegate(this.delegate);
    } catch (_) {}
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.Bottom }) {

        // ---- WebView 层 ----
        RelativeContainer() {
          Web({ src: this.state.currentUrl, controller: this.state.controller })
            .id('webview')
            .alignRules({
              top: { anchor: '__container__', align: VerticalAlign.Top },
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
              right: { anchor: '__container__', align: HorizontalAlign.End },
            })
            .javaScriptAccess(true).domStorageAccess(true)
            .mixedMode(MixedMode.All).cacheMode(CacheMode.Default)
            .darkMode(this.state.darkMode ? WebDarkMode.On : WebDarkMode.Off)
            .forceDarkAccess(this.state.darkMode)
            .onPageBegin((event) => {
              this.state.isLoading = true;
              this.state.loadProgress = 10;
              if (event) { this.state.currentUrl = event.url; this.state.inputUrl = event.url; }
              try {
                if (this.state.userAgent.length > 0) {
                  this.state.controller.setCustomUserAgent(this.state.userAgent);
                }
                this.state.canGoBack = this.state.controller.accessBackward();
                this.state.canGoForward = this.state.controller.accessForward();
              } catch (_) {}
            })
            .onPageEnd(() => {
              this.state.isLoading = false; this.state.loadProgress = 100;
              try {
                this.state.pageTitle = this.state.controller.getTitle();
                this.state.canGoBack = this.state.controller.accessBackward();
                this.state.canGoForward = this.state.controller.accessForward();
                this.state.currentUrl = this.state.controller.getUrl();
                this.state.inputUrl = this.state.currentUrl;
                this.state.checkBookmark();
                this.state.addHistory();
                this.state.updateActiveTab();
                BrowserStorage.saveHistory(this.state);
              } catch (_) {}
            })
            .onProgressChange((event) => { if (event) this.state.loadProgress = event.newProgress; })
            .onTitleReceive((event) => { if (event) this.state.pageTitle = event.title; })
            .onErrorReceive(() => { this.state.isLoading = false; })
            .onScroll((event) => {
              const dy = event.yOffset - this.lastScrollY;
              this.lastScrollY = event.yOffset;
              if (dy > 8) { this.navBarVisible = false; }
              else if (dy < -8) { this.navBarVisible = true; }
              clearTimeout(this.scrollTimer);
              this.scrollTimer = setTimeout(() => { this.navBarVisible = true; }, 600);
            })
            .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

          // 进度条
          if (this.state.isLoading) {
            Progress({ value: this.state.loadProgress, total: 100, type: ProgressType.Linear })
              .id('progress').zIndex(10)
              .alignRules({
                top: { anchor: '__container__', align: VerticalAlign.Top },
                left: { anchor: '__container__', align: HorizontalAlign.Start },
                right: { anchor: '__container__', align: HorizontalAlign.End },
              })
              .width('100%').height(2)
              .color(this.state.accentColor).backgroundColor(Color.Transparent)
          }

          // 返回按钮（右上角）
          Button({ type: ButtonType.Circle, stateEffect: true }) {
            SymbolGlyph($r('sys.symbol.chevron_left'))
              .fontSize(20).fontColor([$r('sys.color.ohos_id_color_text_primary')])
              .renderingStrategy(SymbolRenderingStrategy.SINGLE)
          }
          .id('backBtn')
          .width(44).height(44)
          .backgroundColor($r('sys.color.comp_background_tertiary'))
          .backgroundBlurStyle(BlurStyle.COMPONENT_REGULAR)
          .shadow({ radius: 12, color: '#28000000', offsetX: 0, offsetY: 4 })
          .visualEffect(new hdsEffect.HdsEffectBuilder()
            .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
            .buildEffect())
          .alignRules({
            top: { anchor: '__container__', align: VerticalAlign.Top },
            right: { anchor: '__container__', align: HorizontalAlign.End },
          })
          .margin({ top: 56, right: 16 })
          .onClick(() => { this.state.pathStack.pop(); })
          .visualEffect(new hdsEffect.HdsEffectBuilder()
            .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
            .buildEffect())

          // ---- Sheet 占位组件 ----
          MenuSheet({
            trigger: this.menuTrigger,
            onOpenBookmark: () => { this.bookmarkTrigger = !this.bookmarkTrigger; },
            onOpenHistory: () => { this.historyTrigger = !this.historyTrigger; },
            onOpenUa: () => { this.uaTrigger = !this.uaTrigger; },
            onOpenDownload: () => { this.downloadTrigger = !this.downloadTrigger; },
            onOpenSearch: () => { this.searchTrigger = !this.searchTrigger; },
            onOpenCookie: () => { this.cookieTrigger = !this.cookieTrigger; },
            context: getContext(this) as common.UIAbilityContext
          })
            .id('menuSheet')
            .alignRules({
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
            })

          TabsSheet({ trigger: this.tabsTrigger })
            .id('tabsSheet')
            .alignRules({
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
            })
            .offset({ x: 1 })

          BookmarkSheet({
            trigger: this.bookmarkTrigger,
            onNavigate: (url: string) => { this.state.loadUrl(url); }
          })
            .id('bookmarkSheet')
            .alignRules({
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
            })
            .offset({ x: 2 })

          HistorySheet({
            trigger: this.historyTrigger,
            onNavigate: (url: string) => { this.state.loadUrl(url); }
          })
            .id('historySheet')
            .alignRules({
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
            })
            .offset({ x: 3 })

          UaSheet({ trigger: this.uaTrigger, hasWebview: true })
            .id('uaSheet')
            .alignRules({
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
            })
            .offset({ x: 4 })

          DownloadSheet({ trigger: this.downloadTrigger })
            .id('downloadSheet')
            .alignRules({
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
            })
            .offset({ x: 5 })

          SearchSheet({
            trigger: this.searchTrigger,
            hasWebview: true,
            onEngineChanged: (keyword: string) => {
              if (keyword) this.state.loadUrl(this.state.buildSearchUrl(keyword));
            }
          })
            .id('searchSheet')
            .alignRules({
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
            })
            .offset({ x: 6 })

          CookieSheet({ trigger: this.cookieTrigger })
            .id('cookieSheet')
            .alignRules({
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
            })
            .offset({ x: 5 })
        }
        .width('100%').height('100%')
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

        // ---- 搜索浮层 ----
        if (this.isSearchBarShow) {
          Column() {
            Row({ space: 10 }) {
              SymbolGlyph($r('sys.symbol.magnifyingglass'))
                .fontSize(20).fontColor([$r('sys.color.ohos_id_color_text_tertiary')])
                .renderingStrategy(SymbolRenderingStrategy.SINGLE)
                .margin({ left: 16 })
              TextInput({
                text: this.searchText,
                placeholder: '搜索或输入网址',
                controller: this.searchController
              })
                .layoutWeight(1).height(48).fontSize(15)
                .fontColor($r('sys.color.ohos_id_color_text_primary'))
                .placeholderColor($r('sys.color.ohos_id_color_text_tertiary'))
                .backgroundColor(Color.Transparent).caretColor(this.state.accentColor)
                .enterKeyType(EnterKeyType.Search)
                .onChange((v: string) => { this.searchText = v; })
                .onSubmit(() => {
                  if (this.searchText.trim()) {
                    this.state.loadUrl(this.searchText);
                    this.isSearchBarShow = false;
                    this.searchText = '';
                  }
                })
              if (this.searchText.length > 0) {
                Button({ type: ButtonType.Circle, stateEffect: true }) {
                  SymbolGlyph($r('sys.symbol.xmark_circle_fill'))
                    .fontSize(18).fontColor([$r('sys.color.ohos_id_color_text_tertiary')])
                    .renderingStrategy(SymbolRenderingStrategy.SINGLE)
                }
                .width(32).height(32).backgroundColor(Color.Transparent)
                .onClick(() => { this.searchText = ''; })
                .visualEffect(new hdsEffect.HdsEffectBuilder()
                  .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
                  .buildEffect())
              }
              Button({ type: ButtonType.Normal, stateEffect: true }) {
                Text('取消').fontSize(15).fontColor(this.state.accentColor)
              }
              .backgroundColor(Color.Transparent).height(40).padding({ left: 4, right: 16 })
              .onClick(() => { this.isSearchBarShow = false; this.searchText = ''; })
              .visualEffect(new hdsEffect.HdsEffectBuilder()
                .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
                .buildEffect())
            }
            .width('100%').height(64)
            .backgroundBlurStyle(BlurStyle.Regular)
            .borderRadius(28)
            .shadow({ radius: 24, color: '#1A000000', offsetX: 0, offsetY: 6 })
            .alignItems(VerticalAlign.Center)
            .visualEffect(new hdsEffect.HdsEffectBuilder()
              .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
              .buildEffect())
          }
          .width('92%').margin({ bottom: 116 })
          .translate({ y: this.navBarVisible ? 0 : 120 })
          .animation({ duration: 300, curve: Curve.EaseInOut })
          .transition(TransitionEffect.asymmetric(
            TransitionEffect.OPACITY.animation({ duration: 200, curve: Curve.EaseOut })
              .combine(TransitionEffect.translate({ y: 20 })),
            TransitionEffect.OPACITY.animation({ duration: 150, curve: Curve.EaseIn })
          ))
        }

        // ---- 底部：搜索按钮 + 导航栏 ----
        Row({ space: 10 }) {
          // 左手握持时搜索键在右，正常时在左
          if (!this.state.isLeftHandHeld || !this.state.smartGripEnabled) {
            // 搜索键（左侧）
            Button({ type: ButtonType.Circle, stateEffect: true }) {
              SymbolGlyph($r('sys.symbol.magnifyingglass'))
                .fontSize(24).fontColor([$r('sys.color.ohos_id_color_text_primary')])
                .renderingStrategy(SymbolRenderingStrategy.SINGLE)
            }
            .width(56).height(56)
            .backgroundBlurStyle(BlurStyle.COMPONENT_REGULAR)
            .shadow({ radius: 16, color: '#33000000', offsetX: 0, offsetY: 6 })
            .visualEffect(new hdsEffect.HdsEffectBuilder()
              .pointLight({
                sourceType: this.lightSourceType,
                illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER
              })
              .buildEffect())
            .onTouch((e: TouchEvent) => {
              if (e.type === TouchType.Down) { this.lightSourceType = hdsEffect.PointLightSourceType.BRIGHT; }
              else { this.lightSourceType = hdsEffect.PointLightSourceType.NONE; }
            })
            .onClick(() => {
              this.searchText = this.state.currentUrl === 'about:blank' ? '' : this.state.currentUrl;
              this.isSearchBarShow = true;
              setTimeout(() => { this.searchController.caretPosition(this.searchText.length); }, 80);
            })
          }

          // 导航栏胶囊
          Row() {
            Button({ type: ButtonType.Circle, stateEffect: true }) {
              SymbolGlyph($r('sys.symbol.arrowshape_turn_up_left'))
                .fontSize(22).fontColor([this.state.canGoBack
                ? $r('sys.color.ohos_id_color_text_primary')
                : $r('sys.color.ohos_id_color_text_tertiary')])
                .renderingStrategy(SymbolRenderingStrategy.SINGLE)
            }
            .width(52).height(56).backgroundColor(Color.Transparent)
            .enabled(this.state.canGoBack)
            .onClick(() => { try { this.state.controller.backward(); } catch (_) {} })
            .visualEffect(new hdsEffect.HdsEffectBuilder()
              .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
              .buildEffect())

            Button({ type: ButtonType.Circle, stateEffect: true }) {
              SymbolGlyph($r('sys.symbol.arrowshape_turn_up_right'))
                .fontSize(22).fontColor([this.state.canGoForward
                ? $r('sys.color.ohos_id_color_text_primary')
                : $r('sys.color.ohos_id_color_text_tertiary')])
                .renderingStrategy(SymbolRenderingStrategy.SINGLE)
            }
            .width(52).height(56).backgroundColor(Color.Transparent)
            .enabled(this.state.canGoForward)
            .onClick(() => { try { this.state.controller.forward(); } catch (_) {} })
            .visualEffect(new hdsEffect.HdsEffectBuilder()
              .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
              .buildEffect())

            Button({ type: ButtonType.Circle, stateEffect: true }) {
              SymbolGlyph($r('sys.symbol.house'))
                .fontSize(22).fontColor([$r('sys.color.ohos_id_color_text_primary')])
                .renderingStrategy(SymbolRenderingStrategy.SINGLE)
            }
            .width(52).height(56).backgroundColor(Color.Transparent)
            .onClick(() => { this.state.pathStack.pop(); })
            .visualEffect(new hdsEffect.HdsEffectBuilder()
              .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
              .buildEffect())

            Button({ type: ButtonType.Circle, stateEffect: true }) {
              Stack({ alignContent: Alignment.Center }) {
                SymbolGlyph($r('sys.symbol.square'))
                  .fontSize(22).fontColor([$r('sys.color.ohos_id_color_text_primary')])
                  .renderingStrategy(SymbolRenderingStrategy.SINGLE)
                Text(this.state.browserTabs.length.toString())
                  .fontSize(11).fontWeight(FontWeight.Bold)
                  .fontColor($r('sys.color.ohos_id_color_text_primary'))
                  .offset({ y: 1 })
              }.width(52).height(56)
            }
            .width(52).height(56).backgroundColor(Color.Transparent)
            .onClick(() => { this.tabsTrigger = !this.tabsTrigger; })
            .visualEffect(new hdsEffect.HdsEffectBuilder()
              .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
              .buildEffect())

            Button({ type: ButtonType.Circle, stateEffect: true }) {
              SymbolGlyph($r('sys.symbol.line_3_horizontal'))
                .fontSize(22).fontColor([$r('sys.color.ohos_id_color_text_primary')])
                .renderingStrategy(SymbolRenderingStrategy.SINGLE)
            }
            .width(52).height(56).backgroundColor(Color.Transparent)
            .onClick(() => { this.menuTrigger = !this.menuTrigger; })
            .visualEffect(new hdsEffect.HdsEffectBuilder()
              .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
              .buildEffect())
          }
          .height(64).padding({ left: 4, right: 4 })
          .borderRadius(32)
          .backgroundBlurStyle(BlurStyle.COMPONENT_REGULAR)
          .shadow({ radius: 32, color: '#33000000', offsetX: 0, offsetY: 8 })
          .justifyContent(FlexAlign.SpaceEvenly)
          .layoutWeight(1)
          .visualEffect(new hdsEffect.HdsEffectBuilder()
            .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
            .buildEffect())

          // 左手握持时搜索键在右侧
          if (this.state.isLeftHandHeld && this.state.smartGripEnabled) {
            Button({ type: ButtonType.Circle, stateEffect: true }) {
              SymbolGlyph($r('sys.symbol.magnifyingglass'))
                .fontSize(24).fontColor([$r('sys.color.ohos_id_color_text_primary')])
                .renderingStrategy(SymbolRenderingStrategy.SINGLE)
            }
            .width(56).height(56)
            .backgroundBlurStyle(BlurStyle.COMPONENT_REGULAR)
            .shadow({ radius: 16, color: '#33000000', offsetX: 0, offsetY: 6 })
            .visualEffect(new hdsEffect.HdsEffectBuilder()
              .pointLight({
                sourceType: this.lightSourceType,
                illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER
              })
              .buildEffect())
            .onTouch((e: TouchEvent) => {
              if (e.type === TouchType.Down) { this.lightSourceType = hdsEffect.PointLightSourceType.BRIGHT; }
              else { this.lightSourceType = hdsEffect.PointLightSourceType.NONE; }
            })
            .onClick(() => {
              this.searchText = this.state.currentUrl === 'about:blank' ? '' : this.state.currentUrl;
              this.isSearchBarShow = true;
              setTimeout(() => { this.searchController.caretPosition(this.searchText.length); }, 80);
            })
          }
        }
        .width('92%').margin({ bottom: 24 })
        .justifyContent(FlexAlign.SpaceBetween)
        .translate({ y: this.navBarVisible ? 0 : 120 })
        .animation({ duration: 300, curve: Curve.EaseInOut })

        // ---- 下载确认弹窗 ----
        if (this.showDownloadConfirm) {
          Stack({ alignContent: Alignment.Center }) {
            Column()
              .width('100%').height('100%')
              .backgroundColor('#66000000')
              .onClick(() => {
                this.showDownloadConfirm = false;
                if (this.pendingDownloadItem) { this.pendingDownloadItem.cancel(); }
                this.pendingDownloadItem = null;
              })
            Column({ space: 0 }) {
              Text('下载文件').fontSize(18).fontWeight(FontWeight.Medium)
                .fontColor($r('sys.color.ohos_id_color_text_primary'))
                .padding({ top: 24, bottom: 4, left: 24, right: 24 }).width('100%')
              Text(this.pendingDownloadItem?.getSuggestedFileName() ?? '')
                .fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary'))
                .padding({ left: 24, right: 24, bottom: 20 }).width('100%')
              Divider().strokeWidth(0.5).color($r('sys.color.ohos_id_color_list_separator'))
              Row() {
                Button({ type: ButtonType.Normal, stateEffect: true }) {
                  Text('取消').fontSize(16).fontColor($r('sys.color.ohos_id_color_text_secondary'))
                }
                .layoutWeight(1).height(52).backgroundColor(Color.Transparent)
                .onClick(() => {
                  this.showDownloadConfirm = false;
                  if (this.pendingDownloadItem) { this.pendingDownloadItem.cancel(); }
                  this.pendingDownloadItem = null;
                })
                Divider().vertical(true).strokeWidth(0.5)
                  .color($r('sys.color.ohos_id_color_list_separator')).height(52)
                Button({ type: ButtonType.Normal, stateEffect: true }) {
                  Text('下载').fontSize(16).fontColor(this.state.accentColor).fontWeight(FontWeight.Medium)
                }
                .layoutWeight(1).height(52).backgroundColor(Color.Transparent)
                .onClick(() => {
                  this.showDownloadConfirm = false;
                  const item = this.pendingDownloadItem;
                  this.pendingDownloadItem = null;
                  if (item) { this.startDownload(item); }
                })
              }
              .width('100%')
            }
            .width('82%')
            .backgroundColor($r('sys.color.ohos_id_color_background'))
            .borderRadius(20)
            .shadow({ radius: 40, color: '#33000000', offsetX: 0, offsetY: 8 })
            .visualEffect(new hdsEffect.HdsEffectBuilder()
              .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
              .buildEffect())
          }
          .width('100%').height('100%')
          .zIndex(999)
          .transition(TransitionEffect.OPACITY.animation({ duration: 180, curve: Curve.EaseOut }))
        }
      }
      .width('100%').height('100%')
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    }
    .hideTitleBar(true)
    .width('100%').height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
import {
  LengthMetrics,
  SymbolGlyphModifier,
  window,
  mediaquery
} from '@kit.ArkUI';
import { hdsMaterial } from '@hms.hds.hdsMaterial';
import { hdsEffect } from '@kit.UIDesignKit';
import {
  DividerShowType,
  HdsNavigation,
  HdsNavigationTitleMode,
  HdsTabs,
  HdsTabsController,
  ScrollEffectType,
} from '@kit.UIDesignKit';
import web_webview from '@ohos.web.webview';
import { BrowserState, MenuItem, ShortcutItem } from './BrowserState';
import { BrowserPage } from './BrowserPage';
import { BookmarkSheet, HistorySheet, ColorSheet, UaSheet, DownloadSheet, SearchSheet, ShortcutSheet,CookieSheet } from './BrowserSheet';
import { BrowserStorage } from './BrowserStorage';
import { scanCore, scanBarcode } from '@kit.ScanKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { motion } from '@kit.MultimodalAwarenessKit';

// =====================================================
// 主组件
// =====================================================

@Entry
@Component
struct Index {

  @State currentIndex: number = 0;
  private tabsController: HdsTabsController = new HdsTabsController();
  private settingsScroller: Scroller = new Scroller();
  @State lightSourceType: hdsEffect.PointLightSourceType = hdsEffect.PointLightSourceType.NONE;

  @Provide('browserState') state: BrowserState = new BrowserState();

  @State homeSearchText: string = '';
  @State showSearchSuggestions: boolean = false;

  // 弹窗触发器
  @State bookmarkTrigger: boolean = false;
  @State historyTrigger: boolean = false;
  @State colorTrigger: boolean = false;
  @State uaTrigger: boolean = false;
  @State downloadTrigger: boolean = false;
  @State searchTrigger: boolean = false;
  @State shortcutTrigger: boolean = false;
  @State isEditingShortcuts: boolean = false;
  @State dragFromIdx: number = -1;
  @State cookieTrigger: boolean = false;

  // 智感握姿：在顶层组件统一管理 motion 订阅
  // 这样开关切换时可以直接控制订阅状态，不依赖子页面生命周期
  private holdingHandCallback: Callback<motion.HoldingHandStatus> =
    (data: motion.HoldingHandStatus) => {
      this.state.isLeftHandHeld = (data === motion.HoldingHandStatus.LEFT_HAND_HELD);
    };

  aboutToAppear() {
    web_webview.WebviewController.initializeWebEngine();
    BrowserStorage.init(getContext(this)).then(() => {
      BrowserStorage.load(this.state).then(() => {
        this.syncStatusBar();
        // 存储加载完后再决定是否订阅
        if (this.state.smartGripEnabled) {
          try {
            motion.on('holdingHandChanged', this.holdingHandCallback);
          } catch (err) {
            const e = err as BusinessError;
            console.error('[SmartGrip] motion.on failed:', e.code, e.message);
          }
        }
      });
    });
  }

  aboutToDisappear() {
    try {
      motion.off('holdingHandChanged', this.holdingHandCallback);
    } catch (_) {}
  }

  syncStatusBar() {
    try {
      window.getLastWindow(getContext(this), (err, win) => {
        if (err.code) return;
        const c = this.state.statusBarContentColor;
        win.setWindowSystemBarProperties({
          statusBarColor: '#00000000',
          statusBarContentColor: c,
          navigationBarColor: '#00000000',
          navigationBarContentColor: c,
        });
      });
    } catch (_) {}
  }

  openBrowser(url: string) {
    this.state.loadUrl(url);
    this.state.pathStack.pushPathByName('BrowserPage', url);
  }

  startScan() {
    const options: scanBarcode.ScanOptions = {
      scanTypes: [scanCore.ScanType.ALL],
      enableMultiMode: true,
      enableAlbum: true
    };
    try {
      scanBarcode.startScanForResult(getContext(this), options)
        .then((result: scanBarcode.ScanResult) => {
          const text = result.originalValue;
          if (text) { this.openBrowser(text); }
        })
        .catch((_: BusinessError) => {});
    } catch (_) {}
  }

  // =====================================================
  // TabBar 工厂
  // =====================================================

  private makeTabSymbol(icon: Resource): TabBarSymbol {
    return {
      normal: new SymbolGlyphModifier(icon)
        .fontSize(24).fontColor([$r('sys.color.ohos_id_color_text_secondary')])
        .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY),
      selected: new SymbolGlyphModifier(icon)
        .fontSize(24).fontColor([this.state.accentColor])
        .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
        .symbolEffect(new BounceSymbolEffect(EffectScope.WHOLE, EffectDirection.DOWN))
    };
  }

  private makeTabStyle(icon: Resource, title: string): BottomTabBarStyle {
    return BottomTabBarStyle.of(this.makeTabSymbol(icon), title)
      .labelStyle({
        selectedColor: this.state.accentColor,
        unselectedColor: $r('sys.color.ohos_id_color_text_secondary')
      })
      .padding(0);
  }

  // =====================================================
  // 主页弹窗内容 Builder（传给 BrowserSheetPanel）
  // =====================================================

  // =====================================================
  // 主页内容
  // =====================================================

  @Builder
  buildHomeContent() {
    Stack({ alignContent: Alignment.TopStart }) {

      // 背景图层（有图时铺满）
      if (this.state.homeBgImageUri.length > 0) {
        Image(this.state.homeBgImageUri)
          .width('100%').height('100%')
          .objectFit(ImageFit.Cover)
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      }

      Scroll() {
        Column() {
          Row().width('100%').height(94)

          Column({ space: 12 }) {
            // Logo
            Stack({ alignContent: Alignment.Center }) {
              Row()
              Image($r('app.media.logo'))
                .width(150).height(150).objectFit(ImageFit.Contain)
            }
            .margin({ bottom: 8 })

            Row() {
              SymbolGlyph($r('sys.symbol.magnifyingglass'))
                .fontSize(20).fontColor([$r('sys.color.ohos_id_color_text_tertiary')])
                .renderingStrategy(SymbolRenderingStrategy.SINGLE).margin({ left: 20, right: 12 })
              TextInput({ text: this.homeSearchText, placeholder: '搜索或输入网址' })
                .layoutWeight(1).height(56).fontSize(16)
                .fontColor($r('sys.color.ohos_id_color_text_primary'))
                .placeholderColor($r('sys.color.ohos_id_color_text_tertiary'))
                .backgroundColor(Color.Transparent).caretColor(this.state.accentColor)
                .onChange((v: string) => { this.homeSearchText = v; this.showSearchSuggestions = v.length > 0; })
                .onSubmit(() => { if (this.homeSearchText.trim()) this.openBrowser(this.homeSearchText); })
              if (this.homeSearchText.length > 0) {
                Button({ type: ButtonType.Circle, stateEffect: true }) {
                  SymbolGlyph($r('sys.symbol.xmark_circle_fill'))
                    .fontSize(18).fontColor([$r('sys.color.ohos_id_color_text_tertiary')])
                    .renderingStrategy(SymbolRenderingStrategy.SINGLE)
                }
                .width(32).height(32).backgroundColor(Color.Transparent).margin({ right: 8 })
                .onClick(() => { this.homeSearchText = ''; this.showSearchSuggestions = false; })
                .visualEffect(new hdsEffect.HdsEffectBuilder()
                  .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
                  .buildEffect())
              }
              Button({ type: ButtonType.Normal, stateEffect: true }) {
                Text('搜索').fontSize(15).fontColor(this.state.accentColor).fontWeight(FontWeight.Medium)
              }
              .backgroundColor(Color.Transparent).height(40).padding({ left: 4, right: 16 })
              .onClick(() => { if (this.homeSearchText.trim()) this.openBrowser(this.homeSearchText); })
              .visualEffect(new hdsEffect.HdsEffectBuilder()
                .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
                .buildEffect())
            }
            .width('88%').height(60)
            .backgroundColor($r('sys.color.ohos_id_color_background'))
            .borderRadius(30)
            .border({
              width: 1,
              color: this.state.homeBgImageUri.length > 0
                ? 'rgba(255,255,255,0.18)'
                : $r('sys.color.ohos_id_color_list_separator'),
              radius: 30
            })
            .shadow({ radius: 24, color: this.state.searchShadowColor, offsetX: 0, offsetY: 8 })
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

            if (this.showSearchSuggestions) {
              Column({ space: 8 }) {
                Row({ space: 12 }) {
                  SymbolGlyph($r('sys.symbol.discover_circle_fill'))
                    .fontSize(14).fontColor([$r('sys.color.ohos_id_color_text_tertiary')])
                    .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
                  Text(`访问 ${this.homeSearchText}.com`)
                    .fontSize(14).fontColor($r('sys.color.ohos_id_color_text_primary')).layoutWeight(1)
                }
                .width('88%').height(44).padding({ left: 20, right: 20 })
                .backgroundColor($r('sys.color.ohos_id_color_background')).borderRadius(22)
                .onClick(() => { this.openBrowser(`https://${this.homeSearchText}.com`); })
                .visualEffect(new hdsEffect.HdsEffectBuilder()
                  .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
                  .buildEffect())
              }
            }
          }
          .alignItems(HorizontalAlign.Center).padding({ top: 24 })

          if (this.state.showShortcuts) {
            Column({ space: 12 }) {
              Row() {
                Text('快捷访问')
                  .fontSize(16).fontWeight(FontWeight.Medium)
                  .fontColor($r('sys.color.ohos_id_color_text_primary')).opacity(0.8)
                  .layoutWeight(1)
                if (this.isEditingShortcuts) {
                  Button({ type: ButtonType.Normal, stateEffect: true }) {
                    Text('完成').fontSize(14).fontColor(this.state.accentColor)
                  }
                  .backgroundColor(Color.Transparent).height(28).padding({ left: 8, right: 0 })
                  .onClick(() => { this.isEditingShortcuts = false; })
                }
              }
              .width('88%')

              Grid() {
                ForEach(this.state.shortcuts, (item: ShortcutItem, idx: number) => {
                  GridItem() {
                    Column({ space: 8 }) {
                      Stack({ alignContent: Alignment.TopEnd }) {
                        Button({ type: ButtonType.Normal, stateEffect: true }) {
                          SymbolGlyph(
                            item.url === 'BOOKMARK' ? $r('sys.symbol.book') :
                              item.url === 'HISTORY'  ? $r('sys.symbol.clock') :
                                $r('sys.symbol.globe_badge_heart')
                          )
                            .fontSize(26).fontColor([this.state.accentColor])
                            .renderingStrategy(SymbolRenderingStrategy.SINGLE)
                        }
                        .width(56).height(56)
                        .backgroundColor($r('sys.color.ohos_id_color_background'))
                        .borderRadius(16)
                        .shadow({ radius: 8, color: '#08000000', offsetX: 0, offsetY: 4 })
                        .visualEffect(new hdsEffect.HdsEffectBuilder()
                          .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
                          .buildEffect())
                        .onClick(() => {
                          if (this.isEditingShortcuts) return;
                          if (item.url === 'BOOKMARK') this.bookmarkTrigger = !this.bookmarkTrigger;
                          else if (item.url === 'HISTORY') this.historyTrigger = !this.historyTrigger;
                          else this.openBrowser(item.url);
                        })
                        .gesture(LongPressGesture({ duration: 500 }).onAction(() => {
                          this.isEditingShortcuts = true;
                        }))

                        // 编辑模式删除角标
                        if (this.isEditingShortcuts) {
                          Button({ type: ButtonType.Circle, stateEffect: false }) {
                            SymbolGlyph($r('sys.symbol.minus_circle_fill'))
                              .fontSize(16).fontColor(['#EF4444'])
                          }
                          .width(20).height(20).backgroundColor(Color.White)
                          .offset({ x: 4, y: -4 })
                          .onClick(() => {
                            const arr = this.state.shortcuts.filter((_s: ShortcutItem, i: number) => i !== idx);
                            this.state.shortcuts = arr;
                            BrowserStorage.saveShortcuts(this.state);
                          })
                        }
                      }
                      Text(item.name)
                        .fontSize(12)
                        .fontColor($r('sys.color.ohos_id_color_text_primary')).opacity(0.8)
                        .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                    }
                    .alignItems(HorizontalAlign.Center)
                    .draggable(this.isEditingShortcuts)
                    .onDragStart(() => {
                      this.dragFromIdx = idx;
                      return undefined;
                    })
                    .onDrop(() => {
                      if (this.dragFromIdx >= 0 && this.dragFromIdx !== idx) {
                        const arr = [...this.state.shortcuts];
                        const moved = arr.splice(this.dragFromIdx, 1)[0];
                        arr.splice(idx, 0, moved);
                        this.state.shortcuts = arr;
                        BrowserStorage.saveShortcuts(this.state);
                      }
                      this.dragFromIdx = -1;
                    })
                  }
                }, (item: ShortcutItem) => item.id.toString())

                // 末尾加号（编辑模式）
                if (this.isEditingShortcuts) {
                  GridItem() {
                    Column({ space: 8 }) {
                      Button({ type: ButtonType.Normal, stateEffect: true }) {
                        SymbolGlyph($r('sys.symbol.plus'))
                          .fontSize(26).fontColor([$r('sys.color.ohos_id_color_text_tertiary')])
                          .renderingStrategy(SymbolRenderingStrategy.SINGLE)
                      }
                      .width(56).height(56)
                      .backgroundColor($r('sys.color.ohos_id_color_background'))
                      .borderRadius(16)
                      .shadow({ radius: 8, color: '#08000000', offsetX: 0, offsetY: 4 })
                      .onClick(() => { this.shortcutTrigger = !this.shortcutTrigger; })
                      .visualEffect(new hdsEffect.HdsEffectBuilder()
                        .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
                        .buildEffect())
                      Text('添加').fontSize(12)
                        .fontColor($r('sys.color.ohos_id_color_text_tertiary'))
                    }
                    .alignItems(HorizontalAlign.Center)
                  }
                }
              }
              .columnsTemplate('1fr 1fr 1fr 1fr').rowsGap(16).columnsGap(12).width('88%')
            }
            .margin({ top: 32 }).alignItems(HorizontalAlign.Center).padding({ bottom: 32 })
          }
        }
        .width('100%').alignItems(HorizontalAlign.Center)
      }
      .scrollBar(BarState.Off).edgeEffect(EdgeEffect.Spring).width('100%').height('100%')

      BookmarkSheet({ trigger: this.bookmarkTrigger, onNavigate: (url: string) => { this.openBrowser(url); } })
      HistorySheet({ trigger: this.historyTrigger, onNavigate: (url: string) => { this.openBrowser(url); } })
      ShortcutSheet({ trigger: this.shortcutTrigger })

      // 右上角扫码按钮
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        SymbolGlyph($r('sys.symbol.qrcode'))
          .fontSize(22).fontColor([$r('sys.color.ohos_id_color_text_primary')])
          .renderingStrategy(SymbolRenderingStrategy.SINGLE)
      }
      .width(44).height(44)
      .backgroundColor($r('sys.color.ohos_id_color_background'))
      .shadow({ radius: 12, color: '#14000000', offsetX: 0, offsetY: 4 })
      .position({ right: 16, top: 56 })
      .onClick(() => { this.startScan(); })
      .visualEffect(new hdsEffect.HdsEffectBuilder()
        .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
        .buildEffect())
    }
    .width('100%').height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  // =====================================================
  // 设置页内容
  // =====================================================

  // 弹 AlertDialog 让用户选深色模式
  showDarkModeDialog() {
    AlertDialog.show({
      title: '深色模式',
      message: '请选择深色模式设置',
      buttons: [
        {
          value: this.state.darkModeOption === 0 ? '✓ 跟随系统' : '跟随系统',
          action: () => {
            this.state.darkModeOption = 0;
            const listener = mediaquery.matchMediaSync('(prefers-color-scheme: dark)');
            this.state.darkMode = listener.matches;
            this.syncStatusBar();
            BrowserStorage.saveTheme(this.state);
          }
        },
        {
          value: this.state.darkModeOption === 1 ? '✓ 开启' : '开启',
          action: () => {
            this.state.darkModeOption = 1;
            this.state.darkMode = true;
            this.syncStatusBar();
            BrowserStorage.saveTheme(this.state);
          }
        },
        {
          value: this.state.darkModeOption === 2 ? '✓ 关闭' : '关闭',
          action: () => {
            this.state.darkModeOption = 2;
            this.state.darkMode = false;
            this.syncStatusBar();
            BrowserStorage.saveTheme(this.state);
          }
        }
      ]
    });
  }

  @Builder
  buildSettingsContent() {
    Stack({ alignContent: Alignment.TopStart }) {

      // 背景图层
      if (this.state.homeBgImageUri.length > 0) {
        Image(this.state.homeBgImageUri)
          .width('100%').height('100%')
          .objectFit(ImageFit.Cover)
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      }

      // 内容层
      Scroll(this.settingsScroller) {
        Column({ space: 12 }) {
          Row().width('100%').height(94)
          this.buildSettingSection('外观', [
            {
              icon: $r('sys.symbol.moon'),
              label: '深色模式',
              action: () => { this.showDarkModeDialog(); }
            } as MenuItem,
            {
              icon: $r('sys.symbol.paintpalette'),
              label: '主题颜色',
              action: () => { this.colorTrigger = !this.colorTrigger; }
            } as MenuItem,
            {
              icon: $r('sys.symbol.square_grid_2x2'),
              label: '快捷访问',
              action: () => { this.shortcutTrigger = !this.shortcutTrigger; }
            } as MenuItem,
          ])

          // 智感握姿单独一个 Toggle 卡片
          Column({ space: 6 }) {
            Column() {
              Row() {
                Button({ type: ButtonType.Circle, stateEffect: false }) {
                  SymbolGlyph($r('sys.symbol.hand'))
                    .fontSize(18).fontColor([this.state.accentColor])
                    .renderingStrategy(SymbolRenderingStrategy.SINGLE)
                }
                .width(36).height(36)
                .backgroundColor(this.state.homeBgImageUri.length > 0 ? this.state.glassIconBg : this.state.iconBgColor)
                .margin({ right: 14 })
                Column({ space: 2 }) {
                  Text('智感握姿')
                    .fontSize(16)
                    .fontColor(this.state.homeBgImageUri.length > 0
                      ? this.state.glassTextColor : $r('sys.color.ohos_id_color_text_primary'))
                  Text('左手握持时搜索键移至右侧')
                    .fontSize(12)
                    .fontColor(this.state.homeBgImageUri.length > 0
                      ? this.state.glassSecondaryColor : $r('sys.color.ohos_id_color_text_secondary'))
                }
                .alignItems(HorizontalAlign.Start).layoutWeight(1)
                Toggle({ type: ToggleType.Switch, isOn: this.state.smartGripEnabled })
                  .selectedColor(this.state.accentColor)
                  .onChange((isOn: boolean) => {
                    this.state.smartGripEnabled = isOn;
                    if (isOn) {
                      try {
                        motion.on('holdingHandChanged', this.holdingHandCallback);
                      } catch (err) {
                        const e = err as BusinessError;
                        console.error('[SmartGrip] motion.on failed:', e.code, e.message);
                      }
                    } else {
                      try {
                        motion.off('holdingHandChanged', this.holdingHandCallback);
                      } catch (err) {
                        const e = err as BusinessError;
                        console.error('[SmartGrip] motion.off failed:', e.code, e.message);
                      }
                      this.state.isLeftHandHeld = false;
                    }
                    BrowserStorage.saveSmartGrip(this.state);
                  })
              }
              .width('100%').height(64).padding({ left: 16, right: 16 })
              .alignItems(VerticalAlign.Center)
            }
            .backgroundColor(this.state.homeBgImageUri.length > 0
              ? this.state.glassBg : $r('sys.color.ohos_id_color_background'))
            .backdropBlur(this.state.homeBgImageUri.length > 0 ? 80 : 0)
            .borderRadius(16)
            .margin({ left: 16, right: 16 }).clip(true)
          }
          this.buildSettingSection('隐私与安全', [
            {
              icon: $r('sys.symbol.trash'),
              label: '清除历史记录',
              action: () => { this.state.history = []; BrowserStorage.saveHistory(this.state); }
            } as MenuItem,
            {
              icon: $r('sys.symbol.star'),
              label: '管理书签',
              action: () => { this.bookmarkTrigger = !this.bookmarkTrigger; }
            } as MenuItem,
            // 隐私与安全 section 加一项：
            {
              icon: $r('sys.symbol.cookie_slash'),
              label: 'Cookie 管理',
              action: () => { this.cookieTrigger = !this.cookieTrigger; }
            } as MenuItem,
          ])
          this.buildSettingSection('高级', [
            {
              icon: $r('sys.symbol.magnifyingglass'),
              label: '搜索引擎',
              action: () => { this.searchTrigger = !this.searchTrigger; }
            } as MenuItem,
            {
              icon: $r('sys.symbol.arrow_down_circle'),
              label: '下载管理',
              action: () => { this.downloadTrigger = !this.downloadTrigger; }
            } as MenuItem,
            {
              icon: $r('sys.symbol.network_acceleration'),
              label: 'User-Agent',
              action: () => { this.uaTrigger = !this.uaTrigger; }
            } as MenuItem,
          ])
          this.buildSettingSection('关于', [
            {
              icon: $r('sys.symbol.info_circle'),
              label: 'MyBrowser  v1.0.0',
              action: () => {}
            } as MenuItem,
          ])
        }
        .width('100%').alignItems(HorizontalAlign.Start).padding({ bottom: 120 })
      }
      .scrollBar(BarState.Off).edgeEffect(EdgeEffect.Spring).width('100%').height('100%')

      // 悬浮标题栏
      Row() {
        Text('设置')
          .fontSize(28).fontWeight(FontWeight.Bold)
          .fontColor($r('sys.color.ohos_id_color_text_primary'))
          .margin({ left: 24 })
      }
      .width('100%').height(94)
      .alignItems(VerticalAlign.Bottom)
      .padding({ bottom: 12 })
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])

      ColorSheet({ trigger: this.colorTrigger })
      UaSheet({ trigger: this.uaTrigger })
      DownloadSheet({ trigger: this.downloadTrigger })
      SearchSheet({ trigger: this.searchTrigger })
      CookieSheet({ trigger: this.cookieTrigger })
    }
    .width('100%').height('100%')
    .backgroundColor(this.state.homeBgImageUri.length > 0
      ? Color.Transparent : $r('sys.color.ohos_id_color_sub_background'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }


  @Builder
  buildSettingSection(title: string, items: Array<MenuItem>) {
    Column({ space: 6 }) {
      // 分组标题：有背景图时用白色，否则用系统次要色
      Text(title)
        .fontSize(13)
        .fontColor(this.state.homeBgImageUri.length > 0
          ? this.state.glassSecondaryColor : $r('sys.color.ohos_id_color_text_secondary'))
        .padding({ left: 32 }).width('100%')

      // 卡片：有背景图时磨砂玻璃，无背景图时纯白
      Column() {
        ForEach(items, (item: MenuItem, idx: number) => {
          Row() {
            Button({ type: ButtonType.Circle, stateEffect: false }) {
              SymbolGlyph(item.icon)
                .fontSize(18).fontColor([this.state.accentColor]).renderingStrategy(SymbolRenderingStrategy.SINGLE)
            }
            .width(36).height(36)
            .backgroundColor(this.state.homeBgImageUri.length > 0 ? this.state.glassIconBg : this.state.iconBgColor)
            .margin({ right: 14 })
            Text(item.label)
              .fontSize(16)
              .fontColor(this.state.homeBgImageUri.length > 0
                ? this.state.glassTextColor : $r('sys.color.ohos_id_color_text_primary'))
              .layoutWeight(1)
            SymbolGlyph($r('sys.symbol.chevron_right'))
              .fontSize(14)
              .fontColor([this.state.homeBgImageUri.length > 0
                ? this.state.glassSecondaryColor : $r('sys.color.ohos_id_color_text_tertiary')])
              .renderingStrategy(SymbolRenderingStrategy.SINGLE)
          }
          .width('100%').height(56).padding({ left: 16, right: 16 })
          .onClick(item.action)
          .visualEffect(new hdsEffect.HdsEffectBuilder()
            .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
            .buildEffect())

          if (idx < items.length - 1) {
            Divider().strokeWidth(0.5)
              .color(this.state.homeBgImageUri.length > 0
                ? this.state.glassDivider : $r('sys.color.ohos_id_color_list_separator'))
              .margin({ left: 66 })
          }
        })
      }
      .backgroundColor(this.state.homeBgImageUri.length > 0
        ? this.state.glassBg : $r('sys.color.ohos_id_color_background'))
      .backdropBlur(this.state.homeBgImageUri.length > 0 ? 80 : 0)
      .borderRadius(16)
      .margin({ left: 16, right: 16 }).clip(true)
    }
  }

  // =====================================================
  // build
  // =====================================================

  @Builder
  pageMap(name: string) {
    if (name === 'BrowserPage') {
      BrowserPage()
    }
  }

  build() {
    Navigation(this.state.pathStack) {
      HdsTabs({
        barPosition: BarPosition.End,
        index: this.currentIndex,
        controller: this.tabsController
      }) {

        TabContent() {
          HdsNavigation() { this.buildHomeContent() }
          .titleBar({
            style: {
              scrollEffectOpts: { enableScrollEffect: false },
              originalStyle: { backgroundStyle: { backgroundColor: $r('sys.color.ohos_id_color_background_transparent') } }
            },
            content: {
              title: { mainTitle: 'MyBrowser', subTitle: '智能浏览器' },
              divider: { showType: DividerShowType.OFF }
            }
          })
          .titleMode(HdsNavigationTitleMode.MINI)
          .mode(NavigationMode.Stack).navBarWidth('100%')
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
        }
        .tabBar(this.makeTabStyle($r('sys.symbol.house'), '主页'))
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

        TabContent() {
          this.buildSettingsContent()
        }
        .tabBar(this.makeTabStyle($r('sys.symbol.gearshape'), '设置'))
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      }
      .barOverlap(true)
      .barPosition(BarPosition.End)
      .vertical(false)
      .barFloatingStyle({
        barBottomMargin: 20,
        gradientMask: { maskColor: '#66F1F3F5', maskHeight: 80 },
        systemMaterialEffect: {
          materialType: hdsMaterial.MaterialType.IMMERSIVE,
          materialLevel: hdsMaterial.MaterialLevel.EXQUISITE
        }
      })
      .animationDuration(250)
      .scrollable(false)
      .width('100%').height('100%')
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      .onChange((index: number) => { this.currentIndex = index; })
      .visualEffect(new hdsEffect.HdsEffectBuilder()
        .pointLight({ illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER })
        .buildEffect())
    }
    .navDestination(this.pageMap)
    .hideTitleBar(true).hideToolBar(true)
    .mode(NavigationMode.Stack)
    .width('100%').height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
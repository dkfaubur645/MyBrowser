import { ComponentContent, window } from '@kit.ArkUI';

@Entry
@Component
struct BrowserHome {
  @State darkMode: boolean = false;
  @State searchText: string = '';
  @State logoText: string = 'MyBrowser';
  @State tabCount: number = 1; // 标签页计数器
  @State canGoBack: boolean = false; // 是否可以返回
  @State canGoForward: boolean = false; // 是否可以前进

  // 颜色系统
  get cBg(): string { return this.darkMode ? '#0D1117' : '#F5F7FF'; }
  get cSurface(): string { return this.darkMode ? '#161B22' : '#FFFFFF'; }
  get cTextPri(): string { return this.darkMode ? '#E6EDF3' : '#182431'; }
  get cTextHint(): string { return this.darkMode ? '#484F58' : '#AAB4C8'; }
  get cAccent(): string { return '#2B5CE6'; }
  get cTabBg(): string { return this.darkMode ? '#161B22' : '#FFFFFF'; }
  get cTabBorder(): string { return this.darkMode ? '#21262D' : '#EDEEF2'; }
  get cTabIcon(): string { return this.darkMode ? '#8B949E' : '#6B7A8D'; }
  get cTabIconActive(): string { return this.darkMode ? '#E6EDF3' : '#182431'; }

  aboutToAppear() {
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

  build() {
    Column() {
      // 顶部留白区域
      Blank().layoutWeight(1)
      
      // 主要内容区域 - 垂直居中
      Column() {
        // Logo区域
        this.buildLogoSection()
        
        // 搜索框区域
        this.buildSearchBox()
        
        // 快捷方式区域
        this.buildQuickLinks()
      }
      .layoutWeight(2)
      .alignItems(HorizontalAlign.Center)
      .width('100%')
      
      // 底部Tab栏
      this.buildBottomTabBar()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.cBg)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildBottomTabBar() {
    Column() {
      // 分隔线
      Divider()
        .strokeWidth(1)
        .color(this.cTabBorder)
        .width('100%')
      
      // Tab栏内容
      Row() {
        // 1. 返回箭头
        this.buildTabButton('↩️', this.canGoBack, '返回', () => {
          this.goBack();
        })
        
        // 2. 前进箭头
        this.buildTabButton('↪️', this.canGoForward, '前进', () => {
          this.goForward();
        })
        
        // 3. 主页图标
        this.buildTabButton('🏠', true, '主页', () => {
          this.goHome();
        })
        
        // 4. 标签页计数器
        this.buildTabCounter()
        
        // 5. 菜单按钮
        this.buildTabButton('⚙️', true, '菜单', () => {
          this.openMenu();
        })
      }
      .width('100%')
      .height(60)
      .backgroundColor(this.cTabBg)
      .justifyContent(FlexAlign.SpaceAround)
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16 })
    }
  }

  @Builder
  buildTabButton(icon: string, enabled: boolean, label: string, onClick: () => void) {
    Column({ space: 4 }) {
      // 使用emoji图标，更美观
      Text(icon)
        .fontSize(22)
        .fontColor(enabled ? this.cTabIconActive : this.cTabIcon)
        .opacity(enabled ? 1 : 0.4)
      
      Text(label)
        .fontSize(10)
        .fontColor(enabled ? this.cTabIconActive : this.cTabIcon)
        .opacity(enabled ? 0.8 : 0.4)
    }
    .width(56)
    .height(48)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      if (enabled) {
        onClick();
      }
    })
  }

  @Builder
  buildTabCounter() {
    Column({ space: 4 }) {
      // 标签页计数器 - 使用文件夹图标 + 数字
      Stack({ alignContent: Alignment.Center }) {
        // 文件夹图标
        Text('📁')
          .fontSize(22)
          .fontColor(this.cTabIconActive)
        
        // 数字徽章
        Text(this.tabCount.toString())
          .fontSize(10)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Bold)
          .backgroundColor('#FF3B30')
          .borderRadius(8)
          .padding({ left: 4, right: 4, top: 1, bottom: 1 })
          .position({ x: '70%', y: '-10%' })
      }
      .width(32)
      .height(32)
      
      Text('标签页')
        .fontSize(10)
        .fontColor(this.cTabIcon)
        .opacity(0.8)
    }
    .width(56)
    .height(48)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      this.openTabsManager();
    })
  }

  // Tab栏功能方法
  goBack() {
    console.log('返回操作');
    // 实现返回逻辑
  }

  goForward() {
    console.log('前进操作');
    // 实现前进逻辑
  }

  goHome() {
    console.log('返回主页');
    this.searchText = '';
    // 重置到主页状态
  }

  openTabsManager() {
    console.log('打开标签页管理器');
    // 打开标签页管理界面
  }

  openMenu() {
    console.log('打开菜单');
    // 打开功能菜单
  }

  @Builder
  buildLogoSection() {
    Column({ space: 8 }) {
      Text(this.logoText)
        .fontSize(36)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.cTextPri)
        .letterSpacing(1)
      
      Text('智能浏览器')
        .fontSize(14)
        .fontColor(this.cTextHint)
        .opacity(0.7)
    }
    .margin({ bottom: 40 })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildSearchBox() {
    Column({ space: 16 }) {
      // 主要搜索框
      Row() {
        // 搜索图标
        Text('🔍')
          .fontSize(18)
          .margin({ left: 20, right: 12 })
          .opacity(0.6)
        
        // 搜索输入框
        TextInput({ text: this.searchText, placeholder: '搜索或输入网址' })
          .layoutWeight(1)
          .height(56)
          .fontSize(16)
          .fontColor(this.cTextPri)
          .placeholderColor(this.cTextHint)
          .backgroundColor(Color.Transparent)
          .caretColor(this.cAccent)
          .onChange((value: string) => {
            this.searchText = value;
          })
          .onSubmit(() => {
            if (this.searchText.trim()) {
              this.performSearch(this.searchText);
            }
          })
        
        // 清除按钮
        if (this.searchText.length > 0) {
          Text('✕')
            .fontSize(14)
            .fontColor(this.cTextHint)
            .width(32)
            .height(32)
            .textAlign(TextAlign.Center)
            .backgroundColor(this.darkMode ? '#252B33' : '#F4F6FB')
            .borderRadius(16)
            .margin({ right: 8 })
            .onClick(() => {
              this.searchText = '';
            })
        }
        
        // 搜索按钮
        Text('搜索')
          .fontSize(15)
          .fontColor(this.cAccent)
          .fontWeight(FontWeight.Medium)
          .padding({ left: 16, right: 20 })
          .onClick(() => {
            if (this.searchText.trim()) {
              this.performSearch(this.searchText);
            }
          })
      }
      .width('85%')
      .height(60)
      .backgroundColor(this.cSurface)
      .borderRadius(30)
      .shadow({
        radius: 32,
        color: this.darkMode ? '#28000000' : '#142B5CE6',
        offsetX: 0,
        offsetY: 12
      })
      
      // 搜索建议（可选）
      if (this.searchText.length > 0) {
        this.buildSearchSuggestions()
      }
    }
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildSearchSuggestions() {
    Column() {
      // 搜索建议项
      Row() {
        Text('🔍')
          .fontSize(14)
          .margin({ right: 12 })
          .opacity(0.6)
        Text(`搜索 "${this.searchText}"`)
          .fontSize(14)
          .fontColor(this.cTextPri)
          .layoutWeight(1)
      }
      .width('85%')
      .height(44)
      .padding({ left: 20, right: 20 })
      .backgroundColor(this.cSurface)
      .borderRadius(22)
      .margin({ bottom: 8 })
      .onClick(() => {
        this.performSearch(this.searchText);
      })
      
      // 网址建议
      Row() {
        Text('🌐')
          .fontSize(14)
          .margin({ right: 12 })
          .opacity(0.6)
        Text(`访问 ${this.searchText}.com`)
          .fontSize(14)
          .fontColor(this.cTextPri)
          .layoutWeight(1)
      }
      .width('85%')
      .height(44)
      .padding({ left: 20, right: 20 })
      .backgroundColor(this.cSurface)
      .borderRadius(22)
      .onClick(() => {
        this.navigateTo(`https://${this.searchText}.com`);
      })
    }
  }

  @Builder
  buildQuickLinks() {
    Column({ space: 20 }) {
      Text('快捷访问')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.cTextPri)
        .opacity(0.8)
      
      Grid() {
        GridItem() { this.buildQuickLink('百度', '🔵', 'https://www.baidu.com') }
        GridItem() { this.buildQuickLink('B站', '🩷', 'https://www.bilibili.com') }
        GridItem() { this.buildQuickLink('知乎', '🔷', 'https://www.zhihu.com') }
        GridItem() { this.buildQuickLink('微博', '🟠', 'https://www.weibo.com') }
        GridItem() { this.buildQuickLink('淘宝', '🛍️', 'https://www.taobao.com') }
        GridItem() { this.buildQuickLink('GitHub', '🐙', 'https://github.com') }
        GridItem() { this.buildQuickLink('设置', '⚙️', 'settings://') }
        GridItem() { this.buildQuickLink('书签', '⭐', 'bookmarks://') }
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .rowsGap(16)
      .columnsGap(12)
      .width('85%')
    }
    .margin({ top: 40 })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildQuickLink(name: string, icon: string, url: string) {
    Column({ space: 8 }) {
      Text(icon)
        .fontSize(24)
        .width(56)
        .height(56)
        .textAlign(TextAlign.Center)
        .backgroundColor(this.darkMode ? '#252B33' : '#FFFFFF')
        .borderRadius(16)
        .shadow({
          radius: 8,
          color: this.darkMode ? '#20000000' : '#08000000',
          offsetX: 0,
          offsetY: 4
        })
      
      Text(name)
        .fontSize(12)
        .fontColor(this.cTextPri)
        .opacity(0.8)
    }
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      if (url.startsWith('http')) {
        this.navigateTo(url);
      } else if (url === 'settings://') {
        // 打开设置
        this.openSettings();
      } else if (url === 'bookmarks://') {
        // 打开书签
        this.openBookmarks();
      }
    })
  }

  performSearch(query: string) {
    // 执行搜索逻辑
    console.log(`搜索: ${query}`);
    // 这里可以添加实际的搜索导航逻辑
  }

  navigateTo(url: string) {
    // 导航到指定网址
    console.log(`导航到: ${url}`);
    // 这里可以添加实际的页面导航逻辑
  }

  openSettings() {
    // 打开设置页面
    console.log('打开设置');
  }

  openBookmarks() {
    // 打开书签页面
    console.log('打开书签');
  }
}
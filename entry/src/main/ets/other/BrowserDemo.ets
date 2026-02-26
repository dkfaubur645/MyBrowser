import router from '@ohos.router';

@Entry
@Component
struct BrowserDemo {
  @State currentPage: string = 'home';
  @State url: string = 'about:blank';
  @State searchText: string = '';

  build() {
    Column() {
      if (this.currentPage === 'home') {
        this.buildHomePage()
      } else {
        this.buildBrowserPage()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FF')
  }

  @Builder
  buildHomePage() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('浏览器演示')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#182431')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height(60)
      .backgroundColor('#FFFFFF')
      .padding({ left: 20, right: 20 })

      // 主要内容区域
      Column() {
        Blank().layoutWeight(1)
        
        Column() {
          Text('MyBrowser')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor('#182431')
            .margin({ bottom: 8 })
          
          Text('您的专属浏览器')
            .fontSize(14)
            .fontColor('#6B7A8D')
            .margin({ bottom: 40 })

          // 搜索框
          Row() {
            Text('🔍')
              .fontSize(16)
              .margin({ left: 20, right: 12 })
              .opacity(0.6)
            
            TextInput({ text: this.searchText, placeholder: '搜索或输入网址' })
              .layoutWeight(1)
              .height(50)
              .fontSize(15)
              .fontColor('#182431')
              .placeholderColor('#AAB4C8')
              .backgroundColor(Color.Transparent)
              .onChange((value: string) => {
                this.searchText = value;
              })
              .onSubmit(() => {
                if (this.searchText.trim()) {
                  this.navigateToPage(this.searchText);
                }
              })
            
            Text('搜索')
              .fontSize(14)
              .fontColor('#2B5CE6')
              .fontWeight(FontWeight.Medium)
              .padding({ left: 10, right: 20 })
              .onClick(() => {
                if (this.searchText.trim()) {
                  this.navigateToPage(this.searchText);
                }
              })
          }
          .width('90%')
          .height(54)
          .backgroundColor('#FFFFFF')
          .borderRadius(27)
          .shadow({ radius: 24, color: '#142B5CE6', offsetX: 0, offsetY: 8 })
          .margin({ bottom: 40 })

          // 演示按钮
          Button('体验完整浏览器')
            .width('60%')
            .height(44)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .backgroundColor('#2B5CE6')
            .borderRadius(22)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/BrowserHome'
              });
            })
        }
        .alignItems(HorizontalAlign.Center)
        .layoutWeight(2)
        
        Blank().layoutWeight(1)
      }
      .width('100%')
      .layoutWeight(1)
    }
  }

  @Builder
  buildBrowserPage() {
    Column() {
      // 浏览器导航栏
      Row() {
        Button('←')
          .width(40)
          .height(40)
          .fontSize(18)
          .fontColor('#2B5CE6')
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            this.currentPage = 'home';
          })
        
        Text(this.url === 'about:blank' ? '新标签页' : this.url)
          .fontSize(14)
          .fontColor('#182431')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ left: 10, right: 10 })
        
        Button('⋮')
          .width(40)
          .height(40)
          .fontSize(18)
          .fontColor('#2B5CE6')
          .backgroundColor(Color.Transparent)
      }
      .width('100%')
      .height(60)
      .backgroundColor('#FFFFFF')
      .padding({ left: 10, right: 10 })

      // 浏览器内容区域
      Column() {
        Text('浏览器功能演示')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#182431')
          .margin({ top: 100, bottom: 20 })
        
        Text('这是一个完整的浏览器界面演示')
          .fontSize(16)
          .fontColor('#6B7A8D')
          .textAlign(TextAlign.Center)
          .margin({ bottom: 40 })
        
        Button('返回主页')
          .width('50%')
          .height(44)
          .fontSize(16)
          .fontColor('#FFFFFF')
          .backgroundColor('#2B5CE6')
          .borderRadius(22)
          .onClick(() => {
            this.currentPage = 'home';
          })
      }
      .width('100%')
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
    }
  }

  navigateToPage(input: string) {
    this.url = this.formatUrl(input);
    this.currentPage = 'browser';
  }

  formatUrl(input: string): string {
    const t = input.trim();
    if (!t) return 'https://www.baidu.com';
    if (t.startsWith('http://') || t.startsWith('https://')) return t;
    if (t.includes('.') && !t.includes(' ') && t.length > 3) return 'https://' + t;
    return 'https://www.baidu.com/s?wd=' + encodeURIComponent(t);
  }
}
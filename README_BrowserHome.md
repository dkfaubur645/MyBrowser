# 居中搜索框浏览器界面

## 项目概述

这是一个基于HarmonyOS的浏览器应用，具有美观的居中搜索框界面设计。项目包含两个主要页面：

1. **BrowserHome.ets** - 完整的浏览器主页，包含居中搜索框和快捷方式
2. **BrowserDemo.ets** - 演示页面，展示如何从简单界面导航到完整浏览器

## 功能特性

### 居中搜索框设计
- **视觉居中**: 搜索框位于屏幕垂直和水平居中位置
- **现代化UI**: 采用圆角设计、阴影效果和渐变色彩
- **响应式布局**: 适配不同屏幕尺寸
- **主题支持**: 支持亮色/暗色主题切换

### 搜索功能
- **智能搜索**: 支持网址自动补全和搜索建议
- **实时搜索**: 输入时显示搜索建议
- **多种输入方式**: 支持直接输入网址或搜索关键词
- **清除功能**: 一键清除搜索内容

### 快捷方式
- **常用网站**: 预置百度、B站、知乎等常用网站
- **功能入口**: 设置、书签等功能快捷入口
- **图标设计**: 精美的图标和背景色彩搭配

## 页面说明

### BrowserHome.ets (主要浏览器主页)
- **布局结构**: 采用Column + Blank实现垂直居中
- **搜索框**: 宽度85%，圆角30px，阴影效果
- **快捷方式**: 4列网格布局，支持点击导航
- **主题系统**: 完整的亮色/暗色主题支持

### BrowserDemo.ets (演示页面)
- **简单演示**: 展示基本搜索功能
- **页面切换**: 主页与浏览器页面切换演示
- **路由导航**: 使用router.pushUrl进行页面跳转

## 技术实现

### 布局技术
```typescript
// 垂直居中实现
Column() {
  Blank().layoutWeight(1)  // 顶部留白
  
  Column() {
    // 主要内容区域
  }
  .layoutWeight(2)  // 主要内容
  
  Blank().layoutWeight(1)  // 底部留白
}
```

### 搜索框组件
```typescript
Row() {
  Text('🔍')  // 搜索图标
  TextInput()  // 输入框
  Text('✕')   // 清除按钮
  Text('搜索') // 搜索按钮
}
.width('85%')
.borderRadius(30)
.shadow({ radius: 32 })
```

### 主题系统
```typescript
get cBg(): string { return this.darkMode ? '#0D1117' : '#F5F7FF'; }
get cSurface(): string { return this.darkMode ? '#161B22' : '#FFFFFF'; }
get cTextPri(): string { return this.darkMode ? '#E6EDF3' : '#182431'; }
```

## 使用说明

### 运行应用
1. 在DevEco Studio中打开项目
2. 选择目标设备或模拟器
3. 点击运行按钮

### 页面访问
- **主页**: `pages/BrowserHome`
- **演示页**: `pages/BrowserDemo`
- **原浏览器**: `pages/Index`

### 功能测试
1. 在搜索框中输入文字
2. 观察搜索建议的显示
3. 点击快捷方式测试导航
4. 切换亮色/暗色主题

## 自定义配置

### 修改搜索框样式
在`buildSearchBox()`方法中修改以下属性：
- `width`: 搜索框宽度百分比
- `borderRadius`: 圆角大小
- `shadow`: 阴影效果

### 添加快捷方式
在`buildQuickLinks()`方法中添加新的GridItem：
```typescript
GridItem() { 
  this.buildQuickLink('网站名', '图标', '网址') 
}
```

### 修改主题颜色
在颜色getter方法中修改色值：
```typescript
get cAccent(): string { return '#您的主题色'; }
```

## 兼容性说明

- **HarmonyOS版本**: API 9+
- **设备类型**: 手机、平板
- **屏幕适配**: 支持不同分辨率

## 性能优化

- 使用@State进行状态管理
- 采用懒加载和条件渲染
- 优化阴影和动画效果
- 减少不必要的重绘

这个浏览器界面设计遵循HarmonyOS设计规范，提供了优秀的用户体验和视觉效果。
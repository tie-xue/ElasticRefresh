# ElasticRefresh

[English](README.md) | [中文](README_CN.md)

纯 Swift 实现的下拉刷新和加载更多组件，带弹性动画效果。

## 功能特性

- **纯 Swift**：无 Objective-C 依赖
- **下拉刷新**：带振动反馈的弹性下拉刷新
- **加载更多**：上拉加载更多，支持自动触发
- **5 种加载样式**：圆圈、转轮、箭头、圆点、旋转圆圈
- **4 种预设配置**：discoverTab、generalList、compact、spacious
- **自定义加载视图**：基于协议的自定义
- **自动加载更多**：近底部触发协调器
- **滚动位置恢复**：刷新后可选恢复位置
- **振动反馈**：内置触觉反馈
- **零依赖**：仅使用 UIKit

## 系统要求

- iOS 13.0+
- Swift 5.0+

## 安装

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/tie-xue/ElasticRefresh.git", from: "1.0.0")
]
```

### CocoaPods

```ruby
pod 'ElasticRefresh', '~> 1.0'
```

## 使用方法

### 基本下拉刷新

```swift
import ElasticRefresh

// 使用默认加载视图添加下拉刷新
tableView.elastic_addPullToRefresh {
    // 获取数据...
    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
        self.tableView.elastic_stopPullToRefresh()
    }
}
```

### 自定义加载视图

```swift
let circleLoader = ElasticRefreshCircleLoadingView()
circleLoader.tintColor = .systemBlue

tableView.elastic_addPullToRefresh(actionHandler: {
    self.refreshData()
}, loadingView: circleLoader)
```

### 加载更多

```swift
// 添加加载更多
tableView.elastic_addLoadMore {
    self.loadMoreData()
}

// 完成时停止加载更多
tableView.elastic_stopLoadMore()
```

### 内置加载视图

```swift
// 圆圈样式（下拉刷新默认）
let circle = ElasticRefreshCircleLoadingView()

// 转轮样式（加载更多默认）
let spinner = ElasticRefreshSpinnerLoadingView()

// 带状态文字的箭头
let arrow = ElasticRefreshArrowLoadingView()
arrow.pullText = "下拉刷新"
arrow.releaseText = "释放刷新"
arrow.refreshingText = "刷新中..."

// 三点弹跳动画
let dots = ElasticRefreshDotsLoadingView()

// 旋转圆圈
let rotating = ElasticRefreshRotatingCircleLoadingView()
rotating.configureCircle(radius: 15, lineWidth: 2, color: .white)
```

### 配置预设

```swift
// 通用列表（大多数情况推荐）
tableView.elastic_addPullToRefresh(
    actionHandler: { self.refresh() },
    loadingView: circleLoader,
    configuration: .generalList
)

// 发现页风格（更大偏移）
tableView.elastic_addPullToRefreshForDiscoverTab(
    actionHandler: { self.refresh() },
    loadingView: circleLoader
)

// 紧凑型（更小偏移）
tableView.elastic_addPullToRefresh(
    actionHandler: { self.refresh() },
    loadingView: circleLoader,
    configuration: .compact
)

// 自定义配置
let customConfig = ElasticRefreshConfiguration.custom(
    top: 60,
    bottom: -80,
    shouldRestorePosition: true,
    restoreAnimationDelay: 0.5
)
```

### 自动加载更多协调器

滚动到底部附近时自动触发加载更多：

```swift
let autoLoader = AutoLoadMoreCoordinator(
    scrollView: tableView,
    config: .init(triggerDistance: 600, startElasticSpinner: true),
    shouldTrigger: { [weak self] in
        return self?.hasMoreData == true && self?.isLoading == false
    },
    onTrigger: { [weak self] in
        self?.loadMoreData()
    }
)

// 数据变化后重置
autoLoader.reset()
```

### 自定义加载视图

实现 `ElasticRefreshLoadingView` 协议：

```swift
class MyCustomLoadingView: UIView, ElasticRefreshLoadingView {
    func setPullProgress(_ progress: CGFloat) {
        // 根据拉动进度更新外观（0.0 到 1.0+）
    }

    func startAnimating() {
        // 开始加载动画
    }

    func stopAnimating() {
        // 停止加载动画
    }
}
```

### 调试日志

```swift
tableView.elastic_debugLogHandler = { message in
    print("[ElasticRefresh] \(message)")
}
```

### DGElasticPullToRefresh 兼容性

对于从 DGElasticPullToRefresh 迁移的项目：

```swift
// 这些方法可用于兼容
tableView.dg_addPullToRefreshWithActionHandler { ... }
tableView.dg_setPullToRefreshFillColor(.blue)
tableView.dg_stopLoading()
tableView.dg_removePullToRefresh()
```

## 配置选项

### ElasticRefreshConfiguration

| 属性 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `pullToRefreshOffset` | `CGFloat` | 20 | 下拉刷新顶部偏移 |
| `loadMoreOffset` | `CGFloat` | -50 | 加载更多底部偏移 |
| `loadingViewSize` | `CGFloat` | 50 | 加载视图尺寸 |
| `triggerDistance` | `CGFloat` | 80 | 触发刷新距离 |
| `maxPullDistance` | `CGFloat` | 150 | 最大拉动距离 |
| `shouldRestoreScrollPositionAfterRefresh` | `Bool` | true | 刷新后恢复滚动位置 |
| `scrollRestoreAnimationDuration` | `TimeInterval` | 0.5 | 恢复动画时长 |
| `scrollRestoreAnimationDelay` | `TimeInterval` | 1.0 | 恢复动画延迟 |

### 预设配置

| 预设 | 下拉偏移 | 加载偏移 | 恢复位置 |
|------|----------|----------|----------|
| `.generalList` | 20 | -50 | ✅ |
| `.discoverTab` | 80 | -100 | ❌ |
| `.compact` | 40 | -60 | ✅ |
| `.spacious` | 100 | -120 | ✅ |

## 线程安全

所有 ElasticRefresh 操作使用 UIKit，应从主线程调用。

## 许可证

MIT License - 详见 [LICENSE](LICENSE)

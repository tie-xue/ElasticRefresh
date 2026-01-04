# ElasticRefresh

[English](README.md) | [中文](README_CN.md)

A pure Swift pull-to-refresh and load-more component with elastic animations for iOS.

## Features

- **Pure Swift**: No Objective-C dependencies
- **Pull-to-Refresh**: Elastic pull-down refresh with haptic feedback
- **Load-More**: Pull-up load more with auto-trigger support
- **5 Loading Styles**: Circle, spinner, arrow, dots, rotating circle
- **4 Preset Configurations**: discoverTab, generalList, compact, spacious
- **Custom Loading Views**: Protocol-based customization
- **Auto Load-More**: Near-end trigger coordinator
- **Scroll Position Restore**: Optional position restore after refresh
- **Haptic Feedback**: Built-in tactile feedback
- **Zero Dependencies**: Uses only UIKit

## Requirements

- iOS 13.0+
- Swift 5.0+

## Installation

### Swift Package Manager

Add the following to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/tie-xue/ElasticRefresh.git", from: "1.0.0")
]
```

### CocoaPods

Add the following to your `Podfile`:

```ruby
pod 'ElasticRefresh', '~> 1.0'
```

## Usage

### Basic Pull-to-Refresh

```swift
import ElasticRefresh

// Add pull-to-refresh with default loading view
tableView.elastic_addPullToRefresh {
    // Fetch data...
    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
        self.tableView.elastic_stopPullToRefresh()
    }
}
```

### Custom Loading View

```swift
let circleLoader = ElasticRefreshCircleLoadingView()
circleLoader.tintColor = .systemBlue

tableView.elastic_addPullToRefresh(actionHandler: {
    self.refreshData()
}, loadingView: circleLoader)
```

### Load-More

```swift
// Add load-more
tableView.elastic_addLoadMore {
    self.loadMoreData()
}

// Stop load-more when done
tableView.elastic_stopLoadMore()
```

### Built-in Loading Views

```swift
// Circle style (default for pull-to-refresh)
let circle = ElasticRefreshCircleLoadingView()

// Spinner style (default for load-more)
let spinner = ElasticRefreshSpinnerLoadingView()

// Arrow with status text
let arrow = ElasticRefreshArrowLoadingView()
arrow.pullText = "Pull to refresh"
arrow.releaseText = "Release to refresh"
arrow.refreshingText = "Refreshing..."

// Three-dot bounce animation
let dots = ElasticRefreshDotsLoadingView()

// Rotating circle
let rotating = ElasticRefreshRotatingCircleLoadingView()
rotating.configureCircle(radius: 15, lineWidth: 2, color: .white)
```

### Configuration Presets

```swift
// General list (recommended for most cases)
tableView.elastic_addPullToRefresh(
    actionHandler: { self.refresh() },
    loadingView: circleLoader,
    configuration: .generalList
)

// Discover tab style (larger offsets)
tableView.elastic_addPullToRefreshForDiscoverTab(
    actionHandler: { self.refresh() },
    loadingView: circleLoader
)

// Compact (smaller offsets)
tableView.elastic_addPullToRefresh(
    actionHandler: { self.refresh() },
    loadingView: circleLoader,
    configuration: .compact
)

// Custom configuration
let customConfig = ElasticRefreshConfiguration.custom(
    top: 60,
    bottom: -80,
    shouldRestorePosition: true,
    restoreAnimationDelay: 0.5
)
```

### Auto Load-More Coordinator

Automatically trigger load-more when user scrolls near the bottom:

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

// Reset after data changes
autoLoader.reset()
```

### Custom Loading View

Implement `ElasticRefreshLoadingView` protocol:

```swift
class MyCustomLoadingView: UIView, ElasticRefreshLoadingView {
    func setPullProgress(_ progress: CGFloat) {
        // Update appearance based on pull progress (0.0 to 1.0+)
    }

    func startAnimating() {
        // Start loading animation
    }

    func stopAnimating() {
        // Stop loading animation
    }
}
```

### Debug Logging

```swift
tableView.elastic_debugLogHandler = { message in
    print("[ElasticRefresh] \(message)")
}
```

### DGElasticPullToRefresh Compatibility

For projects migrating from DGElasticPullToRefresh:

```swift
// These methods are available for compatibility
tableView.dg_addPullToRefreshWithActionHandler { ... }
tableView.dg_setPullToRefreshFillColor(.blue)
tableView.dg_stopLoading()
tableView.dg_removePullToRefresh()
```

## Configuration Options

### ElasticRefreshConfiguration

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `pullToRefreshOffset` | `CGFloat` | 20 | Top offset for pull-to-refresh |
| `loadMoreOffset` | `CGFloat` | -50 | Bottom offset for load-more |
| `loadingViewSize` | `CGFloat` | 50 | Size of loading view |
| `triggerDistance` | `CGFloat` | 80 | Distance to trigger refresh |
| `maxPullDistance` | `CGFloat` | 150 | Maximum pull distance |
| `shouldRestoreScrollPositionAfterRefresh` | `Bool` | true | Restore scroll position after refresh |
| `scrollRestoreAnimationDuration` | `TimeInterval` | 0.5 | Restore animation duration |
| `scrollRestoreAnimationDelay` | `TimeInterval` | 1.0 | Delay before restore animation |

### Preset Configurations

| Preset | Pull Offset | Load Offset | Restore Position |
|--------|-------------|-------------|------------------|
| `.generalList` | 20 | -50 | ✅ |
| `.discoverTab` | 80 | -100 | ❌ |
| `.compact` | 40 | -60 | ✅ |
| `.spacious` | 100 | -120 | ✅ |

## Thread Safety

All ElasticRefresh operations use UIKit and should be called from the main thread.

## License

ElasticRefresh is available under the MIT license. See the LICENSE file for more info.

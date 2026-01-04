//
//  ElasticRefreshConfiguration.swift
//  ElasticRefresh
//
//  MIT License - Copyright (c) 2025 tie-xue
//

import UIKit

// MARK: - ElasticRefreshPositionType

/// Position type for elastic refresh
public enum ElasticRefreshPositionType {
    /// Discover tab configuration: top 80px, bottom -100px
    case discoverTab

    /// General list configuration: top 60px, bottom -80px
    case generalList

    /// Custom configuration with specified offsets
    /// - Parameters:
    ///   - top: Top offset for pull-to-refresh
    ///   - bottom: Bottom offset for load-more (usually negative)
    case custom(top: CGFloat, bottom: CGFloat)
}

// MARK: - ElasticRefreshConfiguration

/// Configuration for elastic refresh behavior and appearance
public struct ElasticRefreshConfiguration {

    // MARK: - Properties

    /// Top offset for pull-to-refresh
    public let pullToRefreshOffset: CGFloat

    /// Bottom offset for load-more
    public let loadMoreOffset: CGFloat

    /// Size of loading view
    public let loadingViewSize: CGFloat

    /// Distance required to trigger refresh
    public let triggerDistance: CGFloat

    /// Maximum pull distance
    public let maxPullDistance: CGFloat

    // MARK: - ScrollView Position Restore Configuration

    /// Whether to restore scroll position after refresh completes
    public let shouldRestoreScrollPositionAfterRefresh: Bool

    /// Animation duration for scroll position restore
    public let scrollRestoreAnimationDuration: TimeInterval

    /// Delay before starting scroll position restore
    public let scrollRestoreAnimationDelay: TimeInterval

    // MARK: - Initialization

    /// Initialize configuration
    /// - Parameters:
    ///   - pullToRefreshOffset: Top offset for pull-to-refresh
    ///   - loadMoreOffset: Bottom offset for load-more
    ///   - loadingViewSize: Size of loading view
    ///   - triggerDistance: Distance to trigger refresh
    ///   - maxPullDistance: Maximum pull distance
    ///   - shouldRestoreScrollPositionAfterRefresh: Whether to restore scroll position
    ///   - scrollRestoreAnimationDuration: Duration for restore animation
    ///   - scrollRestoreAnimationDelay: Delay before restore animation
    public init(
        pullToRefreshOffset: CGFloat,
        loadMoreOffset: CGFloat,
        loadingViewSize: CGFloat = 50.0,
        triggerDistance: CGFloat = 80.0,
        maxPullDistance: CGFloat = 150.0,
        shouldRestoreScrollPositionAfterRefresh: Bool = false,
        scrollRestoreAnimationDuration: TimeInterval = 0.5,
        scrollRestoreAnimationDelay: TimeInterval = 1.0
    ) {
        self.pullToRefreshOffset = pullToRefreshOffset
        self.loadMoreOffset = loadMoreOffset
        self.loadingViewSize = loadingViewSize
        self.triggerDistance = triggerDistance
        self.maxPullDistance = maxPullDistance
        self.shouldRestoreScrollPositionAfterRefresh = shouldRestoreScrollPositionAfterRefresh
        self.scrollRestoreAnimationDuration = scrollRestoreAnimationDuration
        self.scrollRestoreAnimationDelay = scrollRestoreAnimationDelay
    }

    /// Create configuration from position type
    /// - Parameter positionType: Position type preset
    public init(from positionType: ElasticRefreshPositionType) {
        switch positionType {
        case .discoverTab:
            self = .discoverTab
        case .generalList:
            self = .generalList
        case .custom(let top, let bottom):
            self = .custom(top: top, bottom: bottom)
        }
    }

    // MARK: - Predefined Configurations

    /// Discover tab configuration (preserves original hardcoded values)
    public static let discoverTab = ElasticRefreshConfiguration(
        pullToRefreshOffset: 80.0,
        loadMoreOffset: -100.0,
        loadingViewSize: 50.0,
        triggerDistance: 80.0,
        maxPullDistance: 150.0,
        shouldRestoreScrollPositionAfterRefresh: false,
        scrollRestoreAnimationDuration: 0.0,
        scrollRestoreAnimationDelay: 0.0
    )

    /// General list configuration (optimized for common use cases)
    public static let generalList = ElasticRefreshConfiguration(
        pullToRefreshOffset: 20.0,
        loadMoreOffset: -50.0,
        loadingViewSize: 50.0,
        triggerDistance: 80.0,
        maxPullDistance: 150.0,
        shouldRestoreScrollPositionAfterRefresh: true,
        scrollRestoreAnimationDuration: 0.5,
        scrollRestoreAnimationDelay: 1.0
    )

    /// Compact list configuration (smaller offsets for tight layouts)
    public static let compact = ElasticRefreshConfiguration(
        pullToRefreshOffset: 40.0,
        loadMoreOffset: -60.0,
        loadingViewSize: 40.0,
        triggerDistance: 60.0,
        maxPullDistance: 120.0,
        shouldRestoreScrollPositionAfterRefresh: true,
        scrollRestoreAnimationDuration: 0.4,
        scrollRestoreAnimationDelay: 0.8
    )

    /// Spacious list configuration (larger offsets for generous layouts)
    public static let spacious = ElasticRefreshConfiguration(
        pullToRefreshOffset: 100.0,
        loadMoreOffset: -120.0,
        loadingViewSize: 60.0,
        triggerDistance: 100.0,
        maxPullDistance: 180.0,
        shouldRestoreScrollPositionAfterRefresh: true,
        scrollRestoreAnimationDuration: 0.6,
        scrollRestoreAnimationDelay: 1.2
    )

    // MARK: - Custom Configuration Factory

    /// Create custom configuration
    /// - Parameters:
    ///   - top: Top offset for pull-to-refresh
    ///   - bottom: Bottom offset for load-more
    ///   - loadingSize: Size of loading view
    ///   - triggerDistance: Distance to trigger refresh
    ///   - maxPullDistance: Maximum pull distance
    ///   - shouldRestorePosition: Whether to restore scroll position
    ///   - restoreAnimationDuration: Duration for restore animation
    ///   - restoreAnimationDelay: Delay before restore animation
    /// - Returns: Custom configuration
    public static func custom(
        top: CGFloat,
        bottom: CGFloat,
        loadingSize: CGFloat = 50.0,
        triggerDistance: CGFloat = 80.0,
        maxPullDistance: CGFloat = 150.0,
        shouldRestorePosition: Bool = true,
        restoreAnimationDuration: TimeInterval = 0.5,
        restoreAnimationDelay: TimeInterval = 1.0
    ) -> ElasticRefreshConfiguration {
        return ElasticRefreshConfiguration(
            pullToRefreshOffset: top,
            loadMoreOffset: bottom,
            loadingViewSize: loadingSize,
            triggerDistance: triggerDistance,
            maxPullDistance: maxPullDistance,
            shouldRestoreScrollPositionAfterRefresh: shouldRestorePosition,
            scrollRestoreAnimationDuration: restoreAnimationDuration,
            scrollRestoreAnimationDelay: restoreAnimationDelay
        )
    }

    // MARK: - Debug Information

    /// Debug description
    public var debugDescription: String {
        return """
        ElasticRefreshConfiguration:
        - pullToRefreshOffset: \(pullToRefreshOffset)
        - loadMoreOffset: \(loadMoreOffset)
        - loadingViewSize: \(loadingViewSize)
        - triggerDistance: \(triggerDistance)
        - maxPullDistance: \(maxPullDistance)
        - shouldRestoreScrollPositionAfterRefresh: \(shouldRestoreScrollPositionAfterRefresh)
        - scrollRestoreAnimationDuration: \(scrollRestoreAnimationDuration)s
        - scrollRestoreAnimationDelay: \(scrollRestoreAnimationDelay)s
        """
    }
}

// MARK: - Equatable Conformance

extension ElasticRefreshConfiguration: Equatable {
    public static func == (lhs: ElasticRefreshConfiguration, rhs: ElasticRefreshConfiguration) -> Bool {
        return lhs.pullToRefreshOffset == rhs.pullToRefreshOffset &&
               lhs.loadMoreOffset == rhs.loadMoreOffset &&
               lhs.loadingViewSize == rhs.loadingViewSize &&
               lhs.triggerDistance == rhs.triggerDistance &&
               lhs.maxPullDistance == rhs.maxPullDistance &&
               lhs.shouldRestoreScrollPositionAfterRefresh == rhs.shouldRestoreScrollPositionAfterRefresh &&
               lhs.scrollRestoreAnimationDuration == rhs.scrollRestoreAnimationDuration &&
               lhs.scrollRestoreAnimationDelay == rhs.scrollRestoreAnimationDelay
    }
}

// MARK: - Extension for Convenience

extension ElasticRefreshPositionType {
    /// Get corresponding configuration
    public var configuration: ElasticRefreshConfiguration {
        return ElasticRefreshConfiguration(from: self)
    }
}

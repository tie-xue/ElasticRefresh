//
//  AutoLoadMoreCoordinator.swift
//  ElasticRefresh
//
//  MIT License - Copyright (c) 2025 tie-xue
//

import UIKit

/// A lightweight coordinator that observes a scroll view and triggers
/// load-more when the user scrolls near the bottom (industry-standard UX).
///
/// - Plug-and-play: keep existing ElasticRefresh load-more; this only
///   auto-starts it when approaching the end, so users don't need to pull again.
/// - Safe: respects `shouldTrigger` gate (e.g., hasMore && !isLoading).
/// - Debounced: will not fire repeatedly within a cool-down window or
///   for the same content height.
public final class AutoLoadMoreCoordinator: NSObject {

    // MARK: - Public Config

    public struct Config {
        /// How close (in points) to the bottom should we trigger.
        /// Example: 600 for table-like lists, 800–1200 for card grids.
        public var triggerDistance: CGFloat

        /// Minimal interval between triggers to avoid bursts.
        public var minTriggerInterval: TimeInterval

        /// Whether to also start the Elastic load-more visual spinner.
        public var startElasticSpinner: Bool

        /// Optional extra guard to require deceleration/dragging end
        /// before triggering (off by default for snappier UX).
        public var requireDecelerationEnd: Bool

        public init(
            triggerDistance: CGFloat = 800,
            minTriggerInterval: TimeInterval = 0.8,
            startElasticSpinner: Bool = true,
            requireDecelerationEnd: Bool = false
        ) {
            self.triggerDistance = triggerDistance
            self.minTriggerInterval = minTriggerInterval
            self.startElasticSpinner = startElasticSpinner
            self.requireDecelerationEnd = requireDecelerationEnd
        }
    }

    // MARK: - Private

    private weak var scrollView: UIScrollView?
    private var cfg: Config
    private let shouldTrigger: () -> Bool
    private let onTrigger: () -> Void

    private var isObserving = false
    private var lastTriggerTime: TimeInterval = 0
    private var lastTriggeredContentHeight: CGFloat = -1

    // MARK: - Init

    /// Initialize auto load-more coordinator
    /// - Parameters:
    ///   - scrollView: Scroll view to observe
    ///   - config: Configuration options
    ///   - shouldTrigger: Closure that returns whether load-more should trigger (e.g., hasMore && !isLoading)
    ///   - onTrigger: Closure called when load-more is triggered
    public init(
        scrollView: UIScrollView,
        config: Config = Config(),
        shouldTrigger: @escaping () -> Bool,
        onTrigger: @escaping () -> Void
    ) {
        self.scrollView = scrollView
        self.cfg = config
        self.shouldTrigger = shouldTrigger
        self.onTrigger = onTrigger
        super.init()
        startObserving()
    }

    deinit {
        stopObserving()
    }

    // MARK: - Observing

    private func startObserving() {
        guard let sv = scrollView, !isObserving else { return }
        sv.addObserver(self, forKeyPath: #keyPath(UIScrollView.contentOffset), options: [.new, .old], context: nil)
        isObserving = true
    }

    private func stopObserving() {
        guard let sv = scrollView, isObserving else { return }
        sv.removeObserver(self, forKeyPath: #keyPath(UIScrollView.contentOffset))
        isObserving = false
    }

    // MARK: - KVO

    public override func observeValue(
        forKeyPath keyPath: String?,
        of object: Any?,
        change: [NSKeyValueChangeKey : Any]?,
        context: UnsafeMutableRawPointer?
    ) {
        guard keyPath == #keyPath(UIScrollView.contentOffset),
              let sv = scrollView,
              let newOffset = change?[.newKey] as? CGPoint else { return }

        handleScroll(scrollView: sv, offset: newOffset)
    }

    // MARK: - Core Logic

    private func handleScroll(scrollView: UIScrollView, offset: CGPoint) {
        let contentHeight = scrollView.contentSize.height
        if contentHeight <= 0 { return }

        let visibleHeight = scrollView.bounds.height
        let insetTop = scrollView.contentInset.top
        let insetBottom = scrollView.contentInset.bottom

        // Bottom-most visible Y within content coordinates
        let bottomVisibleY = offset.y + visibleHeight - insetTop
        let remaining = (contentHeight + insetBottom) - bottomVisibleY

        // Defer until deceleration ends if required
        if cfg.requireDecelerationEnd {
            if scrollView.isDragging || scrollView.isDecelerating { return }
        }

        guard remaining <= cfg.triggerDistance else { return }

        // Debounce quick repeats
        let now = CACurrentMediaTime()
        if now - lastTriggerTime < cfg.minTriggerInterval { return }
        if abs(contentHeight - lastTriggeredContentHeight) < 1 { return }

        // External guards (hasMore && !isLoading etc.)
        guard shouldTrigger() else { return }

        // Mark
        lastTriggerTime = now
        lastTriggeredContentHeight = contentHeight

        // Start spinner if desired
        if cfg.startElasticSpinner {
            scrollView.elastic_startLoadMore()
        }

        // Fire
        onTrigger()
    }

    // MARK: - Public Methods

    /// Update configuration
    public func updateConfig(_ config: Config) {
        self.cfg = config
    }

    /// Reset trigger state (call after data changes)
    public func reset() {
        lastTriggerTime = 0
        lastTriggeredContentHeight = -1
    }
}

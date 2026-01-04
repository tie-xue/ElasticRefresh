//
//  ElasticRefreshView.swift
//  ElasticRefresh
//
//  MIT License - Copyright (c) 2025 tie-xue
//

import UIKit

// MARK: - ElasticRefreshLoadingView Protocol

/// Protocol for custom loading views used with ElasticRefresh
public protocol ElasticRefreshLoadingView: UIView {
    /// Update display based on pull progress (0.0 to 1.0+)
    func setPullProgress(_ progress: CGFloat)

    /// Start loading animation
    func startAnimating()

    /// Stop loading animation
    func stopAnimating()
}

// MARK: - ElasticRefreshState

/// State of the refresh view
public enum ElasticRefreshState {
    case stopped
    case dragging
    case animatingBounce
    case loading
    case animatingToStopped
}

// MARK: - ElasticRefreshDirection

/// Direction of refresh (pull-to-refresh or load-more)
public enum ElasticRefreshDirection {
    case top    // Pull-to-refresh
    case bottom // Load-more
}

// MARK: - ElasticRefreshView

/// Overlay-based elastic refresh view with KVO scroll observation
public class ElasticRefreshView: UIView {

    // MARK: - Debug Logging

    /// Optional debug log handler for monitoring internal events
    public var debugLogHandler: ((String) -> Void)?

    private func log(_ message: String) {
        debugLogHandler?(message)
    }

    // MARK: - Properties

    private let direction: ElasticRefreshDirection
    private weak var scrollView: UIScrollView?
    private var actionHandler: (() -> Void)?
    private var loadingView: ElasticRefreshLoadingView?

    /// Configuration for position and behavior
    private let configuration: ElasticRefreshConfiguration

    private var state: ElasticRefreshState = .stopped {
        didSet {
            if oldValue != state {
                log("State changed: \(oldValue) → \(state)")
            }
        }
    }

    // Gesture and state tracking
    private var isHandlingRefresh: Bool = false
    private var refreshTriggerTime: TimeInterval = 0

    // UI components
    private let loadingContainer = UIView()

    // KVO observation flag
    private var isObservingScrollView = false

    // Touch detection
    private var initialTouchPoint: CGPoint = .zero
    private var lastContentOffset: CGPoint = .zero

    // Haptic feedback
    private let impactFeedback = UIImpactFeedbackGenerator(style: .light)

    // MARK: - Initialization

    /// Initialize elastic refresh view
    /// - Parameters:
    ///   - direction: Refresh direction (top for pull-to-refresh, bottom for load-more)
    ///   - scrollView: Associated scroll view
    ///   - configuration: Position and behavior configuration (default: generalList)
    public init(direction: ElasticRefreshDirection, scrollView: UIScrollView, configuration: ElasticRefreshConfiguration = .generalList) {
        self.direction = direction
        self.scrollView = scrollView
        self.configuration = configuration
        super.init(frame: .zero)

        setupOverlayView()
        observeScrollView()

        log("ElasticRefreshView initialized - direction: \(direction == .top ? "top" : "bottom")")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        removeScrollViewObserving()
        log("ElasticRefreshView deinit - direction: \(direction == .top ? "top" : "bottom")")
    }

    // MARK: - Setup

    private func setupOverlayView() {
        backgroundColor = .clear
        isUserInteractionEnabled = false
        translatesAutoresizingMaskIntoConstraints = false

        // Setup loading container
        addSubview(loadingContainer)
        loadingContainer.backgroundColor = .clear
        loadingContainer.alpha = 0
        loadingContainer.translatesAutoresizingMaskIntoConstraints = false

        if direction == .top {
            // Pull-to-refresh: loading container at top
            NSLayoutConstraint.activate([
                loadingContainer.centerXAnchor.constraint(equalTo: centerXAnchor),
                loadingContainer.topAnchor.constraint(equalTo: topAnchor, constant: configuration.pullToRefreshOffset),
                loadingContainer.widthAnchor.constraint(equalToConstant: configuration.loadingViewSize),
                loadingContainer.heightAnchor.constraint(equalToConstant: configuration.loadingViewSize)
            ])
            log("Pull-to-refresh container setup - top offset: \(configuration.pullToRefreshOffset)px")
        } else {
            // Load-more: loading container at bottom
            NSLayoutConstraint.activate([
                loadingContainer.centerXAnchor.constraint(equalTo: centerXAnchor),
                loadingContainer.bottomAnchor.constraint(equalTo: bottomAnchor, constant: configuration.loadMoreOffset),
                loadingContainer.widthAnchor.constraint(equalToConstant: configuration.loadingViewSize),
                loadingContainer.heightAnchor.constraint(equalToConstant: configuration.loadingViewSize)
            ])
            log("Load-more container setup - bottom offset: \(configuration.loadMoreOffset)px")
        }
    }

    private func observeScrollView() {
        guard let scrollView = scrollView, !isObservingScrollView else { return }
        scrollView.addObserver(self, forKeyPath: "contentOffset", options: [.new, .old], context: nil)
        isObservingScrollView = true
        log("Started observing ScrollView")
    }

    private func removeScrollViewObserving() {
        guard let scrollView = scrollView, isObservingScrollView else { return }
        scrollView.removeObserver(self, forKeyPath: "contentOffset")
        isObservingScrollView = false
        log("Stopped observing ScrollView")
    }

    // MARK: - Public Methods

    /// Add refresh action with optional custom loading view
    /// - Parameters:
    ///   - actionHandler: Closure called when refresh is triggered
    ///   - loadingView: Custom loading view (optional)
    public func addRefreshAction(_ actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView? = nil) {
        self.actionHandler = actionHandler
        self.loadingView = loadingView

        if let loadingView = loadingView {
            loadingContainer.addSubview(loadingView)
            loadingView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                loadingView.centerXAnchor.constraint(equalTo: loadingContainer.centerXAnchor),
                loadingView.centerYAnchor.constraint(equalTo: loadingContainer.centerYAnchor),
                loadingView.widthAnchor.constraint(equalToConstant: 30),
                loadingView.heightAnchor.constraint(equalToConstant: 30)
            ])
            log("Loading view added to overlay")
        }
    }

    /// Manually start loading animation
    public func startLoading() {
        guard state != .loading else {
            log("Already in loading state, ignoring")
            return
        }

        isHandlingRefresh = true
        state = .loading

        log("Starting refresh animation")

        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.3, options: [.allowUserInteraction], animations: {
            self.loadingContainer.alpha = 1.0
            self.loadingContainer.transform = .identity
        }) { _ in
            self.loadingView?.startAnimating()
        }
    }

    /// Stop loading animation
    public func stopLoading() {
        guard state == .loading || isHandlingRefresh else {
            log("Not in loading state, current: \(state)")
            return
        }

        log("Stopping refresh animation")

        loadingView?.stopAnimating()
        state = .animatingToStopped

        UIView.animate(withDuration: 0.4, delay: 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: [.allowUserInteraction], animations: {
            self.loadingContainer.alpha = 0.0
            self.loadingContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        }) { _ in
            self.state = .stopped
            self.isHandlingRefresh = false
            self.loadingContainer.transform = .identity
            self.loadingView?.setPullProgress(0)
            self.isUserInteractionEnabled = false

            // Execute scroll position restore if configured
            if self.configuration.shouldRestoreScrollPositionAfterRefresh {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                    guard let self = self else { return }
                    if self.state == .stopped && !self.isHandlingRefresh {
                        self.performScrollPositionRestore()
                    }
                }
            }

            self.log("Refresh animation completed, state reset")
        }
    }

    // MARK: - ScrollView Position Restore

    private func performScrollPositionRestore() {
        guard let scrollView = scrollView else { return }

        let targetOffset = calculateTargetRestoreOffset()
        let currentOffset = scrollView.contentOffset

        if abs(currentOffset.x - targetOffset.x) < 1.0 && abs(currentOffset.y - targetOffset.y) < 1.0 {
            log("ScrollView already at target position, skipping restore")
            return
        }

        log("ScrollView position restore - current: \(currentOffset), target: \(targetOffset)")

        DispatchQueue.main.asyncAfter(deadline: .now() + configuration.scrollRestoreAnimationDelay) { [weak self] in
            guard let self = self else { return }

            if self.state == .stopped && !self.isHandlingRefresh {
                self.executeScrollRestoreAnimation(to: targetOffset)
            }
        }
    }

    private func calculateTargetRestoreOffset() -> CGPoint {
        guard let scrollView = scrollView else { return .zero }

        if direction == .top {
            let targetY = -scrollView.contentInset.top
            return CGPoint(x: scrollView.contentOffset.x, y: targetY)
        } else {
            return calculateBottomRestoreOffset()
        }
    }

    private func calculateBottomRestoreOffset() -> CGPoint {
        guard let scrollView = scrollView else { return .zero }

        let scrollViewHeight = scrollView.frame.height
        let contentHeight = scrollView.contentSize.height
        let bottomInset = scrollView.contentInset.bottom

        if contentHeight <= scrollViewHeight - scrollView.contentInset.top - bottomInset {
            let targetY = -scrollView.contentInset.top
            return CGPoint(x: scrollView.contentOffset.x, y: targetY)
        }

        let maxOffsetY = contentHeight - scrollViewHeight + bottomInset
        let currentOffsetY = scrollView.contentOffset.y
        let targetY = min(currentOffsetY, maxOffsetY)

        return CGPoint(x: scrollView.contentOffset.x, y: targetY)
    }

    private func executeScrollRestoreAnimation(to targetOffset: CGPoint) {
        guard let scrollView = scrollView else { return }

        UIView.animate(
            withDuration: configuration.scrollRestoreAnimationDuration,
            delay: 0,
            usingSpringWithDamping: 0.8,
            initialSpringVelocity: 0.3,
            options: [.allowUserInteraction, .beginFromCurrentState]
        ) {
            scrollView.setContentOffset(targetOffset, animated: false)
        } completion: { finished in
            if finished {
                self.log("ScrollView position restore completed")
            }
        }
    }

    // MARK: - ScrollView Observation

    public override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "contentOffset" {
            guard let scrollView = scrollView,
                  let newValue = change?[.newKey] as? CGPoint,
                  let oldValue = change?[.oldKey] as? CGPoint else { return }

            handleScrollViewContentOffsetChange(scrollView: scrollView, newOffset: newValue, oldOffset: oldValue)
        }
    }

    private func handleScrollViewContentOffsetChange(scrollView: UIScrollView, newOffset: CGPoint, oldOffset: CGPoint) {
        guard !isHandlingRefresh else { return }

        let deltaY = newOffset.y - oldOffset.y

        if direction == .top {
            handleTopRefresh(scrollView: scrollView, newOffset: newOffset, oldOffset: oldOffset, deltaY: deltaY)
        } else {
            handleBottomRefresh(scrollView: scrollView, newOffset: newOffset, oldOffset: oldOffset, deltaY: deltaY)
        }
    }

    private func handleTopRefresh(scrollView: UIScrollView, newOffset: CGPoint, oldOffset: CGPoint, deltaY: CGFloat) {
        let topBoundary = -scrollView.contentInset.top
        let isAtTop = newOffset.y <= topBoundary
        let isPullingDown = deltaY < 0 && newOffset.y < oldOffset.y

        if isAtTop && isPullingDown && scrollView.isDragging {
            let pullDistance = abs(min(0, newOffset.y - topBoundary))

            if state == .stopped && pullDistance > 5 {
                state = .dragging
                isUserInteractionEnabled = true
                log("Entered pull-to-refresh drag state, distance: \(pullDistance)")
            }

            if state == .dragging || state == .animatingBounce {
                updateLoadingDisplay(pullDistance: pullDistance)
            }
        }

        if !scrollView.isDragging && (state == .dragging || state == .animatingBounce) {
            let pullDistance = abs(min(0, newOffset.y - topBoundary))
            handleDragEnd(pullDistance: pullDistance)
        }
    }

    private func handleBottomRefresh(scrollView: UIScrollView, newOffset: CGPoint, oldOffset: CGPoint, deltaY: CGFloat) {
        let scrollViewHeight = scrollView.frame.height
        let contentHeight = scrollView.contentSize.height
        let bottomInset = scrollView.contentInset.bottom
        let maxOffset = max(0, contentHeight - scrollViewHeight + bottomInset)

        let isAtBottom = newOffset.y >= maxOffset
        let isPullingUp = deltaY > 0 && newOffset.y > oldOffset.y

        if isAtBottom && isPullingUp && scrollView.isDragging {
            let pullDistance = max(0, newOffset.y - maxOffset)

            if state == .stopped && pullDistance > 5 {
                state = .dragging
                isUserInteractionEnabled = true
                log("Entered load-more drag state, distance: \(pullDistance)")
            }

            if state == .dragging || state == .animatingBounce {
                updateLoadingDisplay(pullDistance: pullDistance)
            }
        }

        if !scrollView.isDragging && (state == .dragging || state == .animatingBounce) {
            let pullDistance = max(0, newOffset.y - maxOffset)
            handleDragEnd(pullDistance: pullDistance)
        }
    }

    private func updateLoadingDisplay(pullDistance: CGFloat) {
        let progress = min(1.0, pullDistance / configuration.triggerDistance)

        loadingView?.setPullProgress(progress)

        let alpha = min(0.9, progress * 1.5)
        let scale = 0.7 + (progress * 0.3)

        loadingContainer.alpha = alpha
        loadingContainer.transform = CGAffineTransform(scaleX: scale, y: scale)

        // Haptic feedback when trigger threshold reached
        if pullDistance >= configuration.triggerDistance && state == .dragging {
            impactFeedback.impactOccurred()
            state = .animatingBounce
            log("Haptic feedback triggered, distance: \(pullDistance)")
        }
    }

    private func handleDragEnd(pullDistance: CGFloat) {
        log("Drag ended, distance: \(pullDistance), threshold: \(configuration.triggerDistance)")

        if pullDistance >= configuration.triggerDistance {
            log("Triggering \(direction == .top ? "pull-to-refresh" : "load-more")")
            triggerRefresh()
        } else {
            log("Threshold not reached, resetting")
            resetToStopped()
        }
    }

    private func triggerRefresh() {
        let currentTime = Date().timeIntervalSince1970

        // Prevent rapid triggers (minimum 1 second interval)
        if currentTime - refreshTriggerTime < 1.0 {
            log("Refresh triggered too frequently, ignoring")
            resetToStopped()
            return
        }

        refreshTriggerTime = currentTime
        startLoading()

        // Execute callback asynchronously
        DispatchQueue.main.async { [weak self] in
            self?.actionHandler?()
        }
    }

    private func resetToStopped() {
        state = .stopped
        isUserInteractionEnabled = false

        UIView.animate(withDuration: 0.3) {
            self.loadingContainer.alpha = 0.0
            self.loadingContainer.transform = .identity
        }

        loadingView?.setPullProgress(0)
    }

    // MARK: - Hit Testing

    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if state == .dragging || state == .animatingBounce {
            return self
        }
        return nil
    }

    public override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return (state == .dragging || state == .animatingBounce) && bounds.contains(point)
    }

    // MARK: - Compatibility Methods

    /// Set fill color (no-op for overlay mode)
    public func setFillColor(_ color: UIColor) {
        // Overlay mode doesn't use fill color
    }

    /// Set background color
    public func setBackgroundColor(_ color: UIColor) {
        backgroundColor = color
    }
}

//
//  UIScrollView+ElasticRefresh.swift
//  ElasticRefresh
//
//  MIT License - Copyright (c) 2025 tie-xue
//

import UIKit

// MARK: - UIScrollView Extension

extension UIScrollView {

    // MARK: - Associated Objects Keys

    private struct AssociatedKeys {
        static var pullToRefreshView = "pullToRefreshView"
        static var loadMoreView = "loadMoreView"
        static var debugLogHandler = "debugLogHandler"
    }

    // MARK: - Debug Logging

    /// Optional debug log handler for monitoring refresh events
    public var elastic_debugLogHandler: ((String) -> Void)? {
        get {
            return objc_getAssociatedObject(self, &AssociatedKeys.debugLogHandler) as? (String) -> Void
        }
        set {
            objc_setAssociatedObject(self, &AssociatedKeys.debugLogHandler, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            pullToRefreshView?.debugLogHandler = newValue
            loadMoreView?.debugLogHandler = newValue
        }
    }

    // MARK: - Properties

    private var pullToRefreshView: ElasticRefreshView? {
        get {
            return objc_getAssociatedObject(self, &AssociatedKeys.pullToRefreshView) as? ElasticRefreshView
        }
        set {
            objc_setAssociatedObject(self, &AssociatedKeys.pullToRefreshView, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    private var loadMoreView: ElasticRefreshView? {
        get {
            return objc_getAssociatedObject(self, &AssociatedKeys.loadMoreView) as? ElasticRefreshView
        }
        set {
            objc_setAssociatedObject(self, &AssociatedKeys.loadMoreView, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    // MARK: - Pull-to-Refresh Methods

    /// Add pull-to-refresh with default loading view
    /// - Parameter actionHandler: Closure called when refresh is triggered
    public func elastic_addPullToRefresh(actionHandler: @escaping () -> Void) {
        let loadingView = ElasticRefreshCircleLoadingView()
        loadingView.tintColor = .systemBlue
        elastic_addPullToRefresh(actionHandler: actionHandler, loadingView: loadingView)
    }

    /// Add pull-to-refresh with custom loading view
    /// - Parameters:
    ///   - actionHandler: Closure called when refresh is triggered
    ///   - loadingView: Custom loading view
    public func elastic_addPullToRefresh(actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView) {
        elastic_addPullToRefresh(actionHandler: actionHandler, loadingView: loadingView, configuration: .generalList)
    }

    /// Add pull-to-refresh with custom loading view and configuration
    /// - Parameters:
    ///   - actionHandler: Closure called when refresh is triggered
    ///   - loadingView: Custom loading view
    ///   - configuration: Position and behavior configuration
    public func elastic_addPullToRefresh(actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView, configuration: ElasticRefreshConfiguration) {
        removePullToRefresh()

        let refreshView = ElasticRefreshView(direction: .top, scrollView: self, configuration: configuration)
        refreshView.debugLogHandler = elastic_debugLogHandler
        refreshView.addRefreshAction(actionHandler, loadingView: loadingView)

        if let parentView = superview {
            parentView.addSubview(refreshView)

            NSLayoutConstraint.activate([
                refreshView.topAnchor.constraint(equalTo: topAnchor),
                refreshView.leadingAnchor.constraint(equalTo: leadingAnchor),
                refreshView.trailingAnchor.constraint(equalTo: trailingAnchor),
                refreshView.bottomAnchor.constraint(equalTo: bottomAnchor)
            ])

            parentView.bringSubviewToFront(refreshView)
            pullToRefreshView = refreshView
        }
    }

    /// Set pull-to-refresh fill color
    public func elastic_setPullToRefreshFillColor(_ color: UIColor) {
        pullToRefreshView?.setFillColor(color)
    }

    /// Set pull-to-refresh background color
    public func elastic_setPullToRefreshBackgroundColor(_ color: UIColor) {
        pullToRefreshView?.setBackgroundColor(color)
    }

    /// Manually start pull-to-refresh
    public func elastic_startPullToRefresh() {
        pullToRefreshView?.startLoading()
    }

    /// Stop pull-to-refresh
    public func elastic_stopPullToRefresh() {
        pullToRefreshView?.stopLoading()
    }

    /// Remove pull-to-refresh
    public func elastic_removePullToRefresh() {
        pullToRefreshView?.removeFromSuperview()
        pullToRefreshView = nil
    }

    // MARK: - Load-More Methods

    /// Add load-more with default loading view
    /// - Parameter actionHandler: Closure called when load-more is triggered
    public func elastic_addLoadMore(actionHandler: @escaping () -> Void) {
        let loadingView = ElasticRefreshSpinnerLoadingView()
        loadingView.tintColor = .systemGray
        elastic_addLoadMore(actionHandler: actionHandler, loadingView: loadingView)
    }

    /// Add load-more with custom loading view
    /// - Parameters:
    ///   - actionHandler: Closure called when load-more is triggered
    ///   - loadingView: Custom loading view
    public func elastic_addLoadMore(actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView) {
        elastic_addLoadMore(actionHandler: actionHandler, loadingView: loadingView, configuration: .generalList)
    }

    /// Add load-more with custom loading view and configuration
    /// - Parameters:
    ///   - actionHandler: Closure called when load-more is triggered
    ///   - loadingView: Custom loading view
    ///   - configuration: Position and behavior configuration
    public func elastic_addLoadMore(actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView, configuration: ElasticRefreshConfiguration) {
        removeLoadMore()

        let refreshView = ElasticRefreshView(direction: .bottom, scrollView: self, configuration: configuration)
        refreshView.debugLogHandler = elastic_debugLogHandler
        refreshView.addRefreshAction(actionHandler, loadingView: loadingView)

        if let parentView = superview {
            parentView.addSubview(refreshView)

            NSLayoutConstraint.activate([
                refreshView.topAnchor.constraint(equalTo: topAnchor),
                refreshView.leadingAnchor.constraint(equalTo: leadingAnchor),
                refreshView.trailingAnchor.constraint(equalTo: trailingAnchor),
                refreshView.bottomAnchor.constraint(equalTo: bottomAnchor)
            ])

            parentView.bringSubviewToFront(refreshView)
            loadMoreView = refreshView
        }
    }

    /// Set load-more fill color
    public func elastic_setLoadMoreFillColor(_ color: UIColor) {
        loadMoreView?.setFillColor(color)
    }

    /// Set load-more background color
    public func elastic_setLoadMoreBackgroundColor(_ color: UIColor) {
        loadMoreView?.setBackgroundColor(color)
    }

    /// Manually start load-more
    public func elastic_startLoadMore() {
        loadMoreView?.startLoading()
    }

    /// Stop load-more
    public func elastic_stopLoadMore() {
        loadMoreView?.stopLoading()
    }

    /// Remove load-more
    public func elastic_removeLoadMore() {
        loadMoreView?.removeFromSuperview()
        loadMoreView = nil
    }

    // MARK: - Configuration-Based Convenience Methods

    /// Add pull-to-refresh with discoverTab configuration
    public func elastic_addPullToRefreshForDiscoverTab(actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView) {
        elastic_addPullToRefresh(actionHandler: actionHandler, loadingView: loadingView, configuration: .discoverTab)
    }

    /// Add load-more with discoverTab configuration
    public func elastic_addLoadMoreForDiscoverTab(actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView) {
        elastic_addLoadMore(actionHandler: actionHandler, loadingView: loadingView, configuration: .discoverTab)
    }

    /// Add pull-to-refresh with generalList configuration
    public func elastic_addPullToRefreshForGeneralList(actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView) {
        elastic_addPullToRefresh(actionHandler: actionHandler, loadingView: loadingView, configuration: .generalList)
    }

    /// Add load-more with generalList configuration
    public func elastic_addLoadMoreForGeneralList(actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView) {
        elastic_addLoadMore(actionHandler: actionHandler, loadingView: loadingView, configuration: .generalList)
    }

    /// Add pull-to-refresh with custom position
    public func elastic_addPullToRefreshWithCustomPosition(actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView, topOffset: CGFloat, bottomOffset: CGFloat) {
        let customConfig = ElasticRefreshConfiguration.custom(top: topOffset, bottom: bottomOffset)
        elastic_addPullToRefresh(actionHandler: actionHandler, loadingView: loadingView, configuration: customConfig)
    }

    /// Add load-more with custom position
    public func elastic_addLoadMoreWithCustomPosition(actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView, topOffset: CGFloat, bottomOffset: CGFloat) {
        let customConfig = ElasticRefreshConfiguration.custom(top: topOffset, bottom: bottomOffset)
        elastic_addLoadMore(actionHandler: actionHandler, loadingView: loadingView, configuration: customConfig)
    }

    // MARK: - Convenience Methods

    /// Stop all refreshing states
    public func elastic_stopAllRefreshing() {
        elastic_stopPullToRefresh()
        elastic_stopLoadMore()
    }

    /// Remove all refresh components
    public func elastic_removeAllRefresh() {
        elastic_removePullToRefresh()
        elastic_removeLoadMore()
    }

    // MARK: - DGElasticPullToRefresh Compatibility

    /// Add pull-to-refresh (DGElasticPullToRefresh naming style)
    public func dg_addPullToRefreshWithActionHandler(_ actionHandler: @escaping () -> Void) {
        elastic_addPullToRefresh(actionHandler: actionHandler)
    }

    /// Add pull-to-refresh with loading view (DGElasticPullToRefresh naming style)
    public func dg_addPullToRefreshWithActionHandler(_ actionHandler: @escaping () -> Void, loadingView: ElasticRefreshLoadingView) {
        elastic_addPullToRefresh(actionHandler: actionHandler, loadingView: loadingView)
    }

    /// Set fill color (DGElasticPullToRefresh naming style)
    public func dg_setPullToRefreshFillColor(_ color: UIColor) {
        elastic_setPullToRefreshFillColor(color)
    }

    /// Set background color (DGElasticPullToRefresh naming style)
    public func dg_setPullToRefreshBackgroundColor(_ color: UIColor) {
        elastic_setPullToRefreshBackgroundColor(color)
    }

    /// Start loading (DGElasticPullToRefresh naming style)
    public func dg_startLoading() {
        elastic_startPullToRefresh()
    }

    /// Stop loading (DGElasticPullToRefresh naming style)
    public func dg_stopLoading() {
        elastic_stopPullToRefresh()
    }

    /// Remove pull-to-refresh (DGElasticPullToRefresh naming style)
    public func dg_removePullToRefresh() {
        elastic_removePullToRefresh()
    }
}

// MARK: - Private Methods

private extension UIScrollView {

    func removePullToRefresh() {
        pullToRefreshView?.removeFromSuperview()
        pullToRefreshView = nil
    }

    func removeLoadMore() {
        loadMoreView?.removeFromSuperview()
        loadMoreView = nil
    }
}

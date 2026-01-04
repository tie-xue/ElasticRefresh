import XCTest
@testable import ElasticRefresh

final class ElasticRefreshTests: XCTestCase {

    // MARK: - Configuration Tests

    func testDefaultGeneralListConfiguration() {
        let config = ElasticRefreshConfiguration.generalList

        XCTAssertEqual(config.pullToRefreshOffset, 20.0)
        XCTAssertEqual(config.loadMoreOffset, -50.0)
        XCTAssertEqual(config.loadingViewSize, 50.0)
        XCTAssertEqual(config.triggerDistance, 80.0)
        XCTAssertEqual(config.maxPullDistance, 150.0)
        XCTAssertTrue(config.shouldRestoreScrollPositionAfterRefresh)
    }

    func testDiscoverTabConfiguration() {
        let config = ElasticRefreshConfiguration.discoverTab

        XCTAssertEqual(config.pullToRefreshOffset, 80.0)
        XCTAssertEqual(config.loadMoreOffset, -100.0)
        XCTAssertFalse(config.shouldRestoreScrollPositionAfterRefresh)
    }

    func testCompactConfiguration() {
        let config = ElasticRefreshConfiguration.compact

        XCTAssertEqual(config.pullToRefreshOffset, 40.0)
        XCTAssertEqual(config.loadMoreOffset, -60.0)
        XCTAssertEqual(config.loadingViewSize, 40.0)
        XCTAssertEqual(config.triggerDistance, 60.0)
        XCTAssertTrue(config.shouldRestoreScrollPositionAfterRefresh)
    }

    func testSpaciousConfiguration() {
        let config = ElasticRefreshConfiguration.spacious

        XCTAssertEqual(config.pullToRefreshOffset, 100.0)
        XCTAssertEqual(config.loadMoreOffset, -120.0)
        XCTAssertEqual(config.loadingViewSize, 60.0)
        XCTAssertTrue(config.shouldRestoreScrollPositionAfterRefresh)
    }

    func testCustomConfiguration() {
        let config = ElasticRefreshConfiguration.custom(
            top: 50,
            bottom: -70,
            loadingSize: 45,
            triggerDistance: 90,
            maxPullDistance: 160,
            shouldRestorePosition: false,
            restoreAnimationDuration: 0.8,
            restoreAnimationDelay: 1.5
        )

        XCTAssertEqual(config.pullToRefreshOffset, 50.0)
        XCTAssertEqual(config.loadMoreOffset, -70.0)
        XCTAssertEqual(config.loadingViewSize, 45.0)
        XCTAssertEqual(config.triggerDistance, 90.0)
        XCTAssertEqual(config.maxPullDistance, 160.0)
        XCTAssertFalse(config.shouldRestoreScrollPositionAfterRefresh)
        XCTAssertEqual(config.scrollRestoreAnimationDuration, 0.8)
        XCTAssertEqual(config.scrollRestoreAnimationDelay, 1.5)
    }

    func testConfigurationEquatable() {
        let config1 = ElasticRefreshConfiguration.generalList
        let config2 = ElasticRefreshConfiguration.generalList
        let config3 = ElasticRefreshConfiguration.discoverTab

        XCTAssertEqual(config1, config2)
        XCTAssertNotEqual(config1, config3)
    }

    func testPositionTypeConfiguration() {
        XCTAssertEqual(
            ElasticRefreshPositionType.generalList.configuration,
            ElasticRefreshConfiguration.generalList
        )
        XCTAssertEqual(
            ElasticRefreshPositionType.discoverTab.configuration,
            ElasticRefreshConfiguration.discoverTab
        )
    }

    // MARK: - Loading View Tests

    func testCircleLoadingViewIntrinsicSize() {
        let view = ElasticRefreshCircleLoadingView()
        XCTAssertEqual(view.intrinsicContentSize, CGSize(width: 24, height: 24))
    }

    func testSpinnerLoadingViewIntrinsicSize() {
        let view = ElasticRefreshSpinnerLoadingView()
        XCTAssertEqual(view.intrinsicContentSize, CGSize(width: 30, height: 30))
    }

    func testArrowLoadingViewIntrinsicSize() {
        let view = ElasticRefreshArrowLoadingView()
        XCTAssertEqual(view.intrinsicContentSize, CGSize(width: 80, height: 40))
    }

    func testArrowLoadingViewCustomText() {
        let view = ElasticRefreshArrowLoadingView()
        view.pullText = "Custom Pull"
        view.releaseText = "Custom Release"
        view.refreshingText = "Custom Refreshing"

        XCTAssertEqual(view.pullText, "Custom Pull")
        XCTAssertEqual(view.releaseText, "Custom Release")
        XCTAssertEqual(view.refreshingText, "Custom Refreshing")
    }

    func testRotatingCircleConfiguration() {
        let view = ElasticRefreshRotatingCircleLoadingView()
        view.configureCircle(radius: 15, lineWidth: 3, color: .red, maxProgress: 0.9)

        XCTAssertEqual(view.circleRadius, 15)
        XCTAssertEqual(view.circleLineWidth, 3)
        XCTAssertEqual(view.maxPullProgress, 0.9)
    }

    // MARK: - Loading View Protocol Tests

    func testCircleLoadingViewProgress() {
        let view = ElasticRefreshCircleLoadingView()

        view.setPullProgress(0.5)
        // Should not crash

        view.startAnimating()
        // Should not crash

        view.stopAnimating()
        // Should not crash
    }

    func testSpinnerLoadingViewProgress() {
        let view = ElasticRefreshSpinnerLoadingView()

        view.setPullProgress(0.5)
        view.startAnimating()
        view.stopAnimating()
        // Should not crash
    }

    func testArrowLoadingViewProgress() {
        let view = ElasticRefreshArrowLoadingView()

        view.setPullProgress(0.5)
        view.setPullProgress(1.0) // Should trigger release text
        view.setPullProgress(0.5) // Should reset to pull text
        view.startAnimating()
        view.stopAnimating()
        // Should not crash
    }

    func testDotsLoadingViewProgress() {
        let view = ElasticRefreshDotsLoadingView()

        view.setPullProgress(0.5)
        view.startAnimating()
        view.stopAnimating()
        // Should not crash
    }

    // MARK: - AutoLoadMoreCoordinator Config Tests

    func testAutoLoadMoreDefaultConfig() {
        let config = AutoLoadMoreCoordinator.Config()

        XCTAssertEqual(config.triggerDistance, 800)
        XCTAssertEqual(config.minTriggerInterval, 0.8)
        XCTAssertTrue(config.startElasticSpinner)
        XCTAssertFalse(config.requireDecelerationEnd)
    }

    func testAutoLoadMoreCustomConfig() {
        let config = AutoLoadMoreCoordinator.Config(
            triggerDistance: 600,
            minTriggerInterval: 1.0,
            startElasticSpinner: false,
            requireDecelerationEnd: true
        )

        XCTAssertEqual(config.triggerDistance, 600)
        XCTAssertEqual(config.minTriggerInterval, 1.0)
        XCTAssertFalse(config.startElasticSpinner)
        XCTAssertTrue(config.requireDecelerationEnd)
    }

    // MARK: - Debug Description Tests

    func testConfigurationDebugDescription() {
        let config = ElasticRefreshConfiguration.generalList
        let description = config.debugDescription

        XCTAssertTrue(description.contains("pullToRefreshOffset"))
        XCTAssertTrue(description.contains("loadMoreOffset"))
        XCTAssertTrue(description.contains("shouldRestoreScrollPositionAfterRefresh"))
    }
}

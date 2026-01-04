//
//  ElasticRefreshLoadingViews.swift
//  ElasticRefresh
//
//  MIT License - Copyright (c) 2025 tie-xue
//

import UIKit

// MARK: - ElasticRefreshCircleLoadingView

/// Simple circle loading view with stroke animation
public class ElasticRefreshCircleLoadingView: UIView, ElasticRefreshLoadingView {

    private var circleLayer = CAShapeLayer()
    private var isAnimating = false
    private var currentProgress: CGFloat = 0

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupCircleLayer()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupCircleLayer() {
        let radius: CGFloat = 12.0
        let center = CGPoint(x: radius, y: radius)
        let path = UIBezierPath(arcCenter: center,
                               radius: radius,
                               startAngle: -CGFloat.pi / 2,
                               endAngle: CGFloat.pi * 3 / 2,
                               clockwise: true)

        circleLayer.path = path.cgPath
        circleLayer.fillColor = UIColor.clear.cgColor
        circleLayer.strokeColor = tintColor.cgColor
        circleLayer.lineWidth = 2.0
        circleLayer.strokeEnd = 0.0
        circleLayer.lineCap = .round
        circleLayer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        circleLayer.position = center

        layer.addSublayer(circleLayer)
    }

    public override func tintColorDidChange() {
        super.tintColorDidChange()
        circleLayer.strokeColor = tintColor.cgColor
    }

    public override var intrinsicContentSize: CGSize {
        return CGSize(width: 24, height: 24)
    }

    // MARK: - ElasticRefreshLoadingView

    public func setPullProgress(_ progress: CGFloat) {
        if !isAnimating {
            currentProgress = progress
            circleLayer.strokeEnd = progress

            let scale = 0.8 + (progress * 0.2)
            transform = CGAffineTransform(scaleX: scale, y: scale)
        }
    }

    public func startAnimating() {
        if !isAnimating {
            isAnimating = true

            UIView.animate(withDuration: 0.2) {
                self.transform = .identity
            }

            let rotationAnimation = CABasicAnimation(keyPath: "transform.rotation.z")
            rotationAnimation.toValue = NSNumber(value: Double.pi * 2.0)
            rotationAnimation.duration = 1.0
            rotationAnimation.repeatCount = Float.greatestFiniteMagnitude

            let strokeAnimation = CABasicAnimation(keyPath: "strokeEnd")
            strokeAnimation.fromValue = 0.2
            strokeAnimation.toValue = 0.9
            strokeAnimation.duration = 1.0
            strokeAnimation.autoreverses = true
            strokeAnimation.repeatCount = Float.greatestFiniteMagnitude

            circleLayer.add(rotationAnimation, forKey: "rotationAnimation")
            circleLayer.add(strokeAnimation, forKey: "strokeAnimation")
        }
    }

    public func stopAnimating() {
        if isAnimating {
            isAnimating = false
            circleLayer.removeAllAnimations()
            circleLayer.strokeEnd = 0.0
            transform = .identity
        }
    }
}

// MARK: - ElasticRefreshSpinnerLoadingView

/// Spinner-style loading view with background track
public class ElasticRefreshSpinnerLoadingView: UIView, ElasticRefreshLoadingView {

    private var spinnerLayer = CAShapeLayer()
    private var progressLayer = CAShapeLayer()
    private var isAnimating = false

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupLayers() {
        let radius: CGFloat = 15.0
        let center = CGPoint(x: radius, y: radius)
        let path = UIBezierPath(arcCenter: center,
                               radius: radius - 2,
                               startAngle: -CGFloat.pi / 2,
                               endAngle: CGFloat.pi * 3 / 2,
                               clockwise: true)

        // Background circle
        spinnerLayer.path = path.cgPath
        spinnerLayer.fillColor = UIColor.clear.cgColor
        spinnerLayer.strokeColor = tintColor.withAlphaComponent(0.2).cgColor
        spinnerLayer.lineWidth = 2.0
        spinnerLayer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        spinnerLayer.position = center

        // Progress circle
        progressLayer.path = path.cgPath
        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = tintColor.cgColor
        progressLayer.lineWidth = 2.0
        progressLayer.strokeEnd = 0.0
        progressLayer.lineCap = .round
        progressLayer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        progressLayer.position = center

        layer.addSublayer(spinnerLayer)
        layer.addSublayer(progressLayer)
    }

    public override func tintColorDidChange() {
        super.tintColorDidChange()
        spinnerLayer.strokeColor = tintColor.withAlphaComponent(0.2).cgColor
        progressLayer.strokeColor = tintColor.cgColor
    }

    public override var intrinsicContentSize: CGSize {
        return CGSize(width: 30, height: 30)
    }

    // MARK: - ElasticRefreshLoadingView

    public func setPullProgress(_ progress: CGFloat) {
        if !isAnimating {
            progressLayer.strokeEnd = progress * 0.8
            spinnerLayer.opacity = Float(progress * 0.5)

            let rotation = progress * CGFloat.pi * 0.5
            transform = CGAffineTransform(rotationAngle: rotation)
        }
    }

    public func startAnimating() {
        if !isAnimating {
            isAnimating = true

            let rotationAnimation = CABasicAnimation(keyPath: "transform.rotation.z")
            rotationAnimation.toValue = NSNumber(value: Double.pi * 2.0)
            rotationAnimation.duration = 1.2
            rotationAnimation.repeatCount = Float.greatestFiniteMagnitude

            progressLayer.strokeEnd = 0.75
            spinnerLayer.opacity = 1.0
            progressLayer.add(rotationAnimation, forKey: "rotationAnimation")
        }
    }

    public func stopAnimating() {
        if isAnimating {
            isAnimating = false
            progressLayer.removeAllAnimations()
            progressLayer.strokeEnd = 0.0
            spinnerLayer.opacity = 0.0
            transform = .identity
        }
    }
}

// MARK: - ElasticRefreshArrowLoadingView

/// Arrow-style loading view with status text
public class ElasticRefreshArrowLoadingView: UIView, ElasticRefreshLoadingView {

    private let arrowImageView = UIImageView()
    private let activityIndicator = UIActivityIndicatorView()
    private let statusLabel = UILabel()
    private var isAnimating = false
    private var hasTriggered = false

    /// Text shown when pulling
    public var pullText: String = "Pull to refresh"

    /// Text shown when release threshold reached
    public var releaseText: String = "Release to refresh"

    /// Text shown while refreshing
    public var refreshingText: String = "Refreshing..."

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        addSubview(arrowImageView)
        addSubview(activityIndicator)
        addSubview(statusLabel)

        // Arrow setup
        arrowImageView.image = UIImage(systemName: "arrow.down")
        arrowImageView.tintColor = tintColor
        arrowImageView.contentMode = .scaleAspectFit
        arrowImageView.translatesAutoresizingMaskIntoConstraints = false

        // Activity indicator
        activityIndicator.style = .medium
        activityIndicator.color = tintColor
        activityIndicator.hidesWhenStopped = true
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false

        // Status label
        statusLabel.text = pullText
        statusLabel.font = UIFont.systemFont(ofSize: 12)
        statusLabel.textColor = tintColor.withAlphaComponent(0.8)
        statusLabel.textAlignment = .center
        statusLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            arrowImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            arrowImageView.topAnchor.constraint(equalTo: topAnchor),
            arrowImageView.widthAnchor.constraint(equalToConstant: 20),
            arrowImageView.heightAnchor.constraint(equalToConstant: 20),

            activityIndicator.centerXAnchor.constraint(equalTo: arrowImageView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: arrowImageView.centerYAnchor),

            statusLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            statusLabel.topAnchor.constraint(equalTo: arrowImageView.bottomAnchor, constant: 4),
            statusLabel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    public override var intrinsicContentSize: CGSize {
        return CGSize(width: 80, height: 40)
    }

    public override func tintColorDidChange() {
        super.tintColorDidChange()
        arrowImageView.tintColor = tintColor
        activityIndicator.color = tintColor
        statusLabel.textColor = tintColor.withAlphaComponent(0.8)
    }

    // MARK: - ElasticRefreshLoadingView

    public func setPullProgress(_ progress: CGFloat) {
        if !isAnimating {
            arrowImageView.alpha = 1.0
            activityIndicator.alpha = 0.0

            if progress >= 1.0 && !hasTriggered {
                hasTriggered = true
                statusLabel.text = releaseText

                UIView.animate(withDuration: 0.2) {
                    self.arrowImageView.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
                }

                let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                impactFeedback.impactOccurred()

            } else if progress < 1.0 && hasTriggered {
                hasTriggered = false
                statusLabel.text = pullText

                UIView.animate(withDuration: 0.2) {
                    self.arrowImageView.transform = .identity
                }
            }

            let alpha = min(1.0, progress * 1.5)
            let scale = 0.8 + (progress * 0.2)

            self.alpha = alpha

            let currentRotation = atan2(arrowImageView.transform.b, arrowImageView.transform.a)
            arrowImageView.transform = CGAffineTransform(scaleX: scale, y: scale).rotated(by: currentRotation)
        }
    }

    public func startAnimating() {
        if !isAnimating {
            isAnimating = true
            statusLabel.text = refreshingText

            UIView.animate(withDuration: 0.2) {
                self.arrowImageView.alpha = 0.0
                self.activityIndicator.alpha = 1.0
                self.alpha = 1.0
            }

            activityIndicator.startAnimating()
        }
    }

    public func stopAnimating() {
        if isAnimating {
            isAnimating = false
            hasTriggered = false

            activityIndicator.stopAnimating()
            statusLabel.text = pullText

            UIView.animate(withDuration: 0.2) {
                self.arrowImageView.alpha = 1.0
                self.activityIndicator.alpha = 0.0
                self.arrowImageView.transform = .identity
                self.alpha = 0.3
            }
        }
    }
}

// MARK: - ElasticRefreshDotsLoadingView

/// Three-dot loading view with bounce animation
public class ElasticRefreshDotsLoadingView: UIView, ElasticRefreshLoadingView {

    private var dots: [UIView] = []
    private var isAnimating = false

    /// Dot size
    public var dotSize: CGFloat = 8.0

    /// Spacing between dots
    public var dotSpacing: CGFloat = 6.0

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupDots()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupDots() {
        for i in 0..<3 {
            let dot = UIView()
            dot.backgroundColor = tintColor
            dot.layer.cornerRadius = dotSize / 2
            dot.translatesAutoresizingMaskIntoConstraints = false
            addSubview(dot)
            dots.append(dot)

            let xOffset = CGFloat(i) * (dotSize + dotSpacing)
            NSLayoutConstraint.activate([
                dot.centerYAnchor.constraint(equalTo: centerYAnchor),
                dot.leadingAnchor.constraint(equalTo: leadingAnchor, constant: xOffset),
                dot.widthAnchor.constraint(equalToConstant: dotSize),
                dot.heightAnchor.constraint(equalToConstant: dotSize)
            ])
        }
    }

    public override var intrinsicContentSize: CGSize {
        let width = (dotSize * 3) + (dotSpacing * 2)
        return CGSize(width: width, height: dotSize)
    }

    public override func tintColorDidChange() {
        super.tintColorDidChange()
        dots.forEach { $0.backgroundColor = tintColor }
    }

    // MARK: - ElasticRefreshLoadingView

    public func setPullProgress(_ progress: CGFloat) {
        if !isAnimating {
            let scale = 0.5 + (progress * 0.5)
            transform = CGAffineTransform(scaleX: scale, y: scale)
            alpha = progress

            // Staggered appearance
            for (index, dot) in dots.enumerated() {
                let threshold = CGFloat(index) * 0.3
                let dotProgress = max(0, min(1, (progress - threshold) / 0.3))
                dot.alpha = dotProgress
            }
        }
    }

    public func startAnimating() {
        if !isAnimating {
            isAnimating = true
            transform = .identity
            alpha = 1.0
            dots.forEach { $0.alpha = 1.0 }

            for (index, dot) in dots.enumerated() {
                let delay = Double(index) * 0.15

                UIView.animate(
                    withDuration: 0.4,
                    delay: delay,
                    options: [.repeat, .autoreverse],
                    animations: {
                        dot.transform = CGAffineTransform(translationX: 0, y: -8)
                    }
                )
            }
        }
    }

    public func stopAnimating() {
        if isAnimating {
            isAnimating = false

            dots.forEach { dot in
                dot.layer.removeAllAnimations()
                dot.transform = .identity
            }

            alpha = 0
            transform = .identity
        }
    }
}

// MARK: - ElasticRefreshRotatingCircleLoadingView

/// Rotating circle with configurable appearance
public class ElasticRefreshRotatingCircleLoadingView: UIView, ElasticRefreshLoadingView {

    // MARK: - Configurable Properties

    /// Circle radius
    public var circleRadius: CGFloat = 9.0 {
        didSet { updateCirclePath() }
    }

    /// Circle line width
    public var circleLineWidth: CGFloat = 1.5 {
        didSet {
            progressCircle.lineWidth = circleLineWidth
            rotatingCircle.lineWidth = circleLineWidth
        }
    }

    /// Maximum progress during pull (0.0 to 1.0)
    public var maxPullProgress: CGFloat = 0.85

    /// Circle color
    public var circleColor: UIColor = .white {
        didSet {
            progressCircle.strokeColor = circleColor.cgColor
            rotatingCircle.strokeColor = circleColor.cgColor
        }
    }

    /// Rotation animation duration
    public var rotationDuration: CFTimeInterval = 2.0

    /// Scale range during pull
    public var scaleRange: (min: CGFloat, max: CGFloat) = (0.8, 1.0)

    // MARK: - Private Properties

    private var progressCircle: CAShapeLayer!
    private var rotatingCircle: CAShapeLayer!
    private var isAnimating = false

    // MARK: - Initialization

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        progressCircle = CAShapeLayer()
        progressCircle.fillColor = UIColor.clear.cgColor
        progressCircle.strokeColor = circleColor.cgColor
        progressCircle.lineWidth = circleLineWidth
        progressCircle.strokeEnd = 0.0
        progressCircle.lineCap = .round
        progressCircle.anchorPoint = CGPoint(x: 0.5, y: 0.5)

        rotatingCircle = CAShapeLayer()
        rotatingCircle.fillColor = UIColor.clear.cgColor
        rotatingCircle.strokeColor = circleColor.cgColor
        rotatingCircle.lineWidth = circleLineWidth
        rotatingCircle.strokeEnd = maxPullProgress
        rotatingCircle.lineCap = .round
        rotatingCircle.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        rotatingCircle.opacity = 0.0

        layer.addSublayer(progressCircle)
        layer.addSublayer(rotatingCircle)

        updateCirclePath()
        alpha = 0
    }

    private func updateCirclePath() {
        let center = CGPoint(x: circleRadius, y: circleRadius)
        let path = UIBezierPath(arcCenter: center,
                               radius: circleRadius - circleLineWidth/2,
                               startAngle: -CGFloat.pi / 2,
                               endAngle: CGFloat.pi * 3 / 2,
                               clockwise: true)

        progressCircle.path = path.cgPath
        rotatingCircle.path = path.cgPath

        let size = circleRadius * 2
        progressCircle.frame = CGRect(x: 0, y: 0, width: size, height: size)
        rotatingCircle.frame = CGRect(x: 0, y: 0, width: size, height: size)
    }

    public override var intrinsicContentSize: CGSize {
        let size = circleRadius * 2 + circleLineWidth
        return CGSize(width: size, height: size)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        let center = CGPoint(x: bounds.width / 2, y: bounds.height / 2)
        progressCircle.position = center
        rotatingCircle.position = center
    }

    public override func tintColorDidChange() {
        super.tintColorDidChange()
        circleColor = tintColor
    }

    // MARK: - ElasticRefreshLoadingView

    public func setPullProgress(_ progress: CGFloat) {
        if !isAnimating {
            progressCircle.opacity = 1.0
            rotatingCircle.opacity = 0.0

            let clampedProgress = min(progress, 1.0)
            progressCircle.strokeEnd = clampedProgress * maxPullProgress

            alpha = min(1.0, clampedProgress * 1.5)

            let scale = scaleRange.min + (clampedProgress * (scaleRange.max - scaleRange.min))
            transform = CGAffineTransform(scaleX: scale, y: scale)

            if clampedProgress >= 1.0 {
                let previewRotation = CGFloat.pi * 0.1
                progressCircle.transform = CATransform3DMakeRotation(previewRotation, 0, 0, 1)
            } else {
                progressCircle.transform = CATransform3DIdentity
            }
        }
    }

    public func startAnimating() {
        if !isAnimating {
            isAnimating = true

            progressCircle.opacity = 0.0
            rotatingCircle.opacity = 1.0

            alpha = 1.0
            transform = .identity
            progressCircle.transform = CATransform3DIdentity

            let rotationAnimation = CABasicAnimation(keyPath: "transform.rotation.z")
            rotationAnimation.toValue = NSNumber(value: Double.pi * 2.0)
            rotationAnimation.duration = rotationDuration
            rotationAnimation.repeatCount = Float.greatestFiniteMagnitude
            rotationAnimation.timingFunction = CAMediaTimingFunction(name: .linear)

            rotatingCircle.add(rotationAnimation, forKey: "rotationAnimation")
        }
    }

    public func stopAnimating() {
        if isAnimating {
            isAnimating = false

            rotatingCircle.removeAllAnimations()

            rotatingCircle.opacity = 0.0
            progressCircle.opacity = 1.0

            progressCircle.strokeEnd = 0.0
            progressCircle.transform = CATransform3DIdentity
            alpha = 0.0
            transform = .identity
        }
    }

    // MARK: - Configuration Methods

    /// Configure circle appearance
    public func configureCircle(radius: CGFloat = 12.0,
                               lineWidth: CGFloat = 2.0,
                               color: UIColor = .white,
                               maxProgress: CGFloat = 0.85) {
        self.circleRadius = radius
        self.circleLineWidth = lineWidth
        self.circleColor = color
        self.maxPullProgress = maxProgress
    }

    /// Configure animation style
    public func configureAnimation(duration: CFTimeInterval = 1.0,
                                  scaleRange: (min: CGFloat, max: CGFloat) = (0.8, 1.0)) {
        self.rotationDuration = duration
        self.scaleRange = scaleRange
    }
}

// Unlock/UnlockViewController.swift
// ZipRide – Animated BLE unlock screen

import UIKit

final class UnlockViewController: UIViewController, UnlockPresentable {

    weak var listener: UnlockPresentableListener?

    private let vehicle: Vehicle

    // MARK: - UI

    private let containerView: UIView = {
        let v = UIView()
        v.backgroundColor   = .systemBackground
        v.layer.cornerRadius = 24
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    private let vehicleIcon: UILabel = {
        let l = UILabel(); l.font = .systemFont(ofSize: 72); l.textAlignment = .center
        return l
    }()
    private let statusLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 20, weight: .semibold)
        l.textAlignment = .center
        l.numberOfLines = 0
        return l
    }()
    private let subtitleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 14)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.numberOfLines = 0
        return l
    }()
    private let activityIndicator = UIActivityIndicatorView(style: .large)

    private lazy var cancelButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.title = "Cancel"
        let btn = UIButton(configuration: config)
        btn.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        return btn
    }()
    private lazy var retryButton: UIButton = {
        var config = UIButton.Configuration.borderedProminent()
        config.title = "Try Again"
        config.baseBackgroundColor = UIColor(named: "ZipGreen") ?? .systemGreen
        let btn = UIButton(configuration: config)
        btn.isHidden = true
        btn.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
        return btn
    }()

    // Pulse rings for scanning animation
    private var pulseLayer: CAShapeLayer?

    // MARK: - Init

    init(vehicle: Vehicle) {
        self.vehicle = vehicle
        super.init(nibName: nil, bundle: nil)
        modalTransitionStyle = .crossDissolve
    }
    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        buildLayout()

        switch vehicle.type {
        case .scooter: vehicleIcon.text = "🛴"
        case .bike:    vehicleIcon.text = "🚲"
        case .ebike:   vehicleIcon.text = "⚡🚲"
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        addPulseAnimation()
    }

    // MARK: - Layout

    private func buildLayout() {
        view.addSubview(containerView)

        let stack = UIStackView(arrangedSubviews: [
            vehicleIcon, statusLabel, subtitleLabel,
            activityIndicator, retryButton, cancelButton
        ])
        stack.axis      = .vertical
        stack.spacing   = 12
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(stack)

        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            stack.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 32),
            stack.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -32),
            stack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
        ])
    }

    // MARK: - UnlockPresentable

    func update(state: BLEState) {
        retryButton.isHidden = true
        switch state {
        case .scanning:
            statusLabel.text  = "Scanning for vehicle…"
            subtitleLabel.text = "Make sure you're near \(vehicle.licencePlate)"
            activityIndicator.startAnimating()

        case .connecting(let name):
            statusLabel.text  = "Connecting to \(name)"
            subtitleLabel.text = "Establishing secure BLE link"
            activityIndicator.startAnimating()

        case .connected:
            statusLabel.text  = "Connected"
            subtitleLabel.text = "Sending unlock command…"

        case .unlocking:
            statusLabel.text  = "Unlocking…"
            subtitleLabel.text = ""

        case .unlocked:
            activityIndicator.stopAnimating()
            statusLabel.text  = "✅ Unlocked!"
            subtitleLabel.text = "Have a safe ride!"
            removePulseAnimation()
            playSuccessHaptic()

        case .failed(let error):
            activityIndicator.stopAnimating()
            statusLabel.text  = "❌ Unlock failed"
            subtitleLabel.text = error.localizedDescription
            retryButton.isHidden = false
            removePulseAnimation()

        case .idle:
            break
        }
    }

    // MARK: - Actions

    @objc private func cancelTapped() { listener?.didTapCancel() }
    @objc private func retryTapped()  { listener?.didTapRetry() }

    // MARK: - Animations

    private func addPulseAnimation() {
        let dimension: CGFloat = 120
        let path = UIBezierPath(ovalIn: CGRect(x: 0, y: 0,
                                               width: dimension, height: dimension))
        let pulse = CAShapeLayer()
        pulse.path        = path.cgPath
        pulse.fillColor   = (UIColor(named: "ZipGreen") ?? UIColor.systemGreen).withAlphaComponent(0.3).cgColor
        pulse.strokeColor = UIColor.clear.cgColor
        pulse.frame       = CGRect(x: (containerView.bounds.width - dimension) / 2,
                                   y: vehicleIcon.frame.minY - 8,
                                   width: dimension, height: dimension)
        containerView.layer.insertSublayer(pulse, below: vehicleIcon.layer)
        pulseLayer = pulse

        let scale = CABasicAnimation(keyPath: "transform.scale")
        scale.fromValue = 1.0
        scale.toValue   = 1.8
        let opacity = CABasicAnimation(keyPath: "opacity")
        opacity.fromValue = 0.4
        opacity.toValue   = 0.0

        let group = CAAnimationGroup()
        group.animations  = [scale, opacity]
        group.duration    = 1.4
        group.repeatCount = .greatestFiniteMagnitude
        group.timingFunction = CAMediaTimingFunction(name: .easeOut)
        pulse.add(group, forKey: "pulse")
    }

    private func removePulseAnimation() {
        pulseLayer?.removeAllAnimations()
        pulseLayer?.removeFromSuperlayer()
        pulseLayer = nil
    }

    private func playSuccessHaptic() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

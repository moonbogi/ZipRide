// ActiveRide/ActiveRideViewController.swift
// ZipRide – Ride-in-progress HUD

import UIKit

final class ActiveRideViewController: UIViewController, ActiveRidePresentable {

    weak var listener: ActiveRidePresentableListener?

    private let vehicle: Vehicle

    // MARK: - UI

    private let timerLabel: UILabel = {
        let l = UILabel()
        l.font = .monospacedDigitSystemFont(ofSize: 56, weight: .bold)
        l.textAlignment = .center
        l.text = "00:00"
        return l
    }()

    private let costLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 28, weight: .semibold)
        l.textAlignment = .center
        l.text = "$1.00"
        return l
    }()

    private let distanceLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 18)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.text = "0 m"
        return l
    }()

    private lazy var endRideButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "End Ride"
        config.baseBackgroundColor = .systemRed
        config.baseForegroundColor = .white
        config.cornerStyle = .capsule
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attr in
            var a = attr; a.font = UIFont.systemFont(ofSize: 20, weight: .bold); return a
        }
        let btn = UIButton(configuration: config)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(endRideTapped), for: .touchUpInside)
        return btn
    }()

    private let vehicleIconLabel: UILabel = {
        let l = UILabel(); l.font = .systemFont(ofSize: 44); l.textAlignment = .center
        return l
    }()

    private let greenDot: UIView = {
        let v = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 12))
        v.backgroundColor = .systemGreen
        v.layer.cornerRadius = 6
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let rideActiveLabel: UILabel = {
        let l = UILabel()
        l.text = "Ride Active"
        l.font = .systemFont(ofSize: 13, weight: .medium)
        l.textColor = .systemGreen
        return l
    }()

    // MARK: - Init

    init(vehicle: Vehicle) {
        self.vehicle = vehicle
        super.init(nibName: nil, bundle: nil)
        modalTransitionStyle = .coverVertical
    }
    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupVehicleIcon()
        buildLayout()
    }

    private func setupVehicleIcon() {
        switch vehicle.type {
        case .scooter: vehicleIconLabel.text = "🛴"
        case .bike:    vehicleIconLabel.text = "🚲"
        case .ebike:   vehicleIconLabel.text = "⚡🚲"
        }
    }

    // MARK: - Layout

    private func buildLayout() {
        // Status row
        let statusRow = UIStackView(arrangedSubviews: [greenDot, rideActiveLabel])
        statusRow.axis = .horizontal; statusRow.spacing = 6; statusRow.alignment = .center

        // Stats row
        let distanceStat = makeStatCard(titleLabel: distanceLabel, subtitle: "Distance")
        let liveIndicator = UIActivityIndicatorView(style: .medium)
        liveIndicator.startAnimating()

        let centerStack = UIStackView(arrangedSubviews: [
            statusRow, vehicleIconLabel, timerLabel, costLabel, distanceStat
        ])
        centerStack.axis      = .vertical
        centerStack.spacing   = 8
        centerStack.alignment = .center
        centerStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(centerStack)
        view.addSubview(endRideButton)

        NSLayoutConstraint.activate([
            centerStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            centerStack.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            centerStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            centerStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            greenDot.widthAnchor.constraint(equalToConstant: 12),
            greenDot.heightAnchor.constraint(equalToConstant: 12),

            endRideButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            endRideButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            endRideButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            endRideButton.heightAnchor.constraint(equalToConstant: 60),
        ])

        // Pulse the green dot
        pulseView(greenDot)
    }

    private func makeStatCard(titleLabel: UILabel, subtitle: String) -> UIView {
        let sub = UILabel()
        sub.text      = subtitle
        sub.font      = .systemFont(ofSize: 12)
        sub.textColor = .secondaryLabel
        sub.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [titleLabel, sub])
        stack.axis      = .vertical
        stack.alignment = .center
        stack.spacing   = 2
        return stack
    }

    private func pulseView(_ view: UIView) {
        UIView.animate(withDuration: 0.8,
                       delay: 0,
                       options: [.autoreverse, .repeat, .curveEaseInOut]) {
            view.alpha = 0.2
        }
    }

    // MARK: - ActiveRidePresentable

    func updateTimer(elapsed: TimeInterval) {
        let mins = Int(elapsed) / 60
        let secs = Int(elapsed) % 60
        timerLabel.text = String(format: "%02d:%02d", mins, secs)
    }

    func updateCost(_ cost: Double) {
        costLabel.text = String(format: "$%.2f", cost)
    }

    func updateDistance(_ meters: Double) {
        if meters >= 1000 {
            distanceLabel.text = String(format: "%.1f km", meters / 1000)
        } else {
            distanceLabel.text = String(format: "%.0f m", meters)
        }
    }

    // MARK: - Actions

    @objc private func endRideTapped() {
        // Confirmation alert
        let alert = UIAlertController(title: "End Ride?",
                                      message: "Are you sure you want to end your ride?",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "End Ride", style: .destructive) { [weak self] _ in
            self?.listener?.didTapEndRide()
        })
        present(alert, animated: true)
    }
}

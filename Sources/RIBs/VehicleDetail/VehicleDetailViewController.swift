// VehicleDetail/VehicleDetailViewController.swift
// ZipRide – UISheetPresentationController bottom-sheet

import UIKit

final class VehicleDetailViewController: UIViewController, VehicleDetailPresentable {

    weak var listener: VehicleDetailPresentableListener?

    private let vehicle: Vehicle

    // MARK: - UI

    private let iconLabel: UILabel = {
        let l = UILabel(); l.font = .systemFont(ofSize: 56); l.textAlignment = .center
        return l
    }()
    private let plateLabel: UILabel = {
        let l = UILabel(); l.font = .systemFont(ofSize: 22, weight: .bold); l.textAlignment = .center
        return l
    }()
    private let typeLabel: UILabel = {
        let l = UILabel(); l.font = .systemFont(ofSize: 15); l.textColor = .secondaryLabel; l.textAlignment = .center
        return l
    }()
    private let statsStack: UIStackView = {
        let s = UIStackView(); s.axis = .horizontal; s.distribution = .fillEqually; s.spacing = 12
        return s
    }()
    private lazy var unlockButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title          = "Unlock · $\(String(format: "%.2f", Vehicle.unlockFee))"
        config.baseBackgroundColor = UIColor(named: "ZipGreen") ?? .systemGreen
        config.baseForegroundColor = .white
        config.cornerStyle    = .capsule
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attr in
            var a = attr; a.font = UIFont.systemFont(ofSize: 18, weight: .bold); return a
        }
        let btn = UIButton(configuration: config)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(unlockTapped), for: .touchUpInside)
        return btn
    }()

    // MARK: - Init

    init(vehicle: Vehicle) {
        self.vehicle = vehicle
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        configure()
        buildLayout()
    }

    private func configure() {
        switch vehicle.type {
        case .scooter: iconLabel.text = "🛴"
        case .bike:    iconLabel.text = "🚲"
        case .ebike:   iconLabel.text = "⚡🚲"
        }
        plateLabel.text = vehicle.licencePlate
        typeLabel.text  = vehicle.type.rawValue.capitalized

        statsStack.addArrangedSubview(makeStatView(value: "\(vehicle.batteryPercent)%",
                                                   label: "Battery",
                                                   systemImage: "battery.75"))
        statsStack.addArrangedSubview(makeStatView(value: String(format: "%.0f km", vehicle.estimatedRangeKm),
                                                   label: "Range",
                                                   systemImage: "map"))
        statsStack.addArrangedSubview(makeStatView(value: "$\(String(format: "%.2f", vehicle.pricePerMinute))/min",
                                                   label: "Rate",
                                                   systemImage: "dollarsign.circle"))
    }

    private func buildLayout() {
        let closeButton = UIButton(type: .system)
        closeButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        closeButton.tintColor = .tertiaryLabel
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeButton)

        let vStack = UIStackView(arrangedSubviews: [iconLabel, plateLabel, typeLabel, statsStack])
        vStack.axis    = .vertical
        vStack.spacing = 8
        vStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(vStack)
        view.addSubview(unlockButton)

        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.topAnchor, constant: 16),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            closeButton.widthAnchor.constraint(equalToConstant: 32),
            closeButton.heightAnchor.constraint(equalToConstant: 32),

            vStack.topAnchor.constraint(equalTo: view.topAnchor, constant: 32),
            vStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            vStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            statsStack.heightAnchor.constraint(equalToConstant: 80),

            unlockButton.topAnchor.constraint(equalTo: vStack.bottomAnchor, constant: 24),
            unlockButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            unlockButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            unlockButton.heightAnchor.constraint(equalToConstant: 56),
        ])
    }

    private func makeStatView(value: String, label: String, systemImage: String) -> UIView {
        let container = UIView()
        container.backgroundColor  = .secondarySystemBackground
        container.layer.cornerRadius = 12

        let icon = UIImageView(image: UIImage(systemName: systemImage))
        icon.tintColor = UIColor(named: "ZipGreen") ?? .systemGreen
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 15, weight: .bold)
        valueLabel.textAlignment = .center
        valueLabel.translatesAutoresizingMaskIntoConstraints = false

        let textLabel = UILabel()
        textLabel.text = label
        textLabel.font = .systemFont(ofSize: 11)
        textLabel.textColor = .secondaryLabel
        textLabel.textAlignment = .center
        textLabel.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [icon, valueLabel, textLabel])
        stack.axis = .vertical; stack.spacing = 2; stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            icon.heightAnchor.constraint(equalToConstant: 20),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -8),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 4),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -4),
        ])
        return container
    }

    // MARK: - Actions

    @objc private func unlockTapped() {
        listener?.didTapUnlock()
    }

    @objc private func closeTapped() {
        listener?.didTapClose()
    }
}

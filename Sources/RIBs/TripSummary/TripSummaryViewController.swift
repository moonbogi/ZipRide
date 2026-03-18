// TripSummary/TripSummaryViewController.swift
// ZipRide – Post-ride summary sheet

import UIKit
import MapKit

final class TripSummaryViewController: UIViewController, TripSummaryPresentable {

    weak var listener: TripSummaryPresentableListener?

    private let trip: Trip

    // MARK: - Init

    init(trip: Trip) {
        self.trip = trip
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        buildLayout()
    }

    // MARK: - Layout

    private func buildLayout() {
        // Header
        let headerLabel = UILabel()
        headerLabel.text = "🎉 Ride Complete"
        headerLabel.font = .systemFont(ofSize: 26, weight: .bold)
        headerLabel.textAlignment = .center

        // Route mini-map
        let mapView = MKMapView()
        mapView.isUserInteractionEnabled = false
        mapView.layer.cornerRadius = 16
        mapView.translatesAutoresizingMaskIntoConstraints = false
        if trip.routeCoordinates.count > 1 {
            let polyline = MKPolyline(coordinates: trip.routeCoordinates,
                                      count: trip.routeCoordinates.count)
            mapView.addOverlay(polyline)
            mapView.setVisibleMapRect(polyline.boundingMapRect,
                                       edgePadding: UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20),
                                       animated: false)
        } else {
            // No GPS yet – show vehicle location
            let region = MKCoordinateRegion(center: trip.vehicle.coordinate,
                                             latitudinalMeters: 400, longitudinalMeters: 400)
            mapView.setRegion(region, animated: false)
        }

        // Stats grid
        let statsGrid = UIStackView()
        statsGrid.axis = .vertical; statsGrid.spacing = 8

        let row1 = makeStatsRow(
            left:  makeStatCell(icon: "⏱", value: trip.formattedDuration, label: "Duration"),
            right: makeStatCell(icon: "📍", value: trip.formattedDistance, label: "Distance")
        )
        let row2 = makeStatsRow(
            left:  makeStatCell(icon: "💰", value: String(format: "$%.2f", trip.totalCost), label: "Total Cost"),
            right: makeStatCell(icon: "🌱", value: String(format: "%.0fg", trip.co2SavedGrams), label: "CO₂ Saved")
        )
        statsGrid.addArrangedSubview(row1)
        statsGrid.addArrangedSubview(row2)

        // Done button
        var config = UIButton.Configuration.filled()
        config.title = "Done"
        config.baseBackgroundColor = UIColor(named: "ZipGreen") ?? .systemGreen
        config.cornerStyle = .capsule
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attr in
            var a = attr; a.font = UIFont.systemFont(ofSize: 18, weight: .bold); return a
        }
        let doneButton = UIButton(configuration: config)
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)

        // Main stack
        let mainStack = UIStackView(arrangedSubviews: [headerLabel, mapView, statsGrid])
        mainStack.axis      = .vertical
        mainStack.spacing   = 16
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainStack)
        view.addSubview(doneButton)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            mapView.heightAnchor.constraint(equalToConstant: 180),

            doneButton.topAnchor.constraint(equalTo: mainStack.bottomAnchor, constant: 24),
            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            doneButton.heightAnchor.constraint(equalToConstant: 56),
        ])
    }

    private func makeStatsRow(left: UIView, right: UIView) -> UIView {
        let row = UIStackView(arrangedSubviews: [left, right])
        row.axis = .horizontal; row.distribution = .fillEqually; row.spacing = 12
        return row
    }

    private func makeStatCell(icon: String, value: String, label: String) -> UIView {
        let container = UIView()
        container.backgroundColor   = .secondarySystemBackground
        container.layer.cornerRadius = 14

        let iconLabel = UILabel(); iconLabel.text = icon; iconLabel.font = .systemFont(ofSize: 28); iconLabel.textAlignment = .center
        let valueLabel = UILabel(); valueLabel.text = value; valueLabel.font = .systemFont(ofSize: 20, weight: .bold); valueLabel.textAlignment = .center
        let subtitleLabel = UILabel(); subtitleLabel.text = label; subtitleLabel.font = .systemFont(ofSize: 12); subtitleLabel.textColor = .secondaryLabel; subtitleLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [iconLabel, valueLabel, subtitleLabel])
        stack.axis    = .vertical; stack.spacing = 2; stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -8),
        ])
        return container
    }

    // MARK: - Actions

    @objc private func doneTapped() {
        listener?.didTapDone()
    }
}

// MARK: - MKMapViewDelegate (route polyline rendering)

extension TripSummaryViewController: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        if let polyline = overlay as? MKPolyline {
            let renderer = MKPolylineRenderer(polyline: polyline)
            renderer.strokeColor = UIColor(named: "ZipGreen") ?? .systemGreen
            renderer.lineWidth   = 4
            return renderer
        }
        return MKOverlayRenderer(overlay: overlay)
    }
}

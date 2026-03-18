// Map/MapViewController.swift
// ZipRide – Full UIKit MapKit screen, no SwiftUI

import UIKit
import MapKit

// MARK: - Custom Annotation

final class VehicleAnnotation: MKPointAnnotation {
    let vehicle: Vehicle
    init(vehicle: Vehicle) {
        self.vehicle = vehicle
        super.init()
        coordinate = vehicle.coordinate
        title = vehicle.licencePlate
    }
}

// MARK: - Custom AnnotationView

final class VehicleAnnotationView: MKAnnotationView {

    static let reuseID = "VehicleAnnotationView"

    private let iconLabel  = UILabel()
    private let badgeLabel = UILabel()

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        buildUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func buildUI() {
        frame = CGRect(x: 0, y: 0, width: 44, height: 52)
        centerOffset = CGPoint(x: 0, y: -26)
        canShowCallout = false

        // Pin background
        let bg = UIView(frame: CGRect(x: 2, y: 2, width: 40, height: 40))
        bg.backgroundColor = UIColor(named: "ZipGreen") ?? .systemGreen
        bg.layer.cornerRadius = 20
        bg.layer.shadowColor  = UIColor.black.cgColor
        bg.layer.shadowOpacity = 0.3
        bg.layer.shadowOffset  = CGSize(width: 0, height: 2)
        addSubview(bg)

        iconLabel.font = .systemFont(ofSize: 22)
        iconLabel.textAlignment = .center
        iconLabel.frame = bg.bounds
        bg.addSubview(iconLabel)

        // Battery badge
        badgeLabel.font = .systemFont(ofSize: 9, weight: .bold)
        badgeLabel.textColor = .white
        badgeLabel.textAlignment = .center
        badgeLabel.backgroundColor = .darkGray
        badgeLabel.layer.cornerRadius = 8
        badgeLabel.layer.masksToBounds = true
        badgeLabel.frame = CGRect(x: 26, y: 0, width: 18, height: 16)
        addSubview(badgeLabel)

        // Pin tail
        let tail = UIView(frame: CGRect(x: 18, y: 40, width: 8, height: 12))
        tail.backgroundColor = UIColor(named: "ZipGreen") ?? .systemGreen
        tail.layer.cornerRadius = 2
        addSubview(tail)
    }

    func configure(with vehicle: Vehicle) {
        switch vehicle.type {
        case .scooter: iconLabel.text = "🛴"
        case .bike:    iconLabel.text = "🚲"
        case .ebike:   iconLabel.text = "⚡🚲"
        }
        badgeLabel.text = "\(vehicle.batteryPercent)%"
        badgeLabel.backgroundColor = batteryColor(vehicle.batteryPercent)
    }

    private func batteryColor(_ percent: Int) -> UIColor {
        switch percent {
        case 60...100: return .systemGreen
        case 30...59:  return .systemOrange
        default:       return .systemRed
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        iconLabel.text  = nil
        badgeLabel.text = nil
    }
}

// MARK: - MapViewController

final class MapViewController: UIViewController {

    // MARK: - RIBs wiring
    weak var listener: MapPresentableListener?

    // MARK: - UI

    private let mapView: MKMapView = {
        let mv = MKMapView()
        mv.showsUserLocation = true
        mv.showsCompass      = true
        mv.translatesAutoresizingMaskIntoConstraints = false
        return mv
    }()

    private lazy var myLocationButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.image = UIImage(systemName: "location.fill")
        config.baseBackgroundColor = .white
        config.baseForegroundColor = .systemBlue
        config.cornerStyle = .capsule
        let btn = UIButton(configuration: config)
        btn.layer.shadowColor   = UIColor.black.cgColor
        btn.layer.shadowOpacity = 0.2
        btn.layer.shadowOffset  = CGSize(width: 0, height: 2)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(myLocationTapped), for: .touchUpInside)
        return btn
    }()

    private lazy var locationDeniedBanner: UIView = makeBanner(
        text: "📍 Enable location for nearby vehicles",
        backgroundColor: .systemOrange
    )

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupLayout()
        mapView.delegate = self
        mapView.register(VehicleAnnotationView.self,
                         forAnnotationViewWithReuseIdentifier: VehicleAnnotationView.reuseID)
    }

    // MARK: - Layout

    private func setupLayout() {
        view.addSubview(mapView)
        view.addSubview(myLocationButton)
        view.addSubview(locationDeniedBanner)
        locationDeniedBanner.isHidden = true

        NSLayoutConstraint.activate([
            mapView.topAnchor.constraint(equalTo: view.topAnchor),
            mapView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mapView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            myLocationButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            myLocationButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            myLocationButton.widthAnchor.constraint(equalToConstant: 48),
            myLocationButton.heightAnchor.constraint(equalToConstant: 48),

            locationDeniedBanner.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            locationDeniedBanner.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            locationDeniedBanner.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
        ])
    }

    private func makeBanner(text: String, backgroundColor: UIColor) -> UIView {
        let container = UIView()
        container.backgroundColor   = backgroundColor
        container.layer.cornerRadius = 12
        container.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text          = text
        label.textColor     = .white
        label.font          = .systemFont(ofSize: 14, weight: .medium)
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14),
        ])
        return container
    }

    // MARK: - Actions

    @objc private func myLocationTapped() {
        listener?.didTapMyLocation()
    }
}

// MARK: - MapPresentable

extension MapViewController: MapPresentable {

    func showVehicles(_ vehicles: [Vehicle]) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            // Remove stale vehicle annotations, keep user location
            let stale = self.mapView.annotations.filter { $0 is VehicleAnnotation }
            self.mapView.removeAnnotations(stale)
            let annotations = vehicles.map { VehicleAnnotation(vehicle: $0) }
            self.mapView.addAnnotations(annotations)
        }
    }

    func centerMap(on coordinate: CLLocationCoordinate2D, animated: Bool) {
        let region = MKCoordinateRegion(center: coordinate,
                                        latitudinalMeters: 800,
                                        longitudinalMeters: 800)
        mapView.setRegion(region, animated: animated)
    }

    func showLocationDeniedBanner() {
        DispatchQueue.main.async { [weak self] in
            self?.locationDeniedBanner.isHidden = false
        }
    }
}

// MARK: - MKMapViewDelegate

extension MapViewController: MKMapViewDelegate {

    func mapView(_ mapView: MKMapView,
                 viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard let vehicleAnnotation = annotation as? VehicleAnnotation else { return nil }

        let view = mapView.dequeueReusableAnnotationView(
            withIdentifier: VehicleAnnotationView.reuseID,
            for: vehicleAnnotation
        ) as? VehicleAnnotationView
        view?.configure(with: vehicleAnnotation.vehicle)
        return view
    }

    func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
        guard let vehicleAnnotation = view.annotation as? VehicleAnnotation else { return }
        mapView.deselectAnnotation(vehicleAnnotation, animated: false)

        // Animate the tap
        UIView.animate(withDuration: 0.1, animations: { view.transform = CGAffineTransform(scaleX: 1.2, y: 1.2) }) { _ in
            UIView.animate(withDuration: 0.1) { view.transform = .identity }
        }
        listener?.didSelectVehicle(vehicleAnnotation.vehicle)
    }
}

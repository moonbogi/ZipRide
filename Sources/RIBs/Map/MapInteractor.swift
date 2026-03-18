// Map/MapInteractor.swift
// ZipRide

import CoreLocation
import Combine
import Foundation

// MARK: - Routing protocol (what Map needs from its Router)

protocol MapRouting: Routing {
    func presentVehicleDetail(vehicle: Vehicle)
    func dismissVehicleDetail()
    func routeToUnlock(vehicle: Vehicle)
    func routeToActiveRide(vehicle: Vehicle)
    func routeToTripSummary(trip: Trip)
    func dismissActiveChild()
}

// MARK: - Presentable protocol (what Interactor tells the VC)

protocol MapPresentable: AnyObject {
    var listener: MapPresentableListener? { get set }
    func showVehicles(_ vehicles: [Vehicle])
    func centerMap(on coordinate: CLLocationCoordinate2D, animated: Bool)
    func showLocationDeniedBanner()
}

protocol MapPresentableListener: AnyObject {
    func didSelectVehicle(_ vehicle: Vehicle)
    func didTapMyLocation()
}

// MARK: - Interactor

final class MapInteractor: PresentableInteractor<MapPresentable>,
                           MapPresentableListener {

    weak var router: MapRouting?
    weak var listener: MapListener?

    private let locationService: LocationServiceProtocol
    let rideService: RideServiceProtocol

    init(presenter: MapPresentable,
         locationService: LocationServiceProtocol,
         rideService: RideServiceProtocol) {
        self.locationService = locationService
        self.rideService     = rideService
        super.init(presenter: presenter)
        presenter.listener = self
    }

    // MARK: - Lifecycle

    override func didBecomeActive() {
        super.didBecomeActive()
        requestLocationAndLoadVehicles()
        observeRideState()
    }

    // MARK: - Private

    private func requestLocationAndLoadVehicles() {
        locationService.requestAuthorization()

        locationService
            .authorizationPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                switch status {
                case .authorizedWhenInUse, .authorizedAlways:
                    self?.locationService.startUpdating()
                case .denied, .restricted:
                    self?.presenter.showLocationDeniedBanner()
                    // Fall back to San Francisco as default center
                    let sf = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
                    self?.loadMockVehicles(around: sf)
                default:
                    break
                }
            }
            .store(in: &cancellables)

        // Center on first real fix
        locationService
            .locationPublisher
            .first()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] location in
                self?.presenter.centerMap(on: location.coordinate, animated: true)
                self?.loadMockVehicles(around: location.coordinate)
            }
            .store(in: &cancellables)
    }

    private func loadMockVehicles(around center: CLLocationCoordinate2D) {
        let fleet = Vehicle.mockFleet(around: center)
        presenter.showVehicles(fleet)
    }

    private func observeRideState() {
        rideService
            .statePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                switch state {
                case .unlocking(let vehicle):
                    self.router?.routeToUnlock(vehicle: vehicle)
                case .active(let trip):
                    // UnlockRIB -> activeRide transition
                    self.router?.routeToActiveRide(vehicle: trip.vehicle)
                case .completed(let trip):
                    self.router?.routeToTripSummary(trip: trip)
                default:
                    break
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - MapPresentableListener

    func didSelectVehicle(_ vehicle: Vehicle) {
        rideService.selectVehicle(vehicle)
        router?.presentVehicleDetail(vehicle: vehicle)
    }

    func didTapMyLocation() {
        guard let location = locationService.latestLocation else { return }
        presenter.centerMap(on: location.coordinate, animated: true)
    }
}

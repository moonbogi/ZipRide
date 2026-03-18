// RideService.swift
// ZipRide – Single source of truth for active ride state

import Combine
import CoreLocation
import Foundation

protocol RideServiceProtocol: AnyObject {
    var statePublisher: AnyPublisher<RideState, Never> { get }
    var currentState: RideState { get }
    func selectVehicle(_ vehicle: Vehicle)
    func startRide(vehicle: Vehicle)
    func appendRoutePoint(_ coordinate: CLLocationCoordinate2D)
    func endRide() -> Trip?
    func reset()
}

final class RideService: RideServiceProtocol {

    static let shared = RideService()

    // MARK: - Publishers

    private let stateSubject: CurrentValueSubject<RideState, Never>

    var statePublisher: AnyPublisher<RideState, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    var currentState: RideState { stateSubject.value }

    // MARK: - Private

    private var activeTrip: Trip?
    private var locationCancellable: AnyCancellable?

    private init() {
        stateSubject = CurrentValueSubject(.idle)
    }

    // MARK: - API

    func selectVehicle(_ vehicle: Vehicle) {
        stateSubject.send(.vehicleSelected(vehicle))
    }

    func startRide(vehicle: Vehicle) {
        let trip = Trip(
            id: UUID().uuidString,
            vehicle: vehicle,
            startTime: Date(),
            endTime: nil,
            routeCoordinates: []
        )
        activeTrip = trip
        stateSubject.send(.active(trip))

        // Auto-track location
        locationCancellable = LocationService.shared
            .locationPublisher
            .sink { [weak self] location in
                self?.appendRoutePoint(location.coordinate)
            }
    }

    func appendRoutePoint(_ coordinate: CLLocationCoordinate2D) {
        guard var trip = activeTrip else { return }
        trip.routeCoordinates.append(coordinate)
        activeTrip = trip
        stateSubject.send(.active(trip))
    }

    @discardableResult
    func endRide() -> Trip? {
        guard var trip = activeTrip else { return nil }
        locationCancellable?.cancel()
        trip.endTime = Date()
        activeTrip = trip
        stateSubject.send(.completed(trip))
        return trip
    }

    func reset() {
        locationCancellable?.cancel()
        activeTrip = nil
        stateSubject.send(.idle)
    }
}

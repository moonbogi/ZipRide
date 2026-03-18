// Map/MapBuilder.swift
// ZipRide

import UIKit

// MARK: - Dependency

protocol MapDependency: AnyObject {
    var locationService: LocationServiceProtocol { get }
    var rideService: RideServiceProtocol { get }
    var bleService: BLEService { get }
}

// MARK: - Component

final class MapComponent: Component<MapDependency>,
                          VehicleDetailDependency,
                          UnlockDependency,
                          ActiveRideDependency,
                          TripSummaryDependency {
    var rideService: RideServiceProtocol { dependency.rideService }
    var bleService:  BLEService          { dependency.bleService }
}

// MARK: - Listener (what Map can tell its parent)

protocol MapListener: AnyObject {
    // Root has nothing to receive currently; reserved for future
}

// MARK: - Buildable

protocol MapBuildable: Buildable {
    func build(withListener listener: MapListener) -> Routing
}

final class MapBuilder: Component<MapDependency>, MapBuildable {

    func build(withListener listener: MapListener) -> Routing {
        let component  = MapComponent(dependency: dependency)
        let viewController = MapViewController()
        let interactor = MapInteractor(presenter: viewController,
                                       locationService: dependency.locationService,
                                       rideService: dependency.rideService)
        interactor.listener = listener

        let router = MapRouter(
            interactor: interactor,
            viewController: viewController,
            vehicleDetailBuilder: VehicleDetailBuilder(dependency: component),
            unlockBuilder: UnlockBuilder(dependency: component),
            activeRideBuilder: ActiveRideBuilder(dependency: component),
            tripSummaryBuilder: TripSummaryBuilder(dependency: component)
        )
        interactor.router = router
        return router
    }
}

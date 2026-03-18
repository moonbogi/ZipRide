// ActiveRide/ActiveRideBuilder.swift
// ZipRide

protocol ActiveRideDependency: AnyObject {
    var rideService: RideServiceProtocol { get }
}

protocol ActiveRideListener: AnyObject {
    func activeRideDidEnd(trip: Trip)
}

protocol ActiveRideBuildable: Buildable {
    func build(withListener listener: ActiveRideListener, vehicle: Vehicle) -> Routing
}

final class ActiveRideBuilder: Component<ActiveRideDependency>, ActiveRideBuildable {
    func build(withListener listener: ActiveRideListener, vehicle: Vehicle) -> Routing {
        let vc         = ActiveRideViewController(vehicle: vehicle)
        let interactor = ActiveRideInteractor(presenter: vc,
                                              vehicle: vehicle,
                                              rideService: dependency.rideService)
        interactor.listener = listener
        let router = ActiveRideRouter(interactable: interactor, viewController: vc)
        interactor.router = router
        return router
    }
}

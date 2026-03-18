// TripSummary/TripSummaryBuilder.swift
// ZipRide

protocol TripSummaryDependency: AnyObject {
    var rideService: RideServiceProtocol { get }
}

protocol TripSummaryListener: AnyObject {
    func tripSummaryDidDismiss()
}

protocol TripSummaryBuildable: Buildable {
    func build(withListener listener: TripSummaryListener, trip: Trip) -> Routing
}

final class TripSummaryBuilder: Component<TripSummaryDependency>, TripSummaryBuildable {
    func build(withListener listener: TripSummaryListener, trip: Trip) -> Routing {
        let vc         = TripSummaryViewController(trip: trip)
        let interactor = TripSummaryInteractor(presenter: vc,
                                               trip: trip,
                                               rideService: dependency.rideService)
        interactor.listener = listener
        let router = TripSummaryRouter(interactable: interactor, viewController: vc)
        interactor.router = router
        return router
    }
}

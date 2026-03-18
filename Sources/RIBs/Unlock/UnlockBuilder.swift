// Unlock/UnlockBuilder.swift
// ZipRide

protocol UnlockDependency: AnyObject {
    var rideService: RideServiceProtocol { get }
    var bleService:  BLEService          { get }
}

protocol UnlockListener: AnyObject {
    func unlockDidSucceed(vehicle: Vehicle)
    func unlockDidCancel()
}

protocol UnlockBuildable: Buildable {
    func build(withListener listener: UnlockListener, vehicle: Vehicle) -> Routing
}

final class UnlockBuilder: Component<UnlockDependency>, UnlockBuildable {
    func build(withListener listener: UnlockListener, vehicle: Vehicle) -> Routing {
        let vc         = UnlockViewController(vehicle: vehicle)
        let interactor = UnlockInteractor(presenter: vc,
                                          vehicle: vehicle,
                                          bleService: dependency.bleService,
                                          rideService: dependency.rideService)
        interactor.listener = listener
        let router = UnlockRouter(interactable: interactor, viewController: vc)
        interactor.router = router
        return router
    }
}

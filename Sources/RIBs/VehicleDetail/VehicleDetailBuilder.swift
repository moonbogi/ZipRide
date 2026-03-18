// VehicleDetail/VehicleDetailBuilder.swift
// ZipRide

protocol VehicleDetailDependency: AnyObject {
    var rideService: RideServiceProtocol { get }
}

final class VehicleDetailComponent: Component<VehicleDetailDependency> {}

protocol VehicleDetailListener: AnyObject {
    func vehicleDetailDidDismiss()
    func vehicleDetailDidRequestUnlock(vehicle: Vehicle)
}

protocol VehicleDetailBuildable: Buildable {
    func build(withListener listener: VehicleDetailListener, vehicle: Vehicle) -> Routing
}

final class VehicleDetailBuilder: Component<VehicleDetailDependency>, VehicleDetailBuildable {
    func build(withListener listener: VehicleDetailListener, vehicle: Vehicle) -> Routing {
        let vc         = VehicleDetailViewController(vehicle: vehicle)
        let interactor = VehicleDetailInteractor(presenter: vc,
                                                 vehicle: vehicle,
                                                 rideService: dependency.rideService)
        interactor.listener = listener
        let router = VehicleDetailRouter(interactable: interactor, viewController: vc)
        interactor.router = router
        return router
    }
}

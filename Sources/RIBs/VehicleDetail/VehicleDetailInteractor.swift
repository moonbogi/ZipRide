// VehicleDetail/VehicleDetailInteractor.swift
// ZipRide

import Foundation

protocol VehicleDetailRouting: Routing {}

protocol VehicleDetailPresentable: AnyObject {
    var listener: VehicleDetailPresentableListener? { get set }
}

protocol VehicleDetailPresentableListener: AnyObject {
    func didTapUnlock()
    func didTapClose()
}

final class VehicleDetailInteractor: PresentableInteractor<VehicleDetailPresentable>,
                                      VehicleDetailPresentableListener {

    weak var router:    VehicleDetailRouting?
    weak var listener:  VehicleDetailListener?

    private let vehicle:     Vehicle
    private let rideService: RideServiceProtocol

    init(presenter: VehicleDetailPresentable,
         vehicle: Vehicle,
         rideService: RideServiceProtocol) {
        self.vehicle     = vehicle
        self.rideService = rideService
        super.init(presenter: presenter)
        presenter.listener = self
    }

    // MARK: - VehicleDetailPresentableListener

    func didTapUnlock() {
        rideService.selectVehicle(vehicle)
        listener?.vehicleDetailDidRequestUnlock(vehicle: vehicle)
    }

    func didTapClose() {
        listener?.vehicleDetailDidDismiss()
    }
}

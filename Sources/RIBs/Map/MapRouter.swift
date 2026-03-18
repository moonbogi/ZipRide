// Map/MapRouter.swift
// ZipRide

import UIKit

final class MapRouter: ViewableRouter<MapInteractor, MapViewController>, MapRouting {

    private let vehicleDetailBuilder: VehicleDetailBuildable
    private let unlockBuilder: UnlockBuildable
    private let activeRideBuilder: ActiveRideBuildable
    private let tripSummaryBuilder: TripSummaryBuildable

    private var vehicleDetailRouter: Routing?
    private var unlockRouter: Routing?
    private var activeRideRouter: Routing?
    private var tripSummaryRouter: Routing?

    init(interactor: MapInteractor,
         viewController: MapViewController,
         vehicleDetailBuilder: VehicleDetailBuildable,
         unlockBuilder: UnlockBuildable,
         activeRideBuilder: ActiveRideBuildable,
         tripSummaryBuilder: TripSummaryBuildable) {
        self.vehicleDetailBuilder = vehicleDetailBuilder
        self.unlockBuilder        = unlockBuilder
        self.activeRideBuilder    = activeRideBuilder
        self.tripSummaryBuilder   = tripSummaryBuilder
        super.init(interactable: interactor, viewController: viewController)
    }

    // A typed reference to avoid repeated unsafe casts throughout
    private var mapInteractor: MapInteractor { interactable as! MapInteractor }

    // MARK: - MapRouting

    func presentVehicleDetail(vehicle: Vehicle) {
        guard vehicleDetailRouter == nil else { return }
        let router = vehicleDetailBuilder.build(withListener: mapInteractor, vehicle: vehicle)
        vehicleDetailRouter = router
        attachChild(router)

        if let vc = (router as? ViewableRouter<VehicleDetailInteractor, VehicleDetailViewController>) {
            let sheet = vc.viewController.uiviewController
            sheet.modalPresentationStyle = .pageSheet
            if let sheetPres = sheet.sheetPresentationController {
                sheetPres.detents = [.medium(), .large()]
                sheetPres.prefersGrabberVisible = true
            }
            viewController.present(sheet, animated: true)
        }
    }

    func dismissVehicleDetail() {
        defer { vehicleDetailRouter = nil }
        guard let router = vehicleDetailRouter else { return }
        detachChild(router)
        viewController.dismiss(animated: true)
    }

    func routeToUnlock(vehicle: Vehicle) {
        dismissVehicleDetail()
        guard unlockRouter == nil else { return }
        let router = unlockBuilder.build(withListener: mapInteractor, vehicle: vehicle)
        unlockRouter = router
        attachChild(router)

        if let vc = (router as? ViewableRouter<UnlockInteractor, UnlockViewController>) {
            let unlockVC = vc.viewController.uiviewController
            unlockVC.modalPresentationStyle = .overFullScreen
            viewController.present(unlockVC, animated: true)
        }
    }

    func routeToActiveRide(vehicle: Vehicle) {
        guard let router = unlockRouter else { return }
        detachChild(router)
        unlockRouter = nil
        viewController.dismiss(animated: true) { [weak self] in
            guard let self, self.activeRideRouter == nil else { return }
            let arRouter = self.activeRideBuilder.build(withListener: self.mapInteractor, vehicle: vehicle)
            self.activeRideRouter = arRouter
            self.attachChild(arRouter)
            if let vc = (arRouter as? ViewableRouter<ActiveRideInteractor, ActiveRideViewController>) {
                let arVC = vc.viewController.uiviewController
                arVC.modalPresentationStyle = .overFullScreen
                self.viewController.present(arVC, animated: true)
            }
        }
    }

    func routeToTripSummary(trip: Trip) {
        dismissActiveChild()
        guard tripSummaryRouter == nil else { return }
        let router = tripSummaryBuilder.build(withListener: mapInteractor, trip: trip)
        tripSummaryRouter = router
        attachChild(router)

        if let vc = (router as? ViewableRouter<TripSummaryInteractor, TripSummaryViewController>) {
            let summaryVC = vc.viewController.uiviewController
            summaryVC.modalPresentationStyle = .pageSheet
            viewController.present(summaryVC, animated: true)
        }
    }

    func dismissActiveChild() {
        [activeRideRouter, unlockRouter].compactMap { $0 }.forEach { detachChild($0) }
        activeRideRouter = nil
        unlockRouter = nil
        viewController.dismiss(animated: true)
    }
}

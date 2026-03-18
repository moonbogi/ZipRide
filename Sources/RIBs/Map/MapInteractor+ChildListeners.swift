// Map/MapInteractor+ChildListeners.swift
// ZipRide – MapInteractor conformances for all child RIB callbacks

import Foundation

// MARK: - VehicleDetailListener

extension MapInteractor: VehicleDetailListener {
    func vehicleDetailDidDismiss() {
        router?.dismissVehicleDetail()
    }
    func vehicleDetailDidRequestUnlock(vehicle: Vehicle) {
        rideService.selectVehicle(vehicle)
        // State observer in didBecomeActive() will pick up .unlocking and route
        router?.dismissVehicleDetail()
        router?.routeToUnlock(vehicle: vehicle)
    }
}

// MARK: - UnlockListener

extension MapInteractor: UnlockListener {
    func unlockDidSucceed(vehicle: Vehicle) {
        // RideService.startRide() is called by UnlockInteractor;
        // rideState transitions to .active, which triggers routeToActiveRide
    }
    func unlockDidCancel() {
        rideService.reset()
        router?.dismissActiveChild()
    }
}

// MARK: - ActiveRideListener

extension MapInteractor: ActiveRideListener {
    func activeRideDidEnd(trip: Trip) {
        // RideService already transitioned to .completed;
        // rideState observer in didBecomeActive triggers routeToTripSummary
    }
}

// MARK: - TripSummaryListener

extension MapInteractor: TripSummaryListener {
    func tripSummaryDidDismiss() {
        router?.dismissActiveChild()
    }
}

// MARK: - RootInteractor listener conformance

extension RootInteractor: MapListener {}

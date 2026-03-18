// Unlock/UnlockInteractor.swift
// ZipRide – Drives the BLE unlock state machine

import Combine
import Foundation

protocol UnlockRouting: Routing {}

protocol UnlockPresentable: AnyObject {
    var listener: UnlockPresentableListener? { get set }
    func update(state: BLEState)
}

protocol UnlockPresentableListener: AnyObject {
    func didTapCancel()
    func didTapRetry()
}

final class UnlockInteractor: PresentableInteractor<UnlockPresentable>,
                               UnlockPresentableListener {

    weak var router:   UnlockRouting?
    weak var listener: UnlockListener?

    private let vehicle:     Vehicle
    private let bleService:  BLEService
    private let rideService: RideServiceProtocol

    init(presenter: UnlockPresentable,
         vehicle: Vehicle,
         bleService: BLEService,
         rideService: RideServiceProtocol) {
        self.vehicle     = vehicle
        self.bleService  = bleService
        self.rideService = rideService
        super.init(presenter: presenter)
        presenter.listener = self
    }

    override func didBecomeActive() {
        super.didBecomeActive()
        observeBLEState()
        bleService.unlock(vehicle: vehicle)
    }

    override func willResignActive() {
        super.willResignActive()
        bleService.disconnect()
    }

    // MARK: - Private

    private func observeBLEState() {
        bleService.statePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                self.presenter.update(state: state)
                if case .unlocked = state {
                    // Give UI a moment to show success animation
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        self.rideService.startRide(vehicle: self.vehicle)
                        self.listener?.unlockDidSucceed(vehicle: self.vehicle)
                    }
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - UnlockPresentableListener

    func didTapCancel() {
        bleService.disconnect()
        listener?.unlockDidCancel()
    }

    func didTapRetry() {
        bleService.unlock(vehicle: vehicle)
    }
}

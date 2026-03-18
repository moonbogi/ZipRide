// ActiveRide/ActiveRideInteractor.swift
// ZipRide

import Combine
import Foundation

protocol ActiveRideRouting: Routing {}

protocol ActiveRidePresentable: AnyObject {
    var listener: ActiveRidePresentableListener? { get set }
    func updateTimer(elapsed: TimeInterval)
    func updateCost(_ cost: Double)
    func updateDistance(_ meters: Double)
}

protocol ActiveRidePresentableListener: AnyObject {
    func didTapEndRide()
}

final class ActiveRideInteractor: PresentableInteractor<ActiveRidePresentable>,
                                   ActiveRidePresentableListener {

    weak var router:   ActiveRideRouting?
    weak var listener: ActiveRideListener?

    private let vehicle:     Vehicle
    private let rideService: RideServiceProtocol
    private var timerCancellable: AnyCancellable?
    private var elapsedSeconds: TimeInterval = 0

    init(presenter: ActiveRidePresentable,
         vehicle: Vehicle,
         rideService: RideServiceProtocol) {
        self.vehicle     = vehicle
        self.rideService = rideService
        super.init(presenter: presenter)
        presenter.listener = self
    }

    override func didBecomeActive() {
        super.didBecomeActive()
        startTimer()
        observeRideDistance()
    }

    override func willResignActive() {
        super.willResignActive()
        timerCancellable?.cancel()
    }

    // MARK: - Private

    private func startTimer() {
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                self.elapsedSeconds += 1
                let cost = Vehicle.unlockFee + (self.elapsedSeconds / 60 * self.vehicle.pricePerMinute)
                self.presenter.updateTimer(elapsed: self.elapsedSeconds)
                self.presenter.updateCost(cost)
            }
    }

    private func observeRideDistance() {
        rideService.statePublisher
            .compactMap { state -> Trip? in
                if case .active(let trip) = state { return trip }
                return nil
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] trip in
                self?.presenter.updateDistance(trip.distanceMeters)
            }
            .store(in: &cancellables)
    }

    // MARK: - ActiveRidePresentableListener

    func didTapEndRide() {
        timerCancellable?.cancel()
        if let trip = rideService.endRide() {
            listener?.activeRideDidEnd(trip: trip)
        }
    }
}

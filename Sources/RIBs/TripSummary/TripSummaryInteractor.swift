// TripSummary/TripSummaryInteractor.swift
// ZipRide

protocol TripSummaryRouting: Routing {}

protocol TripSummaryPresentable: AnyObject {
    var listener: TripSummaryPresentableListener? { get set }
}

protocol TripSummaryPresentableListener: AnyObject {
    func didTapDone()
}

final class TripSummaryInteractor: PresentableInteractor<TripSummaryPresentable>,
                                    TripSummaryPresentableListener {

    weak var router:   TripSummaryRouting?
    weak var listener: TripSummaryListener?

    private let trip:        Trip
    private let rideService: RideServiceProtocol

    init(presenter: TripSummaryPresentable,
         trip: Trip,
         rideService: RideServiceProtocol) {
        self.trip        = trip
        self.rideService = rideService
        super.init(presenter: presenter)
        presenter.listener = self
    }

    // MARK: - TripSummaryPresentableListener

    func didTapDone() {
        rideService.reset()
        listener?.tripSummaryDidDismiss()
    }
}

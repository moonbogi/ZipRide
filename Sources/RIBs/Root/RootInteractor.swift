// Root/RootInteractor.swift
// ZipRide

import Foundation

protocol RootRouting: Routing {
    func routeToMap()
}

final class RootInteractor: Interactor, RootURLHandler {

    weak var router: RootRouting?

    override func didBecomeActive() {
        super.didBecomeActive()
        router?.routeToMap()
    }

    // MARK: - RootURLHandler

    /// Handle deep links, e.g. zipride://unlock?id=V001
    func handle(url: URL) -> Bool {
        guard url.scheme == "zipride" else { return false }
        // Future: parse path and forward to child RIBs
        return true
    }
}

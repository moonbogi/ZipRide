// Root/RootBuilder.swift
// ZipRide – Root RIB (no VC; entry point that bootstraps the tree)

import UIKit

// MARK: - Dependency

protocol RootDependency: EmptyDependency {}

// MARK: - Component (DI container for Root scope)

final class RootComponent: BootstrapComponent, RootDependency,
                           MapDependency {
    // Services are singletons here; in larger apps they'd be injected
    let locationService: LocationServiceProtocol = LocationService.shared
    let rideService: RideServiceProtocol = RideService.shared
    let bleService: BLEService = BLEService.shared
}

// MARK: - Builder

protocol RootBuildable: Buildable {
    func build() -> (launchRouter: Routing, urlHandler: RootURLHandler)
}

final class RootBuilder: RootBuildable {

    func build() -> (launchRouter: Routing, urlHandler: RootURLHandler) {
        let component   = RootComponent()
        let interactor  = RootInteractor()
        let router      = RootRouter(interactor: interactor,
                                     mapBuilder: MapBuilder(dependency: component))
        interactor.router = router
        return (router, interactor)
    }
}

// Deep-link / URL handling surface exposed to AppDelegate
protocol RootURLHandler: AnyObject {
    func handle(url: URL) -> Bool
}

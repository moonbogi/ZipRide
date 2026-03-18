// SceneDelegate.swift
// ZipRide – Bootstraps the RIBs tree

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    // Hold the root router strongly so it isn't deallocated
    private var launchRouter: Routing?
    private var urlHandler:   RootURLHandler?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let win = UIWindow(windowScene: windowScene)
        self.window = win

        // Bootstrap RIBs tree ------------------------------------------------
        let builder = RootBuilder()
        let (router, handler) = builder.build()
        launchRouter = router
        urlHandler   = handler

        // Give the root router access to the window so it can set rootViewController
        (router as? RootRouter)?.window = win

        router.load()   // fires RootInteractor.didBecomeActive → routeToMap()
        // --------------------------------------------------------------------
    }

    // MARK: - Deep links

    func scene(_ scene: UIScene,
               openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else { return }
        _ = urlHandler?.handle(url: url)
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        LocationService.shared.startUpdating()
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Keep location running in background for ride tracking
    }
}

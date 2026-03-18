// Root/RootRouter.swift
// ZipRide

import UIKit

final class RootRouter: Router<RootInteractor>, RootRouting {

    private let mapBuilder: MapBuildable
    private var mapRouter: ViewableRouter<MapInteractor, MapViewController>?

    // The window is set by SceneDelegate after build
    var window: UIWindow?

    init(interactor: RootInteractor, mapBuilder: MapBuildable) {
        self.mapBuilder = mapBuilder
        super.init(interactable: interactor)
    }

    override func didLoad() {
        super.didLoad()
        routeToMap()
    }

    // MARK: - RootRouting

    func routeToMap() {
        guard mapRouter == nil else { return }
        let router = mapBuilder.build(withListener: interactable as! RootInteractor)
        let typedRouter = router as? ViewableRouter<MapInteractor, MapViewController>
        mapRouter = typedRouter
        attachChild(router)

        guard let rootVC = typedRouter?.viewController.uiviewController else { return }
        let nav = UINavigationController(rootViewController: rootVC)
        nav.setNavigationBarHidden(true, animated: false)
        window?.rootViewController = nav
        window?.makeKeyAndVisible()
    }
}

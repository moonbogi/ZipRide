// RIBsCore.swift
// ZipRide – Local simulation of Uber's RIBs framework
// In production, add via SPM: https://github.com/uber/RIBs-iOS

import UIKit
import Combine

// ---------------------------------------------------------------------------
// MARK: - Protocols
// ---------------------------------------------------------------------------

/// Anything that can be interacted with (start/stop lifecycle)
protocol Interactable: AnyObject {
    var isActive: Bool { get }
    func activate()
    func deactivate()
}

/// A unit of navigation that owns child routers
protocol Routing: AnyObject {
    var interactable: Interactable { get }
    var children: [Routing] { get }
    func load()
    func attachChild(_ child: Routing)
    func detachChild(_ child: Routing)
}

/// A VC wrapper that RIBs routers can operate on without importing UIKit everywhere
protocol ViewControllable: AnyObject {
    var uiviewController: UIViewController { get }
}

extension UIViewController: ViewControllable {
    var uiviewController: UIViewController { self }
}

/// Bridges Interactor ↔ ViewController
protocol Presentable: AnyObject {
    var listener: AnyObject? { get set }
}

// ---------------------------------------------------------------------------
// MARK: - Interactor Base
// ---------------------------------------------------------------------------

class Interactor: Interactable {

    private(set) var isActive: Bool = false
    var cancellables = Set<AnyCancellable>()

    func activate() {
        guard !isActive else { return }
        isActive = true
        didBecomeActive()
    }

    func deactivate() {
        guard isActive else { return }
        isActive = false
        cancellables.removeAll()
        willResignActive()
    }

    /// Override to set up Combine subscriptions, timers, etc.
    func didBecomeActive() {}

    /// Override to tear down any remaining work.
    func willResignActive() {}
}

// ---------------------------------------------------------------------------
// MARK: - PresentableInteractor (Interactor with a ViewController)
// ---------------------------------------------------------------------------

class PresentableInteractor<PresenterType>: Interactor {

    let presenter: PresenterType

    init(presenter: PresenterType) {
        self.presenter = presenter
        super.init()
        // Wire listener if presenter is Presentable
        if var p = presenter as? (any Presentable) { p.listener = self }
    }
}

// ---------------------------------------------------------------------------
// MARK: - Router Base
// ---------------------------------------------------------------------------

class Router<InteractableType: Interactable>: Routing {

    let interactable: Interactable
    private(set) var children: [Routing] = []

    init(interactable: InteractableType) {
        self.interactable = interactable
    }

    func load() {
        interactable.activate()
        didLoad()
    }

    /// Override to perform initial routing after load.
    func didLoad() {}

    func attachChild(_ child: Routing) {
        guard !children.contains(where: { $0 === child }) else { return }
        children.append(child)
        child.load()
    }

    func detachChild(_ child: Routing) {
        child.interactable.deactivate()
        children.removeAll { $0 === child }
    }
}

// ---------------------------------------------------------------------------
// MARK: - ViewableRouter Base  (Router that owns a ViewController)
// ---------------------------------------------------------------------------

class ViewableRouter<InteractableType: Interactable,
                     ViewControllerType: ViewControllable>: Router<InteractableType> {

    let viewController: ViewControllerType

    init(interactable: InteractableType, viewController: ViewControllerType) {
        self.viewController = viewController
        super.init(interactable: interactable)
    }
}

// ---------------------------------------------------------------------------
// MARK: - Builder Protocol
// ---------------------------------------------------------------------------

protocol Buildable: AnyObject {}

/// Every RIB provides a Component (DI container) + Builder.
/// Component holds shared dependencies and creates child components.
class Component<DependencyType> {
    let dependency: DependencyType
    init(dependency: DependencyType) {
        self.dependency = dependency
    }
}

/// Top-level component with no parent dependencies
class BootstrapComponent: Component<EmptyDependency> {
    init() { super.init(dependency: EmptyDependencyImpl()) }
}

protocol EmptyDependency {}
private struct EmptyDependencyImpl: EmptyDependency {}

# ZipRide

A micro-mobility companion app built with **Swift + UIKit + RIBs**, designed as a portfolio project showcasing iOS engineering skills relevant to companies like Lime, Bird, Spin, and other scooter/e-bike platforms.

---

## Features

| Screen | Description |
|---|---|
| **Live Map** | MapKit map with custom `MKAnnotationView` pins for scooters, bikes, and e-bikes. Clusters auto-update when new vehicles are loaded. |
| **Vehicle Detail** | `UISheetPresentationController` bottom-sheet with battery %, estimated range, and per-minute pricing. |
| **BLE Unlock** | Simulated CoreBluetooth unlock flow: scan → connect → discover services → write unlock command → notify status. Pulse `CALayer` animation during scan. |
| **Active Ride** | Full-screen HUD with live timer, running cost, and GPS distance. Confirmation alert before ending. |
| **Trip Summary** | Post-ride sheet with a route polyline rendered on an `MKMapView`, duration, total cost, and CO₂ saved estimate. |

---

## Architecture — RIBs

The app is structured using Uber's **RIBs** (Router · Interactor · Builder) pattern.

```
SceneDelegate
    └── RootRouter          (no ViewController — pure coordinator)
            └── MapRouter
                    ├── VehicleDetailRouter   (sheet)
                    ├── UnlockRouter          (full-screen overlay)
                    ├── ActiveRideRouter      (full-screen)
                    └── TripSummaryRouter     (sheet)
```

Each RIB consists of four files:

| File | Responsibility |
|---|---|
| `Builder` | Dependency injection — creates Component, wires Interactor ↔ ViewController, returns Router |
| `Interactor` | Business logic, Combine subscriptions, communicates up via `listener`, down via `presenter` |
| `Router` | Navigation — attaches/detaches child RIBs, triggers UIKit presentations |
| `ViewController` | Pure UI — no business logic, fires events via `listener` |

> **No storyboards.** All views are built programmatically with Auto Layout.

---

## Tech Stack

- **Language:** Swift 5.9
- **UI:** UIKit (programmatic, no SwiftUI, no storyboards)
- **Architecture:** RIBs ([uber/RIBs-iOS](https://github.com/uber/RIBs-iOS))
- **Reactive:** Combine (`AnyPublisher`, `CurrentValueSubject`, `PassthroughSubject`)
- **Maps:** MapKit (`MKMapView`, `MKAnnotationView`, `MKPolyline`)
- **Bluetooth:** CoreBluetooth (`CBCentralManager`, `CBPeripheral`)
- **Location:** CoreLocation + background mode
- **Min iOS:** 16.0

---

## Project Structure

```
ZipRide/
├── ZipRide.xcodeproj
├── project.yml                  ← XcodeGen spec (re-generate with `xcodegen`)
├── Package.swift                ← SPM reference (RIBs-iOS dependency)
├── ZipRide/
│   ├── Info.plist               ← Permissions, scene manifest, URL scheme
│   ├── ZipRide.entitlements
│   └── Assets.xcassets/
│       └── ZipGreen.colorset    ← Brand colour (#00D140)
└── Sources/
    ├── App/
    │   ├── AppDelegate.swift
    │   └── SceneDelegate.swift  ← Bootstraps the RIBs tree
    ├── Models/
    │   ├── Vehicle.swift        ← VehicleType, mock fleet generator
    │   └── Trip.swift           ← Trip stats, RideState enum
    ├── Services/
    │   ├── LocationService.swift
    │   ├── BLEService.swift
    │   └── RideService.swift    ← Single source of truth for RideState
    └── RIBs/
        ├── Core/RIBsCore.swift  ← Local RIBs base classes (swap for import RIBs)
        ├── Root/
        ├── Map/
        ├── VehicleDetail/
        ├── Unlock/
        ├── ActiveRide/
        └── TripSummary/
```

---

## Getting Started

### Prerequisites
- Xcode 15+
- iOS 16+ simulator or device
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (optional — to regenerate `.xcodeproj`)

### 1. Open the project

```bash
open ZipRide.xcodeproj
```

### 2. Add the RIBs package (recommended)

In Xcode: **File → Add Package Dependencies**
```
https://github.com/uber/RIBs-iOS.git
```
Select **Up to Next Major Version** starting from `1.0.0`.

Then:
- Delete `Sources/RIBs/Core/RIBsCore.swift`
- Add `import RIBs` to any file that uses RIBs base types

> **Without this step** the app still compiles and runs using the local `RIBsCore.swift` shim — no SPM dependency required.

### 3. Set your Development Team

In the ZipRide target → **Signing & Capabilities** → set your Apple Developer Team (required to run on a real device for BLE).

### 4. Build & Run

Select an iPhone 16 simulator and press **⌘R**.

> BLE unlock simulation will not work in Simulator (CoreBluetooth unavailable). All other features work including the mock vehicle map, ride timer, and trip summary.

---

## Regenerating the Xcode project

If you add/remove source files, regenerate with:

```bash
xcodegen generate --spec project.yml
```

---

## Key Interview Talking Points

- **RIBs tree bootstrapping** — `SceneDelegate` → `RootBuilder.build()` → `RootRouter.load()` triggers the whole tree
- **Listener decoupling** — `MapInteractor+ChildListeners.swift` shows how a parent RIB receives callbacks from multiple child RIBs without tight coupling
- **CoreBluetooth state machine** — `BLEService` walks through the full CBCentral lifecycle: scan → connect → discover → write → receive notification
- **Combine + services** — `RideService` and `LocationService` use `CurrentValueSubject` / `PassthroughSubject` to feed reactive data streams up the tree
- **Custom `MKAnnotationView`** — `VehicleAnnotationView` draws a vehicle pin with a battery badge, shadow, and pin tail using frames (no Auto Layout)
- **`UISheetPresentationController` detents** — Vehicle detail sheet supports `.medium()` and `.large()` heights with a grabber
- **`CALayer` animation** — `UnlockViewController` draws a pulsing ring via `CAShapeLayer` + `CAAnimationGroup`
- **Background modes** — location + `bluetooth-central` declared in `Info.plist`

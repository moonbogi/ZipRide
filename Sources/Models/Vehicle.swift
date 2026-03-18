// Vehicle.swift
// ZipRide – Models

import CoreLocation

enum VehicleType: String, Codable {
    case scooter
    case bike
    case ebike
}

enum VehicleStatus {
    case available
    case reserved
    case inRide
    case lowBattery   // < 20%
}

struct Vehicle: Identifiable {
    let id: String
    let type: VehicleType
    let batteryPercent: Int          // 0-100
    let coordinate: CLLocationCoordinate2D
    let licencePlate: String
    let bleIdentifier: String        // peripheral UUID for BLE unlock

    var status: VehicleStatus {
        if batteryPercent < 20 { return .lowBattery }
        return .available
    }

    /// Estimated range in km based on battery
    var estimatedRangeKm: Double {
        switch type {
        case .scooter: return Double(batteryPercent) * 0.25   // ~25 km full charge
        case .bike:    return Double(batteryPercent) * 0.10   // human-powered, minimal
        case .ebike:   return Double(batteryPercent) * 0.40   // ~40 km full charge
        }
    }

    var pricePerMinute: Double {
        switch type {
        case .scooter: return 0.39
        case .bike:    return 0.15
        case .ebike:   return 0.45
        }
    }

    static let unlockFee: Double = 1.00
}

// MARK: - Mock Data

extension Vehicle {
    static func mockFleet(around center: CLLocationCoordinate2D) -> [Vehicle] {
        let offsets: [(Double, Double)] = [
            (0.001, 0.002), (-0.002, 0.001), (0.003, -0.001),
            (-0.001, -0.003), (0.0015, 0.0025), (-0.0025, 0.002),
            (0.004, 0.001), (-0.003, -0.002), (0.002, -0.004),
            (0.0005, 0.003)
        ]
        let types: [VehicleType] = [.scooter, .scooter, .ebike, .scooter, .bike,
                                     .ebike, .scooter, .bike, .scooter, .ebike]
        let batteries = [87, 45, 92, 15, 73, 68, 100, 55, 33, 80]

        return offsets.enumerated().map { index, offset in
            Vehicle(
                id: "V\(String(format: "%03d", index + 1))",
                type: types[index],
                batteryPercent: batteries[index],
                coordinate: CLLocationCoordinate2D(
                    latitude: center.latitude + offset.0,
                    longitude: center.longitude + offset.1
                ),
                licencePlate: "ZIP-\(1000 + index)",
                bleIdentifier: "BLE-\(UUID().uuidString.prefix(8))"
            )
        }
    }
}

// Trip.swift
// ZipRide – Models

import CoreLocation
import Foundation

struct Trip {
    let id: String
    let vehicle: Vehicle
    let startTime: Date
    var endTime: Date?
    var routeCoordinates: [CLLocationCoordinate2D]

    var durationSeconds: TimeInterval {
        let end = endTime ?? Date()
        return end.timeIntervalSince(startTime)
    }

    var distanceMeters: Double {
        guard routeCoordinates.count > 1 else { return 0 }
        return zip(routeCoordinates, routeCoordinates.dropFirst()).reduce(0) { total, pair in
            let from = CLLocation(latitude: pair.0.latitude, longitude: pair.0.longitude)
            let to   = CLLocation(latitude: pair.1.latitude, longitude: pair.1.longitude)
            return total + from.distance(from: to)
        }
    }

    var totalCost: Double {
        let minutes = durationSeconds / 60
        return Vehicle.unlockFee + (minutes * vehicle.pricePerMinute)
    }

    var co2SavedGrams: Double {
        // Average car emits ~120g CO₂/km; we save that by riding
        return (distanceMeters / 1000) * 120
    }

    var formattedDuration: String {
        let mins = Int(durationSeconds) / 60
        let secs = Int(durationSeconds) % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    var formattedDistance: String {
        if distanceMeters >= 1000 {
            return String(format: "%.1f km", distanceMeters / 1000)
        }
        return String(format: "%.0f m", distanceMeters)
    }
}

enum RideState {
    case idle
    case vehicleSelected(Vehicle)
    case unlocking(Vehicle)
    case active(Trip)
    case completed(Trip)
}

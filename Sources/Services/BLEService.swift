// BLEService.swift
// ZipRide – CoreBluetooth manager for scooter/bike unlock

import CoreBluetooth
import Combine
import Foundation

// Simulated Lime-style service/characteristic UUIDs
private enum ZipUUIDs {
    static let unlockService    = CBUUID(string: "00001234-0000-1000-8000-00805F9B34FB")
    static let unlockCharacteristic = CBUUID(string: "00001235-0000-1000-8000-00805F9B34FB")
    static let statusCharacteristic = CBUUID(string: "00001236-0000-1000-8000-00805F9B34FB")
}

enum BLEState {
    case idle
    case scanning
    case connecting(peripheralName: String)
    case connected
    case unlocking
    case unlocked
    case failed(Error)
}

enum BLEError: LocalizedError {
    case bluetoothUnavailable
    case vehicleNotFound
    case connectionFailed
    case unlockFailed

    var errorDescription: String? {
        switch self {
        case .bluetoothUnavailable: return "Bluetooth is not available."
        case .vehicleNotFound:      return "Vehicle not found nearby."
        case .connectionFailed:     return "Could not connect to vehicle."
        case .unlockFailed:         return "Unlock command failed."
        }
    }
}

final class BLEService: NSObject {

    static let shared = BLEService()

    // MARK: - Publishers

    private let stateSubject = CurrentValueSubject<BLEState, Never>(.idle)
    var statePublisher: AnyPublisher<BLEState, Never> {
        stateSubject.eraseToAnyPublisher()
    }

    // MARK: - Private

    private var centralManager: CBCentralManager!
    private var targetPeripheralID: String?
    private var connectedPeripheral: CBPeripheral?
    private var unlockCharacteristic: CBCharacteristic?

    private override init() {
        super.init()
        // centralManager creation is deferred until first scan to avoid
        // triggering the Bluetooth permission dialog at launch
    }

    // MARK: - Public API

    /// Begin scan for the vehicle matching `bleIdentifier`.
    func unlock(vehicle: Vehicle) {
        guard centralManager == nil else {
            startScanning(for: vehicle.bleIdentifier)
            return
        }
        targetPeripheralID = vehicle.bleIdentifier
        centralManager = CBCentralManager(delegate: self, queue: .main)
        // Once centralManager powers on, delegate fires scanIfReady()
    }

    func disconnect() {
        if let peripheral = connectedPeripheral {
            centralManager.cancelPeripheralConnection(peripheral)
        }
        connectedPeripheral = nil
        unlockCharacteristic = nil
        targetPeripheralID = nil
        stateSubject.send(.idle)
    }

    // MARK: - Private helpers

    private func startScanning(for identifier: String) {
        targetPeripheralID = identifier
        stateSubject.send(.scanning)
        centralManager.scanForPeripherals(withServices: [ZipUUIDs.unlockService],
                                          options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
        // Timeout after 10 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in
            guard let self, case .scanning = self.stateSubject.value else { return }
            self.centralManager.stopScan()
            self.stateSubject.send(.failed(BLEError.vehicleNotFound))
        }
    }

    private func sendUnlockCommand() {
        guard let peripheral = connectedPeripheral,
              let characteristic = unlockCharacteristic else {
            stateSubject.send(.failed(BLEError.unlockFailed))
            return
        }
        stateSubject.send(.unlocking)
        // In production: encrypted HMAC token
        let unlockPayload = Data([0x01, 0x55, 0x4E, 0x4C, 0x4B]) // magic bytes
        peripheral.writeValue(unlockPayload, for: characteristic, type: .withResponse)
    }
}

// MARK: - CBCentralManagerDelegate

extension BLEService: CBCentralManagerDelegate {

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            if let id = targetPeripheralID { startScanning(for: id) }
        case .poweredOff, .unauthorized, .unsupported:
            stateSubject.send(.failed(BLEError.bluetoothUnavailable))
        default:
            break
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any],
                        rssi RSSI: NSNumber) {
        // Match by name prefix or advertisement data in production
        // Here we match the first discovered vehicle peripheral
        central.stopScan()
        connectedPeripheral = peripheral
        peripheral.delegate = self
        stateSubject.send(.connecting(peripheralName: peripheral.name ?? "Vehicle"))
        central.connect(peripheral, options: nil)
    }

    func centralManager(_ central: CBCentralManager,
                        didConnect peripheral: CBPeripheral) {
        stateSubject.send(.connected)
        peripheral.discoverServices([ZipUUIDs.unlockService])
    }

    func centralManager(_ central: CBCentralManager,
                        didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        stateSubject.send(.failed(BLEError.connectionFailed))
    }
}

// MARK: - CBPeripheralDelegate

extension BLEService: CBPeripheralDelegate {

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverServices error: Error?) {
        guard error == nil,
              let service = peripheral.services?.first(where: { $0.uuid == ZipUUIDs.unlockService }) else {
            stateSubject.send(.failed(BLEError.unlockFailed))
            return
        }
        peripheral.discoverCharacteristics(
            [ZipUUIDs.unlockCharacteristic, ZipUUIDs.statusCharacteristic],
            for: service
        )
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        guard error == nil else {
            stateSubject.send(.failed(BLEError.unlockFailed))
            return
        }
        unlockCharacteristic = service.characteristics?.first {
            $0.uuid == ZipUUIDs.unlockCharacteristic
        }
        // Subscribe to status notifications
        if let statusChar = service.characteristics?.first(where: { $0.uuid == ZipUUIDs.statusCharacteristic }) {
            peripheral.setNotifyValue(true, for: statusChar)
        }
        sendUnlockCommand()
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didWriteValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        if let error {
            stateSubject.send(.failed(error))
        } else {
            stateSubject.send(.unlocked)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        // Parse status bytes from vehicle (0x01 = unlocked, 0x00 = locked)
        guard let data = characteristic.value, let firstByte = data.first else { return }
        if firstByte == 0x01 {
            stateSubject.send(.unlocked)
        }
    }
}

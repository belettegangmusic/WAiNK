import Foundation
import SwiftUI

@MainActor
final class VehicleStore: ObservableObject {
    @Published private(set) var vehicles: [Vehicle] = []

    private let storageKey = "waink.vehicle.history.v1"

    init() { load() }

    func add(_ vehicle: Vehicle) {
        vehicles.insert(vehicle, at: 0)
        save()
    }

    func delete(at offsets: IndexSet) {
        vehicles.remove(atOffsets: offsets)
        save()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([Vehicle].self, from: data) else { return }
        vehicles = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(vehicles) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

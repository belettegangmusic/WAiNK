import Foundation

struct Vehicle: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var make: String
    var model: String
    var year: Int
    var plate: String
    var mileage: Int
    var resaleEstimate: Int
    var registrationEstimate: Int
    var scannedAt: Date = .now

    var title: String { "\(make) \(model)" }
}

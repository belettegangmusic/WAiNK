import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: VehicleStore

    var body: some View {
        ZStack {
            GradientBackdrop()
            Group {
                if store.vehicles.isEmpty {
                    ContentUnavailableView("Aucun scan pour le moment", systemImage: "car.rear.road.lane",
                                           description: Text("Les véhicules que tu ajoutes apparaîtront ici."))
                } else {
                    List {
                        ForEach(store.vehicles) { vehicle in
                            NavigationLink {
                                VehicleDetailView(vehicle: vehicle)
                            } label: {
                                VehicleRow(vehicle: vehicle)
                            }
                            .listRowBackground(Rectangle().fill(.ultraThinMaterial))
                        }
                        .onDelete(perform: store.delete)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .navigationTitle("Historique")
        .toolbarColorScheme(.dark)
    }
}

private struct VehicleRow: View {
    let vehicle: Vehicle

    private var subtitle: String {
        let plate: String = vehicle.plate.isEmpty ? "Sans plaque" : vehicle.plate
        return String(vehicle.year) + " · " + plate
    }

    private var price: String {
        vehicle.resaleEstimate.formatted(.currency(code: "EUR").precision(.fractionLength(0)))
    }

    var body: some View {
        HStack(spacing: 13) {
            icon
            VStack(alignment: .leading, spacing: 4) {
                Text(vehicle.title).font(.headline).foregroundStyle(Color.white)
                Text(subtitle).font(.caption).foregroundStyle(Color.white.opacity(0.58))
            }
            Spacer()
            Text(price).font(.subheadline.bold()).foregroundStyle(Color.white)
        }
        .padding(.vertical, 5)
    }

    private var icon: some View {
        Image(systemName: "car.side.fill")
            .font(.title2)
            .foregroundStyle(Color.cyan)
            .frame(width: 48, height: 48)
            .background(Color.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
    }
}

struct VehicleDetailView: View {
    let vehicle: Vehicle
    var body: some View {
        ZStack {
            GradientBackdrop()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Image(systemName: "car.side.fill").font(.system(size: 72)).foregroundStyle(.cyan)
                        .frame(maxWidth: .infinity).padding(.vertical, 30)
                    Text(vehicle.title).font(.largeTitle.bold())
                    Text(String(vehicle.year) + " · " + vehicle.plate).foregroundStyle(.white.opacity(0.6))
                    HStack {
                        metric("Revente estimée", value: vehicle.resaleEstimate)
                        metric("Immatriculation", value: vehicle.registrationEstimate)
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Informations", systemImage: "car.info").foregroundStyle(.cyan)
                            detail("Kilométrage", "\(vehicle.mileage.formatted()) km")
                            detail("Ajouté le", vehicle.scannedAt.formatted(date: .long, time: .shortened))
                        }
                    }
                    Text("Estimations indicatives générées par une formule de démonstration. Elles ne constituent ni une cote officielle ni un calcul administratif.")
                        .font(.caption).foregroundStyle(.white.opacity(0.5))
                }.padding(20)
            }
        }
        .toolbarColorScheme(.dark)
    }

    private func metric(_ title: String, value: Int) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.caption).foregroundStyle(.white.opacity(0.6))
                Text(value, format: .currency(code: "EUR").precision(.fractionLength(0))).font(.title3.bold())
            }
        }
    }
    private func detail(_ title: String, _ value: String) -> some View {
        HStack { Text(title).foregroundStyle(.white.opacity(0.6)); Spacer(); Text(value).fontWeight(.medium) }
            .font(.subheadline)
    }
}

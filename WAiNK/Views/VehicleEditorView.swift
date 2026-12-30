import SwiftUI

struct VehicleEditorView: View {
    @Environment(\.dismiss) private var dismiss
    var initialPlate: String
    var onSave: (Vehicle) -> Void

    @State private var make = ""
    @State private var model = ""
    @State private var year = "2020"
    @State private var plate = ""
    @State private var mileage = "60000"

    private var valid: Bool { !make.trimmingCharacters(in: .whitespaces).isEmpty && !model.trimmingCharacters(in: .whitespaces).isEmpty && Int(year) != nil }

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackdrop()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("Fiche du véhicule").font(.largeTitle.bold())
                        Text("Confirme les informations détectées ou complète-les manuellement.")
                            .foregroundStyle(.white.opacity(0.6))
                        GlassCard {
                            VStack(spacing: 14) {
                                field("Immatriculation", text: $plate, hint: "AA-123-BB")
                                field("Marque", text: $make, hint: "Peugeot")
                                field("Modèle", text: $model, hint: "208")
                                field("Année", text: $year, hint: "2020", numeric: true)
                                field("Kilométrage", text: $mileage, hint: "60000", numeric: true)
                            }
                        }
                        GlassCard {
                            VStack(alignment: .leading, spacing: 6) {
                                Label("Estimation indicative", systemImage: "chart.line.uptrend.xyaxis").foregroundStyle(.cyan).font(.headline)
                                Text("La valeur sera calculée localement à partir des informations saisies. Elle ne remplace pas une expertise ou une cote professionnelle.")
                                    .font(.caption).foregroundStyle(.white.opacity(0.6))
                            }
                        }
                    }.padding(20)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annuler") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") { save() }.disabled(!valid)
                }
            }
            .toolbarColorScheme(.dark)
            .onAppear { plate = initialPlate }
        }
        .preferredColorScheme(.dark)
    }

    private func field(_ title: String, text: Binding<String>, hint: String, numeric: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased()).font(.caption2.weight(.bold)).foregroundStyle(.white.opacity(0.55))
            TextField(hint, text: text)
                .keyboardType(numeric ? .numberPad : .default)
                .textInputAutocapitalization(numeric ? .never : .characters)
                .padding(13).background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func save() {
        let y = Int(year) ?? 2020
        let km = Int(mileage) ?? 0
        // Démo transparente : estimation indicative simple, à remplacer par un fournisseur de cotation.
        let age = max(0, Calendar.current.component(.year, from: .now) - y)
        let resale = max(900, 24500 - age * 1450 - (km / 10000) * 260)
        let registration = 250 + max(0, 7 - age) * 18
        onSave(Vehicle(make: make.trimmingCharacters(in: .whitespaces), model: model.trimmingCharacters(in: .whitespaces),
                       year: y, plate: plate, mileage: km, resaleEstimate: resale, registrationEstimate: registration))
        dismiss()
    }
}

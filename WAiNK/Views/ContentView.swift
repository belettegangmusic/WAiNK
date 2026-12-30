import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: VehicleStore
    @State private var selectedTab = 0
    @State private var showAdd = false
    @State private var scannedPlate = ""

    var body: some View {
        ZStack {
            GradientBackdrop()
            TabView(selection: $selectedTab) {
                NavigationStack {
                    ScanHomeView(scannedPlate: $scannedPlate, showAdd: $showAdd)
                        .toolbar(.hidden, for: .navigationBar)
                }
                .tabItem { Label("Scanner", systemImage: "viewfinder") }
                .tag(0)

                NavigationStack { HistoryView() }
                    .tabItem { Label("Historique", systemImage: "clock.arrow.circlepath") }
                    .tag(1)

                NavigationStack { AboutView() }
                    .tabItem { Label("WAiNK", systemImage: "sparkles") }
                    .tag(2)
            }
            .tint(Color(red: 0.36, green: 0.83, blue: 1))
        }
        .sheet(isPresented: $showAdd) {
            VehicleEditorView(initialPlate: scannedPlate) { vehicle in
                store.add(vehicle)
                selectedTab = 1
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }
}

struct ScanHomeView: View {
    @Binding var scannedPlate: String
    @Binding var showAdd: Bool
    @State private var cameraText = ""
    @State private var cameraAvailable = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                HStack(spacing: 12) {
                    Image("WAiNKLogo").resizable().scaledToFit().frame(width: 48, height: 48).clipShape(RoundedRectangle(cornerRadius: 13))
                    VStack(alignment: .leading, spacing: 1) {
                        Text("WAiNK").font(.system(size: 27, weight: .bold, design: .rounded))
                        Text("L'intelligence au volant").font(.caption).foregroundStyle(.white.opacity(0.6))
                    }
                    Spacer()
                    Image(systemName: "sparkles").font(.title2).foregroundStyle(.cyan)
                }
                VStack(alignment: .leading, spacing: 7) {
                    Text("Identifie un véhicule.").font(.system(size: 34, weight: .bold, design: .rounded))
                    Text("Scanne sa plaque ou renseigne ses informations pour retrouver sa fiche et son estimation.")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.65))
                }
                GlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Label("SCAN IMMATRICULATION", systemImage: "viewfinder")
                                .font(.caption.weight(.bold)).tracking(1.1).foregroundStyle(.cyan)
                            Spacer()
                            Text("BÊTA").font(.system(size: 10, weight: .bold)).padding(.horizontal, 8).padding(.vertical, 4)
                                .background(.cyan.opacity(0.16), in: Capsule())
                        }
                        CameraScannerView { text in
                            cameraText = text
                            scannedPlate = Self.cleanPlate(text)
                        }
                        .frame(height: 205)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.14)))
                        if !scannedPlate.isEmpty {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("PLAQUE DÉTECTÉE").font(.caption2.weight(.bold)).foregroundStyle(.white.opacity(0.55))
                                    Text(scannedPlate).font(.title2.bold().monospaced())
                                }
                                Spacer()
                                Button { showAdd = true } label: {
                                    Text("Continuer").font(.subheadline.bold()).padding(.horizontal, 17).padding(.vertical, 11)
                                        .background(.cyan.gradient, in: Capsule()).foregroundStyle(.black)
                                }
                            }
                        } else {
                            Text("Place la plaque dans le cadre. Vérifie toujours le texte reconnu avant de continuer.")
                                .font(.caption).foregroundStyle(.white.opacity(0.55))
                        }
                    }
                }
                Button { showAdd = true } label: {
                    HStack {
                        Image(systemName: "car.side.fill").font(.title3)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Ajouter manuellement").font(.headline)
                            Text("Marque, modèle, année et kilométrage").font(.caption).opacity(0.7)
                        }
                        Spacer()
                        Image(systemName: "arrow.right").font(.headline)
                    }
                    .padding(18).background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.1)))
                }.buttonStyle(.plain)
                HStack(alignment: .top, spacing: 9) {
                    Image(systemName: "info.circle.fill").foregroundStyle(.cyan)
                    Text("Les montants affichés sont des estimations indicatives, pas une cote officielle ni un tarif administratif. La plaque seule ne donne pas accès aux données privées du SIV.")
                        .font(.caption).foregroundStyle(.white.opacity(0.55))
                }
            }
            .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 30)
        }
    }

    static func cleanPlate(_ value: String) -> String {
        let allowed = value.uppercased().filter { $0.isLetter || $0.isNumber }
        if allowed.count >= 7 {
            let s = String(allowed.prefix(7))
            return "\(s.prefix(2))-\(s.dropFirst(2).prefix(3))-\(s.suffix(2))"
        }
        return value.uppercased().trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

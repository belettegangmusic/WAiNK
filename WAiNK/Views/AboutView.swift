import SwiftUI

struct AboutView: View {
    var body: some View {
        ZStack {
            GradientBackdrop()
            VStack(spacing: 18) {
                Image("WAiNKLogo").resizable().scaledToFit().frame(width: 112, height: 112).clipShape(RoundedRectangle(cornerRadius: 27))
                Text("WAiNK").font(.largeTitle.bold())
                Text("Le scan automobile, simplement.").foregroundStyle(.white.opacity(0.65))
                GlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("À propos des données", systemImage: "shield.lefthalf.filled").foregroundStyle(.cyan).font(.headline)
                        Text("WAiNK ne consulte pas le fichier national des immatriculations. Le scan utilise la reconnaissance de texte intégrée à iOS ; les données et estimations sont confirmées ou saisies par l'utilisateur.")
                            .font(.subheadline).foregroundStyle(.white.opacity(0.72))
                    }
                }
                Spacer()
            }.padding(24).padding(.top, 30)
        }
        .navigationTitle("À propos")
        .toolbarColorScheme(.dark)
    }
}

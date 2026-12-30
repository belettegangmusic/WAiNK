import SwiftUI

struct GlassCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(18)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 25, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 25, style: .continuous)
                    .stroke(.white.opacity(0.13), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.16), radius: 18, y: 8)
    }
}

struct GradientBackdrop: View {
    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.045, blue: 0.085)
            Circle().fill(Color.cyan.opacity(0.23)).frame(width: 290).blur(radius: 90).offset(x: -150, y: -280)
            Circle().fill(Color.pink.opacity(0.22)).frame(width: 320).blur(radius: 100).offset(x: 160, y: 240)
            Circle().fill(Color.blue.opacity(0.18)).frame(width: 240).blur(radius: 80).offset(x: 130, y: -160)
        }
        .ignoresSafeArea()
    }
}

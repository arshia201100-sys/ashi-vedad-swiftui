import SwiftUI
import UIKit

struct AnimatedBackdropView: View {
    let accent: Color
    let isDark: Bool
    @State private var shift = false

    var body: some View {
        ZStack {
            isDark ? Color.black : Color(red: 0.94, green: 0.95, blue: 0.98)

            Circle()
                .fill(accent.opacity(isDark ? 0.24 : 0.16))
                .frame(width: 340, height: 340)
                .blur(radius: 90)
                .offset(x: shift ? 110 : -110, y: shift ? -180 : -90)

            Circle()
                .fill(Color.cyan.opacity(isDark ? 0.12 : 0.09))
                .frame(width: 280, height: 280)
                .blur(radius: 100)
                .offset(x: shift ? -120 : 120, y: shift ? 220 : 120)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) {
                shift.toggle()
            }
        }
    }
}

struct GlassSurface: ViewModifier {
    var radius: CGFloat = 22
    var accent: Color = .red

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.32), accent.opacity(0.28), .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}

extension View {
    func glassSurface(radius: CGFloat = 22, accent: Color = .red) -> some View {
        modifier(GlassSurface(radius: radius, accent: accent))
    }
}

struct VerifiedBadge: View {
    var body: some View {
        Image(systemName: "checkmark.seal.fill")
            .foregroundStyle(.blue)
            .font(.subheadline)
    }
}

struct AvatarView: View {
    let data: Data?
    let title: String
    let size: CGFloat
    let accent: Color

    var body: some View {
        Group {
            if let data, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    accent.opacity(0.25)
                    Text(String(title.prefix(1)).uppercased())
                        .font(.system(size: size * 0.42, weight: .bold))
                        .foregroundStyle(accent)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().stroke(accent.opacity(0.6), lineWidth: 1.5))
    }
}

struct SnowfallOverlayView: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                for i in 0..<28 {
                    let seed = Double(i) * 37.0
                    let x = (seed + t * (12 + Double(i % 10))).truncatingRemainder(dividingBy: max(size.width, 1))
                    let y = (seed * 1.9 + t * (26 + Double(i % 18))).truncatingRemainder(dividingBy: max(size.height, 1))
                    let r = CGFloat(1.5 + Double(i % 3))
                    let rect = CGRect(x: x, y: y, width: r * 2, height: r * 2)
                    context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.45)))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

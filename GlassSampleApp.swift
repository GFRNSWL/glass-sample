import SwiftUI

// Glass sample per Beans-Music recipe:
// base fill (dark white 0.07/0.55, light 0.96/0.55) + clear glass
// in GlassEffectContainer + ambient backdrop to sample.
@main
struct GlassSampleApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

extension Color {
    static let glassFill = Color(uiColor: UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(white: 0.07, alpha: 0.55)
            : UIColor(white: 0.96, alpha: 0.55)
    })
}

struct BeansGlass<S: Shape>: View {
    let shape: S
    var body: some View {
        if #available(iOS 26, *) {
            GlassEffectContainer {
                shape.fill(Color.glassFill).glassEffect(.clear, in: shape)
            }
        } else {
            shape.fill(.ultraThinMaterial)
        }
    }
}

struct ContentView: View {
    @State private var tab = 0
    var body: some View {
        ZStack {
            LinearGradient(colors: [.indigo, .purple, .pink, .orange],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            VStack(spacing: 16) {
                Text("液态玻璃小样").font(.largeTitle.bold()).foregroundStyle(.white)
                HStack {
                    Image(systemName: "magnifyingglass")
                    Text("搜索").foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(.horizontal, 16).frame(height: 48)
                .background { BeansGlass(shape: Capsule()) }
                Spacer()
                HStack {
                    RoundedRectangle(cornerRadius: 8).fill(.white.opacity(0.3))
                        .frame(width: 44, height: 44)
                    VStack(alignment: .leading) {
                        Text("每当我").bold()
                        Text("6诗人 / 酱子").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "backward.fill")
                    Image(systemName: "play.fill").font(.title2)
                    Image(systemName: "forward.fill")
                }
                .padding(.horizontal, 14).frame(height: 64)
                .background { BeansGlass(shape: Capsule()) }
                GlassTabBar(tab: $tab)
            }
            .padding(.horizontal, 12).padding(.bottom, 8)
        }
    }
}
struct GlassTabBar: View {
    @Binding var tab: Int
    @State private var dragX: CGFloat?
    @State private var isDragging = false
    let icons = ["message.fill","person.2.fill","safari.fill","person.fill"]
    let titles = ["微信","通讯录","发现","我"]
    var body: some View {
        GeometryReader { geo in
            let cellW = geo.size.width / 4
            let restX = cellW * (CGFloat(tab) + 0.5)
            let pillX = isDragging ? min(max(dragX ?? restX, cellW/2), geo.size.width - cellW/2) : restX
            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(isDragging ? 0.30 : 0.22))
                    .scaleEffect(x: isDragging ? 1.18 : 1.0, y: isDragging ? 1.22 : 1.0)
                    .animation(.spring(response: 0.30, dampingFraction: 0.62), value: isDragging)
                    .overlay { Capsule().strokeBorder(.white.opacity(0.35), lineWidth: 0.5) }
                    .frame(width: cellW - 8, height: 56)
                    .position(x: pillX, y: geo.size.height/2)
                HStack(spacing: 0) {
                    ForEach(0..<4) { i in
                        VStack(spacing: 3) {
                            Image(systemName: icons[i]).font(.system(size: 23, weight: .semibold))
                            Text(titles[i]).font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundStyle(tab == i ? Color.green : Color.primary.opacity(0.8))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { v in isDragging = true; dragX = v.location.x
                    tab = min(max(Int(v.location.x / cellW), 0), 3) }
                .onEnded { _ in withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) { isDragging = false } })
        }
        .frame(height: 56).padding(4)
        .background { BeansGlass(shape: Capsule()) }
        .overlay { Capsule().strokeBorder(.white.opacity(0.2), lineWidth: 0.5) }
        .shadow(color: .black.opacity(0.26), radius: 12, y: 4)
    }
}

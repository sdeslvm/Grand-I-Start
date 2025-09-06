import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Креативная структура загрузки

struct GrandLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    @State private var controllerRotation: Double = 0
    @State private var particleAnim = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Анимированный градиентный фон
                AnimatedGameBackground()
                    .ignoresSafeArea()

                // Динамичные частицы вокруг логотипа
                ParticleRing(radius: geo.size.width * 0.22, animate: $particleAnim)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .allowsHitTesting(false)

                VStack {
                    Spacer()
                    // Логотип из ассетов вместо джойстика
                    Image("logo")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: geo.size.width * 0.22)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.white, Color(hex: "#00FFB0"), Color(hex: "#0D4F21")],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        .rotationEffect(.degrees(controllerRotation))
                        .shadow(color: Color(hex: "#00FFB0").opacity(0.5), radius: 16, y: 8)
                        .animation(.easeInOut(duration: 2.5).repeatForever(autoreverses: false), value: controllerRotation)
                        .onAppear {
                            controllerRotation = 360
                            particleAnim = true
                        }
                        .padding(.bottom, 36)

                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: Color(hex: "#00FFB0").opacity(0.7), radius: 2)
                        GrandNeonProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.54, height: 12)
                    }
                    .padding(16)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(16)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Анимированный градиентный фон

struct AnimatedGameBackground: View {
    @State private var animate = false

    var body: some View {
        LinearGradient(
            colors: [
                Color(hex: "#0D4F21"),
                Color(hex: "#00FFB0").opacity(0.25),
                Color(hex: "#0D4F21")
            ],
            startPoint: animate ? .topLeading : .bottomTrailing,
            endPoint: animate ? .bottomTrailing : .topLeading
        )
        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: animate)
        .onAppear { animate = true }
    }
}

// MARK: - Креативный неоновый прогрессбар

struct GrandNeonProgressBar: View {
    let value: Double
    @State private var shimmerOffset: CGFloat = -1.0
    @State private var pulseScale: CGFloat = 1.0

    var body: some View {
        GeometryReader { geometry in
            let width = CGFloat(value) * geometry.size.width
            let height = geometry.size.height

            ZStack(alignment: .leading) {
                // Фон
                Capsule()
                    .fill(Color(hex: "#0D4F21").opacity(0.7))
                    .frame(height: height)
                    .shadow(color: Color.black.opacity(0.5), radius: 8, y: 4)

                // Прогресс с неоновым свечением
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "#00FFB0"),
                                Color(hex: "#00FFB0").opacity(0.7),
                                Color.white.opacity(0.7)
                            ],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(width: width, height: height)
                    .scaleEffect(pulseScale)
                    .shadow(color: Color(hex: "#00FFB0").opacity(0.7), radius: 16, y: 0)
                    .shadow(color: Color.white.opacity(0.3), radius: 8, y: 0)

                // Анимированный блеск
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.0),
                                Color.white.opacity(0.8),
                                Color.white.opacity(0.0)
                            ],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(width: width * 0.25, height: height)
                    .offset(x: shimmerOffset * width)
                    .clipped()
                    .frame(width: width, height: height)
            }
            .animation(.easeInOut(duration: 0.3), value: value)
            .onAppear {
                withAnimation(Animation.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                    shimmerOffset = 1.2
                }
                withAnimation(Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    pulseScale = 1.08
                }
            }
        }
    }
}

// MARK: - Динамичные частицы вокруг логотипа

struct ParticleRing: View {
    let radius: CGFloat
    @Binding var animate: Bool

    var body: some View {
        ZStack {
            ForEach(0..<18, id: \.self) { i in
                let angle = Double(i) / 18.0 * 2 * .pi
                let x = cos(angle) * Double(radius)
                let y = sin(angle) * Double(radius)
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#00FFB0").opacity(0.8),
                                Color.white.opacity(0.2),
                                Color.clear
                            ]),
                            center: .center,
                            startRadius: 0,
                            endRadius: 8
                        )
                    )
                    .frame(width: animate ? 12 : 7, height: animate ? 12 : 7)
                    .offset(x: x, y: y)
                    .opacity(animate ? 0.85 : 0.5)
                    .animation(
                        Animation.easeInOut(duration: 1.2)
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.07),
                        value: animate
                    )
            }
        }
    }
}

// MARK: - Фоновые представления

struct GrandBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        AnimatedGameBackground()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Превью

#Preview("Vertical") {
    GrandLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    GrandLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}

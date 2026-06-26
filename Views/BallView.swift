import SwiftUI

struct BallView: View {
    let color: Color
    let size: CGFloat
    let isActive: Bool
    
    @State private var isPressed: Bool = false
    @State private var rotation: Double = 0
    @State private var scale: CGFloat = 1.0
    @State private var glowOpacity: Double = 0.3
    
    var body: some View {
        ZStack {
            // 1. 发光光晕（更慢）
            Circle()
                .fill(color.opacity(0.2))
                .frame(width: size * 1.4, height: size * 1.4)
                .scaleEffect(glowOpacity)
                .animation(
                    Animation.easeInOut(duration: 2.0)  // 从 1.0 改为 2.0
                        .repeatForever(autoreverses: true),
                    value: glowOpacity
                )
            
            // 2. 球体主体
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            color.opacity(0.8),
                            color,
                            color.opacity(1.2),
                            color.opacity(0.7)
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: size / 2
                    )
                )
                .frame(width: size, height: size)
                .shadow(color: color.opacity(0.3), radius: size * 0.08, x: 0, y: size * 0.04)
                .scaleEffect(scale)
                .rotation3DEffect(
                    .degrees(rotation),
                    axis: (x: 0, y: 1, z: 0)
                )
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.7),  // 从 0.5 改为 0.6
                    value: scale
                )
            
            // 3. 高光（左上角）
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            .white.opacity(0.35),
                            .clear
                        ]),
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: size * 0.5
                    )
                )
                .frame(width: size * 0.7, height: size * 0.7)
                .offset(x: -size * 0.15, y: -size * 0.15)
            
            // 4. 高光亮点
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            .white.opacity(0.6),
                            .clear
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.15
                    )
                )
                .frame(width: size * 0.25, height: size * 0.25)
                .offset(x: -size * 0.25, y: -size * 0.25)
            
            // 5. 底部反光
            Ellipse()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            .clear,
                            color.opacity(0.1),
                            color.opacity(0.3)
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.35
                    )
                )
                .frame(width: size * 0.5, height: size * 0.25)
                .offset(x: size * 0.1, y: size * 0.3)
                .rotationEffect(.degrees(20))
            
            // 6. 边缘光晕
            Circle()
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            color.opacity(0.6),
                            color.opacity(0.1),
                            color.opacity(0.6)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
                .frame(width: size - 3, height: size - 3)
            
            // 7. 按压效果（缩放反馈）- 更慢
            Circle()
                .fill(Color.white.opacity(0.1))
                .frame(width: size, height: size)
                .scaleEffect(isPressed ? 1.2 : 0.8)
                .opacity(isPressed ? 0.5 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.6), value: isPressed)  // 从 0.3 改为 0.5
        }
        .frame(width: size, height: size)
        .opacity(isActive ? 1 : 0)
        .scaleEffect(isActive ? 1 : 0.5)
        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: isActive)  // 从 0.3 改为 0.5
    }
    
    // MARK: - 公开方法（更慢的动画）
    func animateTap() {
        // 点击动画：缩放 + 弹跳（更慢）
        scale = 0.85
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {  // 从 0.1 改为 0.15
            scale = 1.08
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {  // 从 0.1 改为 0.15
                scale = 1.0
            }
        }
    }
    
    func animateElimination() {
        // 消除动画：旋转 + 缩放 + 淡出（更慢）
        withAnimation(.easeOut(duration: 0.6)) {  // 从 0.4 改为 0.6
            rotation = 360
            scale = 0.01
        }
    }
    
    func animateSpawn() {
        // 生成动画：从中心弹出（更慢）
        scale = 0.01
        withAnimation(.spring(response: 0.7, dampingFraction: 0.6)) {  // 从 0.5 改为 0.7
            scale = 1.0
        }
    }
    
    func setPressed(_ pressed: Bool) {
        isPressed = pressed
        if pressed {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {  // 从 0.2 改为 0.3
                scale = 0.92
            }
        } else {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {  // 从 0.4 改为 0.5
                scale = 1.0
            }
        }
    }
}


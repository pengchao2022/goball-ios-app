import SwiftUI

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()
    @State private var gridSize: CGSize = .zero
    @State private var dragStartPosition: CGPoint = .zero
    @State private var isDragging: Bool = false
    
    var body: some View {
        ZStack {
            // background photo
            Image("background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            Color.white.opacity(0.2)
                .ignoresSafeArea()
            
            // 背景粒子
            BackgroundParticles()
            
            VStack(spacing: 10) {
                // 标题
                Text("Maxwell Ball")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                    .shadow(color: .white.opacity(0.5), radius: 15)
                    .padding(.top, 4)
                
                // 分数面板
                HStack {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Score")
                            .font(.caption2)
                            .foregroundColor(.black.opacity(0.6))
                        Text("\(viewModel.game.score)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: viewModel.game.score)
                    }
                    
                    Spacer()
                    
                    if viewModel.comboCount > 1 {
                        VStack(alignment: .trailing, spacing: 1) {
                            Text("Hippp!!")
                                .font(.caption2)
                                .foregroundColor(.black.opacity(0.6))
                            Text("x\(viewModel.comboCount)")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.orange)
                                .scaleEffect(viewModel.comboCount > 1 ? 1.2 : 1.0)
                                .animation(.spring(response: 0.5, dampingFraction: 0.6), value: viewModel.comboCount)
                        }
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.7))
                .cornerRadius(10)
                .padding(.horizontal)
                
                
                GeometryReader { geometry in
                    let spacing = min(geometry.size.width / CGFloat(viewModel.game.columns),
                                    geometry.size.height / CGFloat(viewModel.game.rows))
                    let ballSize = spacing * 0.85
                    let offsetX = (geometry.size.width - spacing * CGFloat(viewModel.game.columns)) / 2
                    let offsetY = (geometry.size.height - spacing * CGFloat(viewModel.game.rows)) / 2
                    
                    ZStack {
                        
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white.opacity(0.6))
                            .frame(width: geometry.size.width, height: geometry.size.height)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.8), lineWidth: 1)
                            )
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(.ultraThinMaterial)
                                    .opacity(0.5)
                            )
                        
                        // 球
                        ForEach(0..<viewModel.game.rows, id: \.self) { row in
                            ForEach(0..<viewModel.game.columns, id: \.self) { col in
                                if let ball = viewModel.game.grid[row][col], ball.isActive {
                                    let isSelected = checkIfSelected(row: row, col: col)
                                    
                                    BallView(
                                        color: ball.color,
                                        size: ballSize,
                                        isActive: true
                                    )
                                    .position(
                                        x: offsetX + CGFloat(col) * spacing + spacing / 2,
                                        y: offsetY + CGFloat(row) * spacing + spacing / 2
                                    )
                                    .id("\(row)-\(col)-\(ball.id)")
                                    .gesture(
                                        DragGesture(minimumDistance: 10)
                                            .onChanged { value in
                                                handleDragChanged(
                                                    value: value,
                                                    offsetX: offsetX,
                                                    offsetY: offsetY,
                                                    spacing: spacing
                                                )
                                            }
                                            .onEnded { _ in
                                                handleDragEnded()
                                            }
                                    )
                                    .overlay(
                                        Group {
                                            if isSelected {
                                                Circle()
                                                    .stroke(Color.blue, lineWidth: 3)
                                                    .frame(width: ballSize + 10, height: ballSize + 10)
                                                    .shadow(color: .blue.opacity(0.5), radius: 10)
                                                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: isSelected)
                                            }
                                        }
                                    )
                                }
                            }
                        }
                    }
                    .onAppear {
                        gridSize = geometry.size
                    }
                }
                .frame(maxHeight: .infinity)
                .padding(.horizontal, 8)
                
                
                Text("Designed by Pengchao@2026")
                    .font(.caption2)
                    .foregroundColor(.black.opacity(0.4))
                    .padding(.bottom, 8)
            }
            
            // 粒子效果
            if viewModel.showParticles {
                ParticleEffect(position: viewModel.particlePosition)
                    .transition(.opacity)
            }
        }
    }
    
    // MARK: - 检查是否选中
    private func checkIfSelected(row: Int, col: Int) -> Bool {
        guard let selected = viewModel.selectedBall else { return false }
        return selected.row == row && selected.col == col
    }
    
    // MARK: - 拖拽处理
    private func handleDragChanged(value: DragGesture.Value, offsetX: CGFloat, offsetY: CGFloat, spacing: CGFloat) {
        if !isDragging {
            isDragging = true
            dragStartPosition = value.startLocation
            let col = Int((value.startLocation.x - offsetX) / spacing)
            let row = Int((value.startLocation.y - offsetY) / spacing)
            if row >= 0 && row < viewModel.game.rows && col >= 0 && col < viewModel.game.columns {
                viewModel.selectedBall = (row, col)
            }
        }
        
        let translation = value.translation
        let threshold = spacing * 0.5
        
        let startCol = Int((dragStartPosition.x - offsetX) / spacing)
        let startRow = Int((dragStartPosition.y - offsetY) / spacing)
        
        guard startRow >= 0 && startRow < viewModel.game.rows &&
              startCol >= 0 && startCol < viewModel.game.columns else { return }
        
        var targetRow = startRow
        var targetCol = startCol
        
        let absWidth = abs(translation.width)
        let absHeight = abs(translation.height)
        
        if absWidth > absHeight {
            if translation.width > threshold {
                targetCol = startCol + 1
            } else if translation.width < -threshold {
                targetCol = startCol - 1
            }
        } else {
            if translation.height > threshold {
                targetRow = startRow + 1
            } else if translation.height < -threshold {
                targetRow = startRow - 1
            }
        }
        
        if targetRow != startRow || targetCol != startCol {
            let isValidRow = targetRow >= 0 && targetRow < viewModel.game.rows
            let isValidCol = targetCol >= 0 && targetCol < viewModel.game.columns
            
            if isValidRow && isValidCol {
                let rowDiff = abs(targetRow - startRow)
                let colDiff = abs(targetCol - startCol)
                let isAdjacent = (rowDiff == 1 && colDiff == 0) || (rowDiff == 0 && colDiff == 1)
                
                if isAdjacent {
                    viewModel.swapBalls(
                        at: (startRow, startCol),
                        with: (targetRow, targetCol)
                    )
                    isDragging = false
                    viewModel.selectedBall = nil
                }
            }
        }
    }
    
    private func handleDragEnded() {
        isDragging = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            if viewModel.selectedBall != nil {
                viewModel.selectedBall = nil
            }
        }
    }
}

// MARK: - 背景粒子（装饰效果）
struct BackgroundParticles: View {
    @State private var particles: [BackgroundParticle] = []
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles.indices, id: \.self) { index in
                    Circle()
                        .fill(Color.white.opacity(particles[index].opacity))
                        .frame(width: particles[index].size, height: particles[index].size)
                        .position(particles[index].position)
                        .animation(
                            Animation.linear(duration: particles[index].duration)
                                .repeatForever(autoreverses: true),
                            value: particles[index].position
                        )
                }
            }
            .onAppear {
                generateParticles(in: geometry.size)
            }
        }
        .allowsHitTesting(false)
    }
    
    private func generateParticles(in size: CGSize) {
        for _ in 0..<20 {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: 0...size.height)
            let targetX = x + CGFloat.random(in: -50...50)
            let targetY = y + CGFloat.random(in: -50...50)
            particles.append(
                BackgroundParticle(
                    position: CGPoint(x: x, y: y),
                    targetPosition: CGPoint(x: targetX, y: targetY),
                    size: CGFloat.random(in: 1...3),
                    opacity: Double.random(in: 0.1...0.3),
                    duration: Double.random(in: 5...10)
                )
            )
        }
    }
}

// MARK: - 粒子效果（消除爆炸）
struct ParticleEffect: View {
    let position: CGPoint
    @State private var particles: [Particle] = []
    
    var body: some View {
        Canvas { context, size in
            for particle in particles {
                let rect = CGRect(
                    x: particle.x - 5,
                    y: particle.y - 5,
                    width: 10,
                    height: 10
                )
                context.fill(
                    Circle().path(in: rect),
                    with: .color(particle.color.opacity(particle.opacity))
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(false)
        .onAppear {
            generateParticles()
            animateParticles()
        }
    }
    
    private func generateParticles() {
        let colors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple]
        for _ in 0..<25 {
            let angle = Double.random(in: 0...2 * .pi)
            let speed = Double.random(in: 50...250)
            let color = colors.randomElement() ?? .white
            particles.append(
                Particle(
                    x: position.x,
                    y: position.y,
                    vx: cos(angle) * speed,
                    vy: sin(angle) * speed - 50,
                    color: color,
                    opacity: 1.0
                )
            )
        }
    }
    
    private func animateParticles() {
        Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { timer in
            for i in particles.indices {
                particles[i].x += particles[i].vx * 0.02
                particles[i].y += particles[i].vy * 0.02
                particles[i].vy += 180 * 0.02
                particles[i].opacity -= 0.01
                particles[i].x += Double.random(in: -2...2)
                particles[i].y += Double.random(in: -2...2)
            }
            
            particles.removeAll { $0.opacity <= 0 }
            
            if particles.isEmpty {
                timer.invalidate()
            }
        }
    }
}

struct BackgroundParticle {
    var position: CGPoint
    var targetPosition: CGPoint
    var size: CGFloat
    var opacity: Double
    var duration: Double
}

struct Particle {
    var x: Double
    var y: Double
    var vx: Double
    var vy: Double
    var color: Color
    var opacity: Double
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    GameView()
}


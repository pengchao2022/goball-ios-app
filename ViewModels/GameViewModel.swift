import Foundation
import SwiftUI
import Combine

@MainActor
class GameViewModel: ObservableObject {
    @Published var game: GameModel
    @Published var comboCount: Int = 0
    @Published var showParticles: Bool = false
    @Published var particlePosition: CGPoint = .zero
    @Published var selectedBall: (row: Int, col: Int)? = nil
    
    private let ballColors: [BallColor] = BallColor.allCases
    var isProcessing: Bool = false
    
    init() {
        self.game = GameModel()
        setupGame()
    }
    
    // MARK: - 游戏初始化
    func setupGame() {
        game.score = 0
        comboCount = 0
        isProcessing = false
        selectedBall = nil
        
        for row in 0..<game.rows {
            for col in 0..<game.columns {
                let ballColor = ballColors.randomElement() ?? .red
                game.grid[row][col] = Ball(ballColor: ballColor, row: row, column: col)
            }
        }
        
        removeInitialMatches()
        
        // 播放背景音乐
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            SoundManager.shared.playBackgroundMusic()
        }
    }
    
    // MARK: - 移除初始匹配
    private func removeInitialMatches() {
        var hasMatches = true
        var attempts = 0
        let maxAttempts = 50
        
        while hasMatches && attempts < maxAttempts {
            attempts += 1
            let matches = findAllMatches()
            
            if !matches.isEmpty {
                for (row, col) in matches {
                    let newColor = ballColors.randomElement() ?? .red
                    game.grid[row][col] = Ball(ballColor: newColor, row: row, column: col)
                }
            } else {
                hasMatches = false
            }
        }
        
        game.score = 0
    }
    
    // MARK: - 交换球的位置
    func swapBalls(at position1: (row: Int, col: Int), with position2: (row: Int, col: Int)) {
        guard !isProcessing else { return }
        
        guard let ball1 = game.grid[position1.row][position1.col],
              let ball2 = game.grid[position2.row][position2.col],
              ball1.isActive, ball2.isActive else { return }
        
        let rowDiff = abs(position1.row - position2.row)
        let colDiff = abs(position1.col - position2.col)
        guard (rowDiff == 1 && colDiff == 0) || (rowDiff == 0 && colDiff == 1) else { return }
        
        let ballColor1 = ball1.ballColor
        let ballColor2 = ball2.ballColor
        
        let newBall1 = Ball(ballColor: ballColor1, row: position2.row, column: position2.col, isActive: true)
        let newBall2 = Ball(ballColor: ballColor2, row: position1.row, column: position1.col, isActive: true)
        
        game.grid[position1.row][position1.col] = newBall2
        game.grid[position2.row][position2.col] = newBall1
        
        isProcessing = true
        checkAndRemoveMatches()
    }
    
    // MARK: - 检查并消除匹配
    func checkAndRemoveMatches() {
        let matches = findAllMatches()
        
        if matches.isEmpty {
            isProcessing = false
            selectedBall = nil
            return
        }
        
        for (row, col) in matches {
            game.grid[row][col] = nil
        }
        
        let points = matches.count * 10
        game.score += points
        
        comboCount += 1
        
        showParticles = true
        if let first = matches.first {
            let col = CGFloat(first.1) * 50 + 25
            let row = CGFloat(first.0) * 50 + 25
            particlePosition = CGPoint(x: col, y: row)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.showParticles = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.comboCount = 0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.dropBalls()
        }
    }
    
    // MARK: - 查找所有匹配
    private func findAllMatches() -> [(Int, Int)] {
        var allMatched: [(Int, Int)] = []
        var matchedSet = Set<String>()
        
        func addMatch(row: Int, col: Int) {
            let key = "\(row),\(col)"
            if !matchedSet.contains(key) {
                matchedSet.insert(key)
                allMatched.append((row, col))
            }
        }
        
        // 水平匹配
        for row in 0..<game.rows {
            var col = 0
            while col < game.columns {
                guard let firstBall = game.grid[row][col], firstBall.isActive else {
                    col += 1
                    continue
                }
                
                var matchEnd = col + 1
                while matchEnd < game.columns {
                    if let nextBall = game.grid[row][matchEnd],
                       nextBall.isActive,
                       nextBall.ballColor == firstBall.ballColor {
                        matchEnd += 1
                    } else {
                        break
                    }
                }
                
                let count = matchEnd - col
                if count >= 3 {
                    for c in col..<matchEnd {
                        addMatch(row: row, col: c)
                    }
                }
                
                col = matchEnd
            }
        }
        
        // 垂直匹配
        for col in 0..<game.columns {
            var row = 0
            while row < game.rows {
                guard let firstBall = game.grid[row][col], firstBall.isActive else {
                    row += 1
                    continue
                }
                
                var matchEnd = row + 1
                while matchEnd < game.rows {
                    if let nextBall = game.grid[matchEnd][col],
                       nextBall.isActive,
                       nextBall.ballColor == firstBall.ballColor {
                        matchEnd += 1
                    } else {
                        break
                    }
                }
                
                let count = matchEnd - row
                if count >= 3 {
                    for r in row..<matchEnd {
                        addMatch(row: r, col: col)
                    }
                }
                
                row = matchEnd
            }
        }
        
        return allMatched
    }
    
    // MARK: - 球下落
    func dropBalls() {
        var hasChanged = false
        
        for col in 0..<game.columns {
            var writeRow = game.rows - 1
            
            for row in (0..<game.rows).reversed() {
                if let ball = game.grid[row][col], ball.isActive {
                    if row != writeRow {
                        game.grid[writeRow][col] = ball
                        game.grid[row][col] = nil
                        game.grid[writeRow][col]?.row = writeRow
                        hasChanged = true
                    }
                    writeRow -= 1
                }
            }
            
            if writeRow >= 0 {
                for row in (0...writeRow).reversed() {
                    if game.grid[row][col] == nil {
                        let ballColor = ballColors.randomElement() ?? .red
                        game.grid[row][col] = Ball(ballColor: ballColor, row: row, column: col)
                        hasChanged = true
                    }
                }
            }
        }
        
        if hasChanged {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.isProcessing = false
                self.checkAndRemoveMatches()
            }
        } else {
            isProcessing = false
            selectedBall = nil
        }
    }
    
    // MARK: - 重置游戏
    func resetGame() {
        SoundManager.shared.stopBackgroundMusic()
        setupGame()
        comboCount = 0
        isProcessing = false
        selectedBall = nil
        game.score = 0
    }
}


import Foundation
import SwiftUI

struct GameModel {
    // grid 是核心数据结构，使用二维数组存储 Ball
    var grid: [[Ball?]]
    var score: Int = 0
    let rows: Int
    let columns: Int
    
    init(rows: Int = 10, columns: Int = 6) {
        self.rows = rows
        self.columns = columns
        // 初始化一个空网格
        self.grid = Array(repeating: Array(repeating: nil, count: columns), count: rows)
    }
    
    /// 在模型层进行球的交换，确保逻辑统一
    mutating func swapBalls(at pos1: (row: Int, col: Int), with pos2: (row: Int, col: Int)) {
        // 确保坐标在合法范围内
        guard pos1.row >= 0 && pos1.row < rows && pos1.col >= 0 && pos1.col < columns,
              pos2.row >= 0 && pos2.row < rows && pos2.col >= 0 && pos2.col < columns else {
            return
        }
        
        // 提取球对象
        guard var ball1 = grid[pos1.row][pos1.col],
              var ball2 = grid[pos2.row][pos2.col] else { return }
        
        // 更新坐标属性（核心：保持 ID 不变，只改变位置属性）
        ball1.row = pos2.row
        ball1.column = pos2.col
        
        ball2.row = pos1.row
        ball2.column = pos1.col
        
        // 重新放回网格
        grid[pos1.row][pos1.col] = ball2
        grid[pos2.row][pos2.col] = ball1
    }
    
    /// 获取指定位置的球
    func getBall(at row: Int, col: Int) -> Ball? {
        guard row >= 0 && row < rows && col >= 0 && col < columns else { return nil }
        return grid[row][col]
    }
}


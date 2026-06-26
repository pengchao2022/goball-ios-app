import Foundation
import SwiftUI

struct Ball: Identifiable, Equatable, Hashable {
    let id = UUID()
    var ballColor: BallColor
    var row: Int
    var column: Int  
    var isActive: Bool = true
    
    var color: Color {
        return ballColor.color
    }
    
    static func == (lhs: Ball, rhs: Ball) -> Bool {
        return lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}


import SwiftUI

enum BallColor: String, CaseIterable {
    case red, blue, green, yellow, purple, orange
    
    var color: Color {
        switch self {
        case .red: return .red
        case .blue: return .blue
        case .green: return .green
        case .yellow: return .yellow
        case .purple: return .purple
        case .orange: return .orange
        }
    }
}


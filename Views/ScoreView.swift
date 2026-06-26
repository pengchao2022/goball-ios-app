import SwiftUI

struct ScoreView: View {
    let score: Int
    let combo: Int
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Score")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(score)")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            if combo > 1 {
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Hippp!!!")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("x\(combo)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .padding(.horizontal)
    }
}


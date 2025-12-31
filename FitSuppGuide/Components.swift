import SwiftUI
import Charts

// MARK: - Paywall Overlay
struct PaywallView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: 24) {
                HStack {
                    Spacer()
                    Button(action: { dismiss() }) {
                        closeButtonContent
                    }
                }
                
                Spacer()
                
                VStack(spacing: 16) {
                    Image(systemName: "award.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.white)
                        .frame(width: 100, height: 100)
                        .background(
                            LinearGradient(colors: [.appPrimary, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .cornerRadius(24)
                        .shadow(color: .appPrimary.opacity(0.4), radius: 20, x: 0, y: 10)
                    
                    Text("FitSupp PRO")
                        .font(.largeTitle)
                        .fontWeight(.heavy)
                        .foregroundColor(.white)
                    
                    Text("Unlock the ultimate toolkit for making smarter supplement decisions.")
                        .font(.body)
                        .foregroundColor(.appTextMuted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    FeatureRow(text: "Advanced Comparison Tables")
                    FeatureRow(text: "Detailed Radar Charts")
                    FeatureRow(text: "Full Expert Recommendations")
                    FeatureRow(text: "Support Independent Dev")
                }
                .padding()
                .background(Color.appSurface)
                .cornerRadius(20)
                
                Button(action: {
                    dataManager.upgradeToPro()
                    dismiss()
                }) {
                    Text("Unlock Forever $4.99")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.appPrimary)
                        .cornerRadius(16)
                }
                .shadow(color: .appPrimary.opacity(0.3), radius: 10, y: 5)
                
                HStack(spacing: 20) {
                    Button("Restore") { dataManager.restorePurchases(); dismiss() }
                    Button("Terms") {}
                    Button("Privacy") {}
                }
                .font(.caption)
                .foregroundColor(.appTextMuted)
                
                Spacer()
            }
            .padding()
        }
    }
    
    private var closeButtonContent: some View {
        Image(systemName: "xmark")
            .foregroundColor(.white)
            .padding(8)
            .background(Color.white.opacity(0.1))
            .clipShape(Circle())
    }
}

struct FeatureRow: View {
    let text: String
    var body: some View {
        HStack {
            Image(systemName: "checkmark")
                .font(.caption)
                .foregroundColor(.appPrimary)
                .padding(6)
                .background(Color.appPrimary.opacity(0.2))
                .clipShape(Circle())
            Text(text)
                .foregroundColor(.white)
                .font(.subheadline)
        }
    }
}

// MARK: - Radar Chart (Custom Shape)
struct RadarChart: View {
    let data: [Double] // 5 values: Speed, Cost, Evidence, Muscle, FatLoss
    let color: Color
    let showValues: Bool
    
    init(data: [Double], color: Color, showValues: Bool = true) {
        self.data = data
        self.color = color
        self.showValues = showValues
    }
    
    var body: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let radius = min(geometry.size.width, geometry.size.height) / 2 - 30
            
            ZStack {
                fillPath(center: center, radius: radius)
                strokePath(center: center, radius: radius)
                if showValues {
                    dataPoints(center: center, radius: radius)
                }
            }
        }
    }
    
    private func fillPath(center: CGPoint, radius: CGFloat) -> some View {
        Path { path in
            for (i, value) in data.enumerated() {
                let point = calculatePoint(index: i, value: value, center: center, radius: radius)
                if i == 0 {
                    path.move(to: point)
                } else {
                    path.addLine(to: point)
                }
            }
            path.closeSubpath()
        }
        .fill(color.opacity(0.3))
    }
    
    private func strokePath(center: CGPoint, radius: CGFloat) -> some View {
        Path { path in
            for (i, value) in data.enumerated() {
                let point = calculatePoint(index: i, value: value, center: center, radius: radius)
                if i == 0 {
                    path.move(to: point)
                } else {
                    path.addLine(to: point)
                }
            }
            path.closeSubpath()
        }
        .stroke(color, lineWidth: 2.5)
    }
    
    private func dataPoints(center: CGPoint, radius: CGFloat) -> some View {
        ForEach(Array(data.enumerated()), id: \.offset) { index, value in
            dataPoint(index: index, value: value, center: center, radius: radius)
        }
    }
    
    private func dataPoint(index: Int, value: Double, center: CGPoint, radius: CGFloat) -> some View {
        let angle = (Double(index) / Double(data.count)) * 2 * .pi - .pi / 2
        let pointRadius = radius * (value / 100.0)
        let x = center.x + CGFloat(cos(angle) * pointRadius)
        let y = center.y + CGFloat(sin(angle) * pointRadius)
        
        // Fixed offset distance from center for labels to avoid overlap
        let labelOffset = radius + 20
        
        return ZStack {
            // Data point
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: 1.5)
                        .frame(width: 8, height: 8)
                )
            
            // Value label - fixed position along axis
            Text("\(Int(value))")
                .font(.system(size: 8, weight: .semibold))
                .foregroundColor(color)
                .padding(.horizontal, 3)
                .padding(.vertical, 1)
                .background(valueLabelBackground)
                .position(
                    x: center.x + CGFloat(cos(angle) * labelOffset),
                    y: center.y + CGFloat(sin(angle) * labelOffset)
                )
        }
        .position(x: x, y: y)
    }
    
    private var valueLabelBackground: some View {
        Capsule()
            .fill(Color.appBackground.opacity(0.9))
            .overlay(
                Capsule()
                    .stroke(color, lineWidth: 1)
            )
    }
    
    private func calculatePoint(index: Int, value: Double, center: CGPoint, radius: CGFloat) -> CGPoint {
        let angle = (Double(index) / Double(data.count)) * 2 * .pi - .pi / 2
        let pointRadius = radius * (value / 100.0)
        return CGPoint(
            x: center.x + CGFloat(cos(angle) * pointRadius),
            y: center.y + CGFloat(sin(angle) * pointRadius)
        )
    }
}

// Background Grid for Radar
struct RadarGrid: View {
    let labels: [String]
    let showAxisLines: Bool
    
    init(labels: [String] = ["Speed", "Value", "Evidence", "Muscle", "Fat Loss"], showAxisLines: Bool = true) {
        self.labels = labels
        self.showAxisLines = showAxisLines
    }
    
    var body: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let radius = min(geometry.size.width, geometry.size.height) / 2 - 30
            
            ZStack {
                concentricCircles(center: center, radius: radius)
                if showAxisLines {
                    axisLines(center: center, radius: radius)
                }
                chartLabels(center: center, radius: radius)
            }
        }
    }
    
    private func concentricCircles(center: CGPoint, radius: CGFloat) -> some View {
        ForEach([0.2, 0.4, 0.6, 0.8, 1.0], id: \.self) { scale in
            Path { path in
                for i in 0..<5 {
                    let angle = (Double(i) / 5.0) * 2 * .pi - .pi / 2
                    let r = radius * scale
                    let point = calculateGridPoint(angle: angle, radius: r, center: center)
                    if i == 0 {
                        path.move(to: point)
                    } else {
                        path.addLine(to: point)
                    }
                }
                path.closeSubpath()
            }
            .stroke(Color.appSurfaceHighlight.opacity(0.3), lineWidth: 0.5)
        }
    }
    
    private func axisLines(center: CGPoint, radius: CGFloat) -> some View {
        Group {
            axisLine(index: 0, center: center, radius: radius)
            axisLine(index: 1, center: center, radius: radius)
            axisLine(index: 2, center: center, radius: radius)
            axisLine(index: 3, center: center, radius: radius)
            axisLine(index: 4, center: center, radius: radius)
        }
    }
    
    private func axisLine(index: Int, center: CGPoint, radius: CGFloat) -> some View {
        let angle = (Double(index) / 5.0) * 2 * .pi - .pi / 2
        let endPoint = calculateGridPoint(angle: angle, radius: radius, center: center)
        
        return Path { path in
            path.move(to: center)
            path.addLine(to: endPoint)
        }
        .stroke(Color.appSurfaceHighlight.opacity(0.2), lineWidth: 1)
    }
    
    private func chartLabels(center: CGPoint, radius: CGFloat) -> some View {
        Group {
            ForEach(Array(labels.indices), id: \.self) { index in
                chartLabel(
                    label: labels[index],
                    index: index,
                    total: labels.count,
                    center: center,
                    radius: radius
                )
            }
        }
    }
    
    private func chartLabel(label: String, index: Int, total: Int, center: CGPoint, radius: CGFloat) -> some View {
        let angle = (Double(index) / Double(total)) * 2 * .pi - .pi / 2
        let labelRadius = radius + 35
        let position = calculateGridPoint(angle: angle, radius: labelRadius, center: center)
        
        return Text(label)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(.white)
            .multilineTextAlignment(.center)
            .frame(width: 70)
            .position(x: position.x, y: position.y)
    }
    
    private func calculateGridPoint(angle: Double, radius: CGFloat, center: CGPoint) -> CGPoint {
        CGPoint(
            x: center.x + CGFloat(cos(angle) * Double(radius)),
            y: center.y + CGFloat(sin(angle) * Double(radius))
        )
    }
}


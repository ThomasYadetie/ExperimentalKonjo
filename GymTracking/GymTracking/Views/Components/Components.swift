import SwiftUI

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(AppTheme.textPrimary)
            Text(label)
                .font(.caption)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .glassCard()
    }
}

// MARK: - Macro Ring View
struct MacroRingView: View {
    let protein: Double
    let carbs: Double
    let fat: Double
    let size: CGFloat
    
    private var total: Double { protein + carbs + fat }
    
    var body: some View {
        ZStack {
            Circle().stroke(AppTheme.cardBackgroundLight, lineWidth: size * 0.1)
            if total > 0 {
                Circle()
                    .trim(from: 0, to: (protein + carbs + fat) / total)
                    .stroke(AppTheme.amber, style: StrokeStyle(lineWidth: size * 0.1, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Circle()
                    .trim(from: 0, to: (protein + carbs) / total)
                    .stroke(AppTheme.electricBlue, style: StrokeStyle(lineWidth: size * 0.1, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Circle()
                    .trim(from: 0, to: protein / total)
                    .stroke(AppTheme.neonGreen, style: StrokeStyle(lineWidth: size * 0.1, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
        }
        .frame(width: size, height: size)
        .animation(.easeInOut(duration: 0.8), value: total)
    }
}

// MARK: - Gradient Button
struct GradientButton: View {
    let title: String
    let icon: String
    let gradient: LinearGradient
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(title).fontWeight(.semibold)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(gradient)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.3), radius: 6, y: 3)
        }
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon).foregroundStyle(color)
            Text(title).font(.headline).foregroundStyle(AppTheme.textPrimary)
            Spacer()
        }
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.textMuted)
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(AppTheme.textSecondary)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(AppTheme.textMuted)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

// MARK: - Difficulty Badge (Numeric 1-10)
struct DifficultyBadge: View {
    let difficulty: String
    
    private var numericValue: Int {
        Int(difficulty) ?? 5
    }
    
    private var color: Color {
        switch numericValue {
        case 1...3: return AppTheme.neonGreen   // Easy
        case 4...6: return AppTheme.amber       // Medium
        case 7...8: return AppTheme.hotPink     // Hard
        case 9...10: return AppTheme.purple     // Extreme
        default: return AppTheme.textSecondary
        }
    }
    
    private var label: String {
        "\(difficulty)/10"
    }
    
    var body: some View {
        Text(label)
            .font(.caption2.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}

import SwiftUI

enum OrbitTheme {
    static let background = Color(red: 0.07, green: 0.08, blue: 0.10)
    static let surface = Color(red: 0.12, green: 0.13, blue: 0.16)
    static let elevated = Color(red: 0.16, green: 0.18, blue: 0.22)
    static let text = Color(red: 0.94, green: 0.95, blue: 0.96)
    static let muted = Color(red: 0.62, green: 0.66, blue: 0.72)
    static let accent = Color(red: 0.18, green: 0.73, blue: 0.52)
    static let warning = Color(red: 0.98, green: 0.70, blue: 0.25)
    static let danger = Color(red: 0.93, green: 0.30, blue: 0.34)
    static let info = Color(red: 0.25, green: 0.55, blue: 0.92)
}

struct OrbitCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(OrbitTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct StatusPill: View {
    var text: String
    var color: Color

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.18))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

extension CheckState {
    var title: String {
        switch self {
        case .passing: return "Passing"
        case .pending: return "Pending"
        case .failing: return "Failing"
        case .unknown: return "Unknown"
        }
    }

    var color: Color {
        switch self {
        case .passing: return OrbitTheme.accent
        case .pending: return OrbitTheme.warning
        case .failing: return OrbitTheme.danger
        case .unknown: return OrbitTheme.muted
        }
    }
}

extension ReviewState {
    var title: String {
        switch self {
        case .requested: return "Requested"
        case .approved: return "Approved"
        case .changesRequested: return "Changes"
        case .commented: return "Commented"
        case .none: return "None"
        }
    }
}

extension RepositoryHealth {
    var title: String {
        switch self {
        case .strong: return "Strong"
        case .watch: return "Watch"
        case .attention: return "Attention"
        }
    }

    var color: Color {
        switch self {
        case .strong: return OrbitTheme.accent
        case .watch: return OrbitTheme.warning
        case .attention: return OrbitTheme.danger
        }
    }
}


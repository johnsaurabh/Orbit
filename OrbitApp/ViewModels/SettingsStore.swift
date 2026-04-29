import Foundation

@MainActor
final class SettingsStore: ObservableObject {
    @Published var mode: OrbitMode
    @Published var tokenDraft: String
    @Published var lastError: String?

    private let tokenStore: TokenProviding

    init(tokenStore: TokenProviding) {
        self.tokenStore = tokenStore
        self.tokenDraft = tokenStore.token ?? ""
        self.mode = tokenStore.token == nil ? .demo : .live
    }

    func saveToken() {
        do {
            try tokenStore.save(token: tokenDraft.trimmingCharacters(in: .whitespacesAndNewlines))
            mode = tokenDraft.isEmpty ? .demo : .live
            lastError = nil
        } catch {
            lastError = error.localizedDescription
        }
    }

    func useDemoMode() {
        mode = .demo
    }
}


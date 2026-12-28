import ServiceManagement

@MainActor
final class LoginItem: ObservableObject {
    private let service = SMAppService.mainApp
    @Published private(set) var status = SMAppService.mainApp.status
    @Published private(set) var error: String?

    func configureDefault() {
        // On a fresh install, macOS can report a missing record as .notFound.
        if status == .notRegistered || status == .notFound {
            setEnabled(true)
        }
    }

    func refresh() {
        status = service.status
        if status == .enabled { error = nil }
    }

    func setEnabled(_ enabled: Bool) {
        error = nil
        do {
            if enabled {
                try service.register()
            } else {
                try service.unregister()
            }
        } catch {
            self.error = error.localizedDescription
        }
        refresh()
    }

    func openSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }
}

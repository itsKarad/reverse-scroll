import SwiftUI

struct SettingsView: View {
    @ObservedObject var monitor: ScrollMonitor
    @ObservedObject var login: LoginItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("To scroll down")
                .font(.headline)
            motionRow("Mouse wheel", icon: "computermouse", motion: $monitor.directions.mouse)
            motionRow("Trackpad", icon: "hand.draw", motion: $monitor.directions.trackpad)

            if monitor.status != .running {
                Divider()
                if monitor.status == .needsPermission {
                    Text("Allow Reverse Scroll in Accessibility to apply these directions.")
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Open Accessibility Settings…") {
                        let path = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
                        NSWorkspace.shared.open(URL(string: path)!)
                    }
                } else {
                    Text("Scroll control is unavailable. Retrying…")
                        .foregroundStyle(.secondary)
                }
            }

            Divider()
            HStack {
                Toggle("Launch at login", isOn: Binding(
                    get: { login.status == .enabled },
                    set: { login.setEnabled($0) }
                ))
                .toggleStyle(.checkbox)
                .disabled(login.status == .requiresApproval)
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .help("Quit Reverse Scroll")
            }
            if login.status == .requiresApproval || login.error != nil {
                Button("Review Login Items…") { login.openSettings() }
                    .help(login.error ?? "Allow Reverse Scroll to open at login")
            }
        }
        .frame(width: 260)
        .padding(16)
        .fixedSize()
    }

    private func motionRow(_ label: String, icon: String, motion: Binding<Motion>) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 18)
                .accessibilityHidden(true)
            Text(label)
            Spacer()
            Picker(label + " motion to scroll down", selection: motion) {
                Text("↓ Down").tag(Motion.down)
                Text("↑ Up").tag(Motion.up)
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .frame(width: 135)
        }
    }
}

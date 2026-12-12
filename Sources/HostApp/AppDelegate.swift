import Cocoa
import FinderSync

@main
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow?
    private var statusLabel: NSTextField?

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 210),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        win.title = "CopyPath para Finder"
        win.center()

        let container = NSStackView()
        container.orientation = .vertical
        container.alignment = .leading
        container.spacing = 12
        container.edgeInsets = NSEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        container.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = NSTextField(labelWithString: "Extensión de Finder: Copiar ruta")
        titleLabel.font = NSFont.boldSystemFont(ofSize: 15)

        let descLabel = NSTextField(wrappingLabelWithString:
            "Añade «Copiar ruta» al menú de clic derecho en Finder:\n" +
            "• 1 archivo o carpeta → copia su ruta completa.\n" +
            "• Varios seleccionados → lista separada por salto de línea.\n" +
            "• Espacio vacío → ruta de la carpeta actual."
        )
        descLabel.font = NSFont.systemFont(ofSize: 12)
        descLabel.textColor = .secondaryLabelColor

        let status = NSTextField(labelWithString: "")
        status.font = NSFont.systemFont(ofSize: 12, weight: .medium)
        self.statusLabel = status

        let buttonRow = NSStackView()
        buttonRow.orientation = .horizontal
        buttonRow.spacing = 10

        let openSettingsBtn = NSButton(
            title: "Abrir ajustes de extensiones",
            target: self,
            action: #selector(openExtensionSettings)
        )
        openSettingsBtn.bezelStyle = .rounded

        let refreshBtn = NSButton(
            title: "Actualizar estado",
            target: self,
            action: #selector(updateStatus)
        )
        refreshBtn.bezelStyle = .rounded

        buttonRow.addArrangedSubview(openSettingsBtn)
        buttonRow.addArrangedSubview(refreshBtn)

        container.addArrangedSubview(titleLabel)
        container.addArrangedSubview(descLabel)
        container.addArrangedSubview(status)
        container.addArrangedSubview(buttonRow)

        let contentView = NSView(frame: win.contentRect(forFrameRect: win.frame))
        contentView.addSubview(container)
        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: contentView.topAnchor),
            container.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
        ])

        win.contentView = contentView
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        self.window = win

        updateStatus()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    @objc private func openExtensionSettings() {
        FIFinderSyncController.showExtensionManagementInterface()
    }

    @objc private func updateStatus() {
        let enabled = FIFinderSyncController.isExtensionEnabled
        statusLabel?.stringValue = enabled
            ? "Estado: Activada en Finder"
            : "Estado: Desactivada — actívala en Ajustes del Sistema"
        statusLabel?.textColor = enabled ? .systemGreen : .systemOrange
    }
}

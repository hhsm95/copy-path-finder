import Cocoa
import FinderSync

class FinderSync: FIFinderSync {
    override init() {
        super.init()
        FIFinderSyncController.default().directoryURLs = [URL(fileURLWithPath: "/")]
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        let menu = NSMenu(title: "")
        let controller = FIFinderSyncController.default()
        let icon = menuIcon(symbolName: "doc.on.clipboard", description: "Copiar ruta")
        let warpItem = NSMenuItem(
            title: "Abrir en Warp",
            action: #selector(openInWarp(_:)),
            keyEquivalent: ""
        )
        warpItem.image = menuIcon(symbolName: "terminal", description: "Abrir en Warp")

        switch menuKind {
        case .contextualMenuForItems:
            let count = controller.selectedItemURLs()?.count ?? 0
            let title = count > 1 ? "Copiar rutas (\(count))" : "Copiar ruta"
            let item = NSMenuItem(
                title: title,
                action: #selector(copySelectedPaths(_:)),
                keyEquivalent: ""
            )
            item.image = icon
            menu.addItem(item)
            menu.addItem(warpItem)
            return menu

        case .contextualMenuForContainer, .contextualMenuForSidebar:
            let title = "Copiar ruta de la carpeta"
            let item = NSMenuItem(
                title: title,
                action: #selector(copyContainerPath(_:)),
                keyEquivalent: ""
            )
            item.image = icon
            menu.addItem(item)
            menu.addItem(warpItem)
            return menu

        case .toolbarItemMenu:
            let item = NSMenuItem(
                title: "Copiar ruta",
                action: #selector(copySmartPath(_:)),
                keyEquivalent: ""
            )
            item.image = icon
            menu.addItem(item)
            menu.addItem(warpItem)
            return menu

        @unknown default:
            return nil
        }
    }

    private var isDarkMode: Bool {
        if let style = UserDefaults.standard.string(forKey: "AppleInterfaceStyle") {
            return style.caseInsensitiveCompare("Dark") == .orderedSame
        }
        return NSApp?.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
    }

    private func menuIcon(symbolName: String, description: String) -> NSImage? {
        let tintColor: NSColor = isDarkMode
            ? NSColor(white: 0.92, alpha: 1.0)
            : NSColor(white: 0.15, alpha: 1.0)

        let config = NSImage.SymbolConfiguration(pointSize: 13, weight: .regular)
        guard let symbol = NSImage(
            systemSymbolName: symbolName,
            accessibilityDescription: description
        )?.withSymbolConfiguration(config) else {
            return nil
        }

        let targetSize = NSSize(width: 16, height: 16)
        let rendered = NSImage(size: targetSize, flipped: false) { rect in
            let symSize = symbol.size
            let scale = min(rect.width / symSize.width, rect.height / symSize.height)
            let drawSize = NSSize(width: symSize.width * scale, height: symSize.height * scale)
            let drawOrigin = NSPoint(
                x: (rect.width - drawSize.width) / 2,
                y: (rect.height - drawSize.height) / 2
            )
            symbol.draw(in: NSRect(origin: drawOrigin, size: drawSize))
            tintColor.set()
            rect.fill(using: .sourceAtop)
            return true
        }
        rendered.isTemplate = false
        return rendered
    }

    @objc func copySelectedPaths(_ sender: AnyObject?) {
        let controller = FIFinderSyncController.default()
        if let selected = controller.selectedItemURLs(), !selected.isEmpty {
            copyToClipboard(urls: selected)
        } else if let target = controller.targetedURL() {
            copyToClipboard(urls: [target])
        }
    }

    @objc func copyContainerPath(_ sender: AnyObject?) {
        guard let target = FIFinderSyncController.default().targetedURL() else {
            return
        }
        copyToClipboard(urls: [target])
    }

    @objc func copySmartPath(_ sender: AnyObject?) {
        copySelectedPaths(sender)
    }

    @objc func openInWarp(_ sender: AnyObject?) {
        guard let directory = targetDirectory() else {
            return
        }
        var components = URLComponents()
        components.scheme = "warp"
        components.host = "action"
        components.path = "/new_tab"
        components.queryItems = [URLQueryItem(name: "path", value: directory.path)]
        guard let url = components.url else {
            return
        }
        NSWorkspace.shared.open(url)
    }

    /// Directorio donde abrir la terminal: la carpeta seleccionada, la carpeta
    /// que contiene el archivo seleccionado o, sin selección, la carpeta actual.
    private func targetDirectory() -> URL? {
        let controller = FIFinderSyncController.default()
        guard let item = controller.selectedItemURLs()?.first ?? controller.targetedURL() else {
            return nil
        }
        let isDirectory = item.hasDirectoryPath
            || ((try? item.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory ?? false)
        return isDirectory ? item : item.deletingLastPathComponent()
    }

    private func copyToClipboard(urls: [URL]) {
        let text = urls.map { $0.path }.joined(separator: "\n")
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }
}

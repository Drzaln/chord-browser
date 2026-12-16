import AppKit
import Foundation
import WebKit

/// The open-panel choices a page's file input asks for.
///
/// WebKit on macOS hands file uploads to the UI delegate
/// (`webView(_:runOpenPanelWith:initiatedByFrame:completionHandler:)`); a
/// delegate that does not implement it makes the click behave as if the user
/// pressed Cancel (WKUIDelegate.h). `allowsMultipleSelection` and
/// `allowsDirectories` are the only public knobs `WKOpenPanelParameters`
/// exposes on macOS.
struct FileUploadPanelConfiguration: Equatable {
    let allowsMultipleSelection: Bool
    let allowsDirectories: Bool

    init(allowsMultipleSelection: Bool = false, allowsDirectories: Bool = false) {
        self.allowsMultipleSelection = allowsMultipleSelection
        self.allowsDirectories = allowsDirectories
    }

    @MainActor
    init(parameters: WKOpenPanelParameters) {
        self.init(
            allowsMultipleSelection: parameters.allowsMultipleSelection,
            allowsDirectories: parameters.allowsDirectories
        )
    }

    @MainActor
    func apply(to panel: NSOpenPanel) {
        panel.allowsMultipleSelection = allowsMultipleSelection
        // `webkitdirectory` asks for a folder, not a file: choose one or the
        // other, never both.
        panel.canChooseDirectories = allowsDirectories
        panel.canChooseFiles = !allowsDirectories
        panel.canCreateDirectories = false
    }
}

/// Presents the native file panel for a website's file input.
@MainActor
enum FileUploadPanel {
    static func present(
        _ parameters: WKOpenPanelParameters,
        for webView: WKWebView,
        completionHandler: @escaping @MainActor ([URL]?) -> Void
    ) {
        present(
            FileUploadPanelConfiguration(parameters: parameters),
            in: webView.window,
            completionHandler: completionHandler
        )
    }

    /// Split out so the configuration and sheet route stay testable without a
    /// `WKOpenPanelParameters`, which has no public initializer.
    static func present(
        _ configuration: FileUploadPanelConfiguration,
        in window: NSWindow?,
        completionHandler: @escaping @MainActor ([URL]?) -> Void
    ) {
        let panel = NSOpenPanel()
        configuration.apply(to: panel)
        let finish: @MainActor (NSApplication.ModalResponse) -> Void = { response in
            let urls = response == .OK ? panel.urls : []
            completionHandler(urls.isEmpty ? nil : urls)
        }
        if let window {
            panel.beginSheetModal(for: window, completionHandler: finish)
        } else {
            finish(panel.runModal())
        }
    }
}

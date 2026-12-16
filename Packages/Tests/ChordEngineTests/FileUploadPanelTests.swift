import AppKit
import Foundation
import Testing
import WebKit

@testable import ChordEngine

/// File inputs were dead: WebKit on macOS treats an unimplemented
/// `runOpenPanelWith` delegate method as Cancel, so LocalSend, Instagram web
/// and every other upload did nothing. These pin the delegate hook and the
/// panel it builds.
@Suite("File upload panel")
@MainActor
struct FileUploadPanelTests {
    private let runOpenPanel = NSSelectorFromString(
        "webView:runOpenPanelWithParameters:initiatedByFrame:completionHandler:"
    )

    private func makeEngine() -> WebKitEngine {
        WebKitEngine(configuration: EngineConfiguration(
            faviconCacheDirectory: URL(fileURLWithPath: "/tmp/engine-tests")
        ))
    }

    @Test("The coordinator answers WebKit's file panel request and the pane delegate forwards it")
    func runOpenPanelReachesTheCoordinator() {
        let engine = makeEngine()
        let coordinator = NavigationCoordinator(engine: engine)
        let webView = WKWebView(frame: .zero)
        let delegate = PaneUIDelegate(coordinator: coordinator, webView: webView)

        #expect(coordinator.responds(to: runOpenPanel))
        #expect(delegate.responds(to: runOpenPanel))
        #expect(delegate.forwardingTarget(for: runOpenPanel) as? NavigationCoordinator === coordinator)
    }

    @Test("A plain file input opens a single-file panel")
    func singleFilePanel() {
        let configuration = FileUploadPanelConfiguration()
        let panel = NSOpenPanel()
        configuration.apply(to: panel)

        #expect(configuration == FileUploadPanelConfiguration(
            allowsMultipleSelection: false, allowsDirectories: false
        ))
        #expect(!panel.allowsMultipleSelection)
        #expect(panel.canChooseFiles)
        #expect(!panel.canChooseDirectories)
        #expect(!panel.canCreateDirectories)
    }

    @Test("A multiple file input allows several files")
    func multipleFilesPanel() {
        let configuration = FileUploadPanelConfiguration(
            allowsMultipleSelection: true, allowsDirectories: false
        )
        let panel = NSOpenPanel()
        configuration.apply(to: panel)

        #expect(panel.allowsMultipleSelection)
        #expect(panel.canChooseFiles)
        #expect(!panel.canChooseDirectories)
    }

    @Test("A directory input chooses folders, not files")
    func directoryPanel() {
        let configuration = FileUploadPanelConfiguration(
            allowsMultipleSelection: false, allowsDirectories: true
        )
        let panel = NSOpenPanel()
        configuration.apply(to: panel)

        #expect(panel.canChooseDirectories)
        #expect(!panel.canChooseFiles)
    }
}

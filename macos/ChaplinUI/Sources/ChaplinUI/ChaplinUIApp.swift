import SwiftUI

@main
struct ChaplinUIApp: App {
    @StateObject private var backend = ChaplinBackend()
    @State private var showLog = false

    var body: some Scene {
        WindowGroup {
            ContentView(
                isRunning: $backend.isRunning,
                statusMessage: backend.statusMessage,
                startAction: backend.start,
                stopAction: backend.stop,
                showLog: $showLog,
                logs: backend.logs
            )
            .frame(minWidth: 640, minHeight: 420)
            .preferredColorScheme(.dark)
            .sheet(isPresented: $showLog) {
                LogView(logs: backend.logs)
                    .frame(minWidth: 620, minHeight: 360)
            }
            .onDisappear {
                backend.stop()
            }
        }
        .windowStyle(.hiddenTitleBar)
        .windowToolbarStyle(.unified)
    }
}

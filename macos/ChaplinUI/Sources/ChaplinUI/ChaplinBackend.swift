import Foundation
import SwiftUI

final class ChaplinBackend: ObservableObject {
    @Published var isRunning: Bool = false
    @Published var statusMessage: String = "Ready to start"
    @Published var logs: [String] = []

    private var process: Process?
    private var stdoutPipe: Pipe?
    private var stderrPipe: Pipe?

    func start() {
        guard !isRunning else { return }
        statusMessage = "Launching bundled Python runtime..."

        let process = Process()
        process.executableURL = Bundle.main.url(forResource: "Chaplin", withExtension: nil)
        process.arguments = []

        let stdoutPipe = Pipe()
        let stderrPipe = Pipe()
        process.standardOutput = stdoutPipe
        process.standardError = stderrPipe

        stdoutPipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            self?.appendLog(handle.availableData)
        }

        stderrPipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            self?.appendLog(handle.availableData)
        }

        do {
            try process.run()
            self.process = process
            self.stdoutPipe = stdoutPipe
            self.stderrPipe = stderrPipe
            DispatchQueue.main.async {
                withAnimation {
                    self.isRunning = true
                    self.statusMessage = "Auto-AVSR pipeline active"
                }
            }
        } catch {
            DispatchQueue.main.async {
                self.statusMessage = "Failed to launch backend: \(error.localizedDescription)"
            }
        }
    }

    func stop() {
        guard let process else { return }
        process.terminate()
        process.waitUntilExit()
        DispatchQueue.main.async {
            withAnimation {
                self.isRunning = false
                self.statusMessage = "Capture stopped"
            }
        }
        stdoutPipe?.fileHandleForReading.readabilityHandler = nil
        stderrPipe?.fileHandleForReading.readabilityHandler = nil
        stdoutPipe = nil
        stderrPipe = nil
        self.process = nil
    }

    private func appendLog(_ data: Data) {
        guard !data.isEmpty, let line = String(data: data, encoding: .utf8) else { return }
        DispatchQueue.main.async {
            self.logs.append(contentsOf: line.split(separator: "\n").map(String.init))
            if self.logs.count > 500 {
                self.logs.removeFirst(self.logs.count - 500)
            }
        }
    }
}

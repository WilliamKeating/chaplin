import SwiftUI

struct ContentView: View {
    @Binding var isRunning: Bool
    let statusMessage: String
    let startAction: () -> Void
    let stopAction: () -> Void
    @Binding var showLog: Bool
    let logs: [String]

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.black, Color(red: 0.08, green: 0.13, blue: 0.21)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                header
                statusCard
                controls
                Spacer()
                footer
            }
            .padding(28)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.teal)
            VStack(alignment: .leading, spacing: 4) {
                Text("Chaplin Studio")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                Text("Swift-native controller for the Auto-AVSR pipeline")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            TagView(text: isRunning ? "Live" : "Idle", color: isRunning ? .green : .gray)
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Status")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(.secondary)
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(isRunning ? "Capture running" : "Capture stopped")
                        .font(.system(.title3, design: .rounded, weight: .semibold))
                    Text(statusMessage)
                        .foregroundStyle(.secondary)
                        .font(.system(.subheadline, design: .rounded))
                        .lineLimit(2)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 12) {
                    Button(action: startAction) {
                        Label("Start", systemImage: "play.fill")
                            .frame(width: 120)
                    }
                    .buttonStyle(PrimaryButtonStyle(fill: LinearGradient(colors: [.green, .teal], startPoint: .top, endPoint: .bottom)))
                    .disabled(isRunning)

                    Button(action: stopAction) {
                        Label("Stop", systemImage: "stop.fill")
                            .frame(width: 120)
                    }
                    .buttonStyle(PrimaryButtonStyle(fill: LinearGradient(colors: [.red, .pink], startPoint: .top, endPoint: .bottom)))
                    .disabled(!isRunning)
                }
            }
            .padding()
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(.white.opacity(0.04), lineWidth: 1)
            )
        }
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Controls")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Button(action: { showLog = true }) {
                    Label("Open Live Log", systemImage: "doc.text.magnifyingglass")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle(fill: LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing)))

                Button(action: stopAction) {
                    Label("Force Quit", systemImage: "bolt.horizontal.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.gray)
                .disabled(!isRunning)
            }
        }
    }

    private var footer: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Backend bridge")
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text("Wraps the bundled Python runtime and Auto-AVSR configs shipped in the app.")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 8) {
                Text("Live events")
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text("\(logs.count) entries")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct TagView: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(.caption, design: .rounded, weight: .semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.2), in: Capsule())
            .foregroundColor(color)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    let fill: LinearGradient

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, design: .rounded, weight: .semibold))
            .padding(.vertical, 12)
            .padding(.horizontal, 18)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(fill)
                    .opacity(configuration.isPressed ? 0.8 : 1.0)
            )
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 10)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
    }
}

struct LogView: View {
    let logs: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "terminal.fill")
                Text("Live Log")
                    .font(.system(.headline, design: .rounded, weight: .bold))
                Spacer()
            }
            .foregroundColor(.primary)
            .padding(.bottom, 6)

            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(logs.indices, id: \.self) { index in
                        Text(logs[index])
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.black.opacity(0.05))
            )
        }
        .padding()
    }
}

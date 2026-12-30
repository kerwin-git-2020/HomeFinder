import SwiftUI

/// A microphone button that dictates speech into a bound text field.
/// While recording it appends the live transcript after the existing text.
struct DictationButton: View {
    @Binding var text: String
    /// Optional label shown while idle (e.g. "Speak the location").
    var idlePrompt: String?

    @StateObject private var speech = SpeechRecognizer()
    @State private var basePrefix = ""
    @State private var showingPermissionAlert = false

    var body: some View {
        HStack(spacing: 10) {
            Button {
                Task { await handleTap() }
            } label: {
                Image(systemName: speech.isRecording ? "stop.circle.fill" : "mic.circle.fill")
                    .font(.title2)
                    .symbolEffect(.pulse, isActive: speech.isRecording)
                    .foregroundStyle(speech.isRecording ? .red : .tint)
            }
            .buttonStyle(.plain)

            if speech.isRecording {
                Text("Listening… tap to stop")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if let idlePrompt {
                Text(idlePrompt)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .onChange(of: speech.transcript) { _, newValue in
            guard speech.isRecording else { return }
            let separator = basePrefix.isEmpty ? "" : " "
            text = newValue.isEmpty ? basePrefix : basePrefix + separator + newValue
        }
        .onChange(of: speech.errorMessage) { _, newValue in
            showingPermissionAlert = newValue != nil
        }
        .onDisappear { speech.stop() }
        .alert("Can't start dictation", isPresented: $showingPermissionAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(speech.errorMessage ?? "")
        }
    }

    private func handleTap() async {
        if speech.isRecording {
            speech.stop()
            return
        }
        guard await speech.requestAuthorization() else {
            showingPermissionAlert = true
            return
        }
        basePrefix = text.trimmingCharacters(in: .whitespacesAndNewlines)
        speech.start()
    }
}

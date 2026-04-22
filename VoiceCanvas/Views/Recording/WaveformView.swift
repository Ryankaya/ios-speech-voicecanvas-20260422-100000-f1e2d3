import SwiftUI

struct WaveformView: View {
    let audioLevel: Float
    let isRecording: Bool

    private let barCount = 32
    @State private var phases: [Double] = Array(repeating: 0, count: 32)
    @State private var animationTimer: Timer?

    var body: some View {
        HStack(alignment: .center, spacing: 3) {
            ForEach(0..<barCount, id: \.self) { index in
                RoundedRectangle(cornerRadius: 3)
                    .fill(barGradient(at: index))
                    .frame(width: 5, height: barHeight(at: index))
                    .animation(.easeInOut(duration: 0.08), value: audioLevel)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 80)
        .onChange(of: isRecording) { _, active in
            active ? startAnimation() : stopAnimation()
        }
        .onDisappear { stopAnimation() }
    }

    private func barHeight(at index: Int) -> CGFloat {
        let base: CGFloat = 4
        guard isRecording else { return base }
        let maxExtra: CGFloat = 64
        let level = CGFloat(audioLevel)
        let phase = phases[safe: index] ?? 0
        let wave = CGFloat((sin(phase + Double(index) * 0.45) + 1) / 2)
        return max(base, base + maxExtra * level * wave)
    }

    private func barGradient(at index: Int) -> LinearGradient {
        let mid = barCount / 2
        let distance = abs(index - mid)
        let normalized = Double(distance) / Double(mid)
        let opacity = isRecording ? 1.0 - normalized * 0.5 : 0.2
        return LinearGradient(
            colors: [Color.indigo.opacity(opacity), Color.purple.opacity(opacity * 0.7)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func startAnimation() {
        phases = (0..<barCount).map { Double($0) * 0.35 }
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            for i in phases.indices { phases[i] += 0.18 }
        }
    }

    private func stopAnimation() {
        animationTimer?.invalidate()
        animationTimer = nil
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

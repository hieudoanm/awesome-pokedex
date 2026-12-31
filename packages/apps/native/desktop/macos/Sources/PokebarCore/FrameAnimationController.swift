import AppKit

@MainActor
public final class FrameAnimationController {
    private let frameInterval: TimeInterval
    private let applyFrame: (NSImage) -> Void
    private var frames: [NSImage] = []
    private var index = 0
    private var animationTask: Task<Void, Never>?

    public init(
        frameInterval: TimeInterval = 0.14,
        applyFrame: @escaping (NSImage) -> Void
    ) {
        self.frameInterval = frameInterval
        self.applyFrame = applyFrame
    }

    public func update(frames newFrames: [NSImage]) {
        frames = newFrames
        index = 0
        if let first = frames.first { applyFrame(first) }
        restart()
    }

    public func stop() {
        animationTask?.cancel()
        animationTask = nil
    }

    private func restart() {
        stop()
        guard frames.count > 1,
              !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        else { return }

        let nanoseconds = UInt64(frameInterval * 1_000_000_000)
        animationTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: nanoseconds)
                guard !Task.isCancelled, let self else { return }
                if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
                    if let first = frames.first { applyFrame(first) }
                    stop()
                    return
                }
                advance()
            }
        }
    }

    private func advance() {
        guard !frames.isEmpty else { return }
        index = (index + 1) % frames.count
        applyFrame(frames[index])
    }
}

import AppKit
import QuartzCore

@MainActor
public final class SpriteAnimator {
    private weak var view: NSView?
    private let idleAnimationKey = "pokedex.sprite.idle"
    private let popAnimationKey = "pokedex.sprite.pop"

    public init(view: NSView) {
        self.view = view
        view.wantsLayer = true
    }

    public func startIdleAnimation() {
        guard let layer = view?.layer else { return }
        guard !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else {
            stop()
            return
        }
        guard layer.animation(forKey: idleAnimationKey) == nil else { return }

        let animation = CAKeyframeAnimation(keyPath: "transform.translation.y")
        animation.values = [0, -4, 0, 3, 0]
        animation.keyTimes = [0, 0.25, 0.5, 0.75, 1]
        animation.duration = 2.8
        animation.repeatCount = .infinity
        animation.timingFunctions = Array(
            repeating: CAMediaTimingFunction(name: .easeInEaseOut),
            count: 4
        )
        layer.add(animation, forKey: idleAnimationKey)
    }

    public func playSelectionAnimation() {
        guard let layer = view?.layer,
              !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        else { return }

        let animation = CAKeyframeAnimation(keyPath: "opacity")
        animation.values = [0.35, 1]
        animation.keyTimes = [0, 1]
        animation.duration = 0.36
        animation.timingFunction = CAMediaTimingFunction(name: .easeOut)
        layer.removeAnimation(forKey: popAnimationKey)
        layer.add(animation, forKey: popAnimationKey)
    }

    public func stop() {
        view?.layer?.removeAnimation(forKey: idleAnimationKey)
        view?.layer?.removeAnimation(forKey: popAnimationKey)
    }
}

import AppKit

@MainActor
public final class DockTerminationController {
    public private(set) var explicitTerminationApproved = false

    public init() {}

    public func approveTermination() {
        explicitTerminationApproved = true
    }

    public func terminationReply(
        currentAppleEvent: NSAppleEventDescriptor? =
            NSAppleEventManager.shared().currentAppleEvent,
        senderBundleIdentifier: (pid_t) -> String? = {
            NSRunningApplication(processIdentifier: $0)?.bundleIdentifier
        }
    ) -> NSApplication.TerminateReply {
        guard !explicitTerminationApproved else { return .terminateNow }
        return isDockQuitEvent(
            currentAppleEvent,
            senderBundleIdentifier: senderBundleIdentifier
        ) ? .terminateCancel : .terminateNow
    }

    public func isDockQuitEvent(
        _ event: NSAppleEventDescriptor?,
        senderBundleIdentifier: (pid_t) -> String? = {
            NSRunningApplication(processIdentifier: $0)?.bundleIdentifier
        }
    ) -> Bool {
        guard let event,
              event.eventClass == kCoreEventClass,
              event.eventID == kAEQuitApplication,
              event.attributeDescriptor(forKeyword: kAEQuitReason) == nil,
              event.paramDescriptor(forKeyword: kAEQuitReason) == nil,
              let pidDescriptor =
              event.attributeDescriptor(forKeyword: keySenderPIDAttr)
                  ?? event.paramDescriptor(forKeyword: keySenderPIDAttr),
              let pid = senderPID(from: pidDescriptor) else { return false }
        return senderBundleIdentifier(pid) == "com.apple.dock"
    }

    private func senderPID(from descriptor: NSAppleEventDescriptor) -> pid_t? {
        // Recent macOS versions can deliver keySenderPIDAttr as typeUInt32
        // ('magn') rather than typeSInt32. Numeric Apple Event payloads use the
        // host byte order, so copy the raw bytes instead of relying on coercion.
        var pid: pid_t = 0
        let data = descriptor.data
        let copyCount = min(data.count, MemoryLayout<pid_t>.size)
        guard copyCount > 0 else { return nil }
        data.withUnsafeBytes { source in
            withUnsafeMutableBytes(of: &pid) { destination in
                guard let sourceBase = source.baseAddress,
                      let destinationBase = destination.baseAddress else { return }
                memcpy(destinationBase, sourceBase, copyCount)
            }
        }
        guard validPID(Int64(pid)) else { return nil }
        return pid
    }

    private func validPID(_ value: Int64) -> Bool {
        value > 0 && value <= 1_000_000
    }
}

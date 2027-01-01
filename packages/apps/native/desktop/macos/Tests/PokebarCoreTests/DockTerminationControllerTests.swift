import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class DockTerminationControllerTests: XCTestCase {
    func testOrdinaryTerminationIsAllowed() {
        let controller = DockTerminationController()
        XCTAssertEqual(
            controller.terminationReply(currentAppleEvent: nil),
            .terminateNow
        )
    }

    func testExplicitlyApprovedTerminationIsAllowed() {
        let controller = DockTerminationController()
        controller.approveTermination()
        XCTAssertTrue(controller.explicitTerminationApproved)
        XCTAssertEqual(
            controller.terminationReply(currentAppleEvent: nil),
            .terminateNow
        )
    }

    func testDockQuitEventIsDetectedBySenderBundleIdentifier() {
        let controller = DockTerminationController()
        let event = makeQuitEvent(pid: 123)
        XCTAssertTrue(controller.isDockQuitEvent(event) { pid in
            XCTAssertEqual(pid, 123)
            return "com.apple.dock"
        })
        XCTAssertEqual(
            controller.terminationReply(currentAppleEvent: event) { _ in "com.apple.dock" },
            .terminateCancel
        )
        XCTAssertEqual(
            controller.terminationReply(currentAppleEvent: event) { _ in "com.apple.finder" },
            .terminateNow
        )
    }

    func testMagnitudeSenderPIDDescriptorReadsHostOrderRawData() throws {
        let controller = DockTerminationController()
        let event = makeQuitEvent(pid: nil)
        let descriptor = try XCTUnwrap(NSAppleEventDescriptor(
            descriptorType: typeUInt32,
            data: Data([123, 0, 0, 0])
        ))
        event.setParam(descriptor, forKeyword: AEKeyword(keySenderPIDAttr))
        XCTAssertTrue(controller.isDockQuitEvent(event) { pid in
            XCTAssertEqual(pid, 123)
            return "com.apple.dock"
        })
    }

    func testNonDockSenderAndMissingSenderAreNotDockQuits() {
        let controller = DockTerminationController()
        XCTAssertFalse(controller.isDockQuitEvent(makeQuitEvent(pid: 123)) { _ in "com.apple.finder" })
        XCTAssertFalse(controller.isDockQuitEvent(makeQuitEvent(pid: 0)) { _ in "com.apple.dock" })
        XCTAssertFalse(controller.isDockQuitEvent(makeQuitEvent(pid: nil)) { _ in "com.apple.dock" })
    }

    func testQuitReasonAndMissingEventAreNotDockQuits() {
        let controller = DockTerminationController()
        XCTAssertFalse(controller.isDockQuitEvent(nil) { _ in "com.apple.dock" })
        let event = makeQuitEvent(pid: 123)
        event.setParam(
            NSAppleEventDescriptor(int32: Int32(kAELogOut)),
            forKeyword: AEKeyword(kAEQuitReason)
        )
        XCTAssertFalse(controller.isDockQuitEvent(event) { _ in "com.apple.dock" })
    }

    func testDefaultSenderLookupDoesNotIdentifyCurrentProcessAsDock() {
        let controller = DockTerminationController()
        let pid = pid_t(ProcessInfo.processInfo.processIdentifier)
        XCTAssertFalse(controller.isDockQuitEvent(makeQuitEvent(pid: pid)))
    }

    func testDefaultTerminationSenderLookupAllowsNonDockQuit() {
        let controller = DockTerminationController()
        let pid = pid_t(ProcessInfo.processInfo.processIdentifier)
        XCTAssertEqual(
            controller.terminationReply(currentAppleEvent: makeQuitEvent(pid: pid)),
            .terminateNow
        )
    }

    private func makeQuitEvent(pid: pid_t?) -> NSAppleEventDescriptor {
        let event = NSAppleEventDescriptor(
            eventClass: AEEventClass(kCoreEventClass),
            eventID: AEEventID(kAEQuitApplication),
            targetDescriptor: nil,
            returnID: 0,
            transactionID: 0
        )
        if let pid {
            event.setParam(
                NSAppleEventDescriptor(int32: pid),
                forKeyword: AEKeyword(keySenderPIDAttr)
            )
        }
        return event
    }
}

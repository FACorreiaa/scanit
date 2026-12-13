import Foundation
import Testing
@testable import scanit

/// Which barcode in the camera picture counts as a scan (BACKLOG ADD-001).
struct BarcodeGateTests {
    private let start = Date(timeIntervalSinceReferenceDate: 0)
    private let milk = "5601234567892"
    private let bread = "4006381333931"

    private func at(_ seconds: TimeInterval) -> Date { start.addingTimeInterval(seconds) }

    private func code(_ payload: String, _ distance: Double = 10) -> BarcodeGate.Visible {
        BarcodeGate.Visible(payload: payload, distance: distance)
    }

    /// A gate that has just taken the milk, with the milk still in view.
    private func gateAfterMilk() -> BarcodeGate {
        var gate = BarcodeGate()
        #expect(gate.next(visible: [code(milk)], isPaused: false, now: at(0)) == milk)
        gate.markHandled(milk)
        return gate
    }

    @Test func emitsACodeInView() {
        var gate = BarcodeGate()
        #expect(gate.next(visible: [], isPaused: false, now: at(0)) == nil)
        #expect(gate.next(visible: [code(milk)], isPaused: false, now: at(1)) == milk)
    }

    /// The supermarket bug: VisionKit reports a code once, so one seen while a sheet was up was lost.
    @Test func aCodeSeenWhilePausedIsEmittedOnResume() {
        var gate = gateAfterMilk()
        #expect(gate.next(visible: [code(milk)], isPaused: true, now: at(1)) == nil)
        #expect(gate.next(visible: [code(bread)], isPaused: true, now: at(2)) == nil)
        #expect(gate.next(visible: [code(bread)], isPaused: false, now: at(3)) == bread)
    }

    /// The screen can refuse a code while it is busy; that code must be offered again.
    @Test func aRefusedCodeIsOfferedAgain() {
        var gate = BarcodeGate()
        #expect(gate.next(visible: [code(milk)], isPaused: false, now: at(0)) == milk)
        #expect(gate.next(visible: [code(milk)], isPaused: false, now: at(1)) == milk)
    }

    @Test func aHandledCodeStillInViewStaysQuiet() {
        var gate = gateAfterMilk()
        #expect(gate.next(visible: [code(milk)], isPaused: false, now: at(30)) == nil)
    }

    @Test func aBriefTrackingLossIsNotANewScan() {
        var gate = gateAfterMilk()
        // Ten quiet seconds first: a still phone gets no callbacks, which must not count as away.
        #expect(gate.next(visible: [], isPaused: false, now: at(10)) == nil)
        #expect(gate.next(visible: [code(milk)], isPaused: false, now: at(10.5)) == nil)
    }

    @Test func aHandledCodeScansAgainAfterTwoSecondsAway() {
        var gate = gateAfterMilk()
        #expect(gate.next(visible: [], isPaused: false, now: at(1)) == nil)
        #expect(gate.next(visible: [code(milk)], isPaused: false, now: at(3)) == milk)
    }

    /// The pack leaves the picture while its price is typed. Closing the sheet must not add it twice.
    @Test func timeAwayWhilePausedDoesNotCount() {
        var gate = gateAfterMilk()
        #expect(gate.next(visible: [code(milk)], isPaused: true, now: at(0.1)) == nil)
        #expect(gate.next(visible: [], isPaused: true, now: at(1)) == nil)
        #expect(gate.next(visible: [code(milk)], isPaused: true, now: at(9)) == nil)
        #expect(gate.next(visible: [code(milk)], isPaused: false, now: at(10)) == nil)
    }

    @Test func awayTimeStartsWhenScanningResumes() {
        var gate = gateAfterMilk()
        #expect(gate.next(visible: [], isPaused: true, now: at(1)) == nil)
        #expect(gate.next(visible: [], isPaused: false, now: at(10)) == nil)
        #expect(gate.next(visible: [code(milk)], isPaused: false, now: at(10.5)) == nil)
        #expect(gate.next(visible: [], isPaused: false, now: at(11)) == nil)
        #expect(gate.next(visible: [code(milk)], isPaused: false, now: at(13)) == milk)
    }

    @Test func theMostCentralCodeWins() {
        var gate = BarcodeGate()
        #expect(gate.next(visible: [code(bread, 200), code(milk, 20)], isPaused: false, now: at(0)) == milk)
    }

    /// Labels side by side on a shelf must not be added one after another by a shaking hand.
    @Test func neighboursStayQuietUntilTheyAreAimedAt() {
        var gate = gateAfterMilk()
        #expect(gate.next(visible: [code(milk, 20), code(bread, 200)], isPaused: true, now: at(1)) == nil)
        #expect(gate.next(visible: [code(milk, 20), code(bread, 200)], isPaused: false, now: at(2)) == nil)
        #expect(gate.next(visible: [code(milk, 110), code(bread, 100)], isPaused: false, now: at(3)) == nil)
        #expect(gate.next(visible: [code(milk, 200), code(bread, 20)], isPaused: false, now: at(4)) == bread)
    }
}

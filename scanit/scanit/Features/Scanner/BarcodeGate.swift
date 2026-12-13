import Foundation

/// Decides which barcode in the camera picture counts as a scan (BACKLOG ADD-001). VisionKit
/// reports a code once, when it enters the picture, so a code seen while the scanner was busy has
/// to be remembered and offered when scanning resumes. It must not be added twice either: a code
/// that was handled stays quiet until it has been out of view for a moment.
nonisolated struct BarcodeGate {
    /// A code in the picture, with its distance from the middle of the view.
    struct Visible: Equatable {
        let payload: String
        let distance: Double
    }

    /// How long a handled code must be out of view before it scans again.
    static let awayBeforeRescan: TimeInterval = 2
    /// With a handled code still in view, how much nearer the middle another code must be. Shelf
    /// labels sit side by side, and a shaking hand must not add the neighbours one by one.
    static let aimRatio = 0.5

    private enum Presence {
        case inView
        case away(since: Date)
    }

    private var handled: [String: Presence] = [:]
    private var wasPaused = false

    /// The code to scan now, if any. Call on every change of the visible codes or of `isPaused`.
    /// It keeps returning the same code until `markHandled`, so a refused scan is not lost.
    mutating func next(visible: [Visible], isPaused: Bool, now: Date) -> String? {
        // A pack put down while its price is typed has not "left": its time away starts on resume.
        updatePresence(visible: visible, awayCounts: !isPaused && !wasPaused, now: now)
        wasPaused = isPaused
        guard !isPaused, let target = visible.min(by: { $0.distance < $1.distance }),
              handled[target.payload] == nil
        else { return nil }
        let nearestHandled = visible.filter { handled[$0.payload] != nil }.map(\.distance).min()
        if let nearestHandled, target.distance > nearestHandled * Self.aimRatio { return nil }
        return target.payload
    }

    /// The scan was taken.
    mutating func markHandled(_ payload: String) {
        handled[payload] = .inView
    }

    private mutating func updatePresence(visible: [Visible], awayCounts: Bool, now: Date) {
        let payloads = Set(visible.map(\.payload))
        for (payload, presence) in handled {
            let isInView = payloads.contains(payload)
            switch presence {
            case .away(let since) where awayCounts && now.timeIntervalSince(since) >= Self.awayBeforeRescan:
                handled[payload] = nil
            case .away where isInView:
                handled[payload] = .inView
            case .away where awayCounts:
                break
            default:
                handled[payload] = isInView ? .inView : .away(since: now)
            }
        }
    }
}

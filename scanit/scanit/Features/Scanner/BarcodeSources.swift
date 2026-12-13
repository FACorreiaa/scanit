import AVFoundation
import OSLog
import ScanItCore
import SwiftUI
import Vision
import VisionKit

/// One barcode lock, normalised. A fresh `id` per detection so `.sheet(item:)` and haptics fire.
struct DetectedCode: Identifiable, Equatable {
    let id = UUID()
    let code: ScannedCode
    let symbology: Symbology
    /// The raw barcode value, to find this code again in a shelf-label still.
    let payload: String

    init(payload: String, symbology: Symbology) {
        self.payload = payload
        self.code = BarcodeNormalizer.normalize(payload: payload, symbology: symbology)
        self.symbology = symbology
    }
}

/// Which camera pipeline this device gets.
enum BarcodeSource {
    /// A12+: VisionKit DataScanner (also does shelf text later, BACKLOG IOS-007).
    case dataScanner
    /// Older or restricted devices: plain AVFoundation barcode reading, price typed by hand.
    case capture
    /// UI tests: buttons that emit the codes in `UITEST_SCAN_CODES`.
    case simulated([String])

    /// Whether a shelf price can be read here. The AVFoundation fallback only sees barcodes.
    var readsShelfPrices: Bool {
        switch self {
        case .dataScanner: true
        case .capture: false
        case .simulated: ProcessInfo.processInfo.environment["UITEST_SHELF_TEXT"] != nil
        }
    }

    @MainActor static var current: BarcodeSource {
        let info = ProcessInfo.processInfo
        if info.arguments.contains("-ui-testing") {
            let codes = info.environment["UITEST_SCAN_CODES"]?.split(separator: ",").map(String.init) ?? []
            return .simulated(codes)
        }
        return DataScannerViewController.isSupported ? .dataScanner : .capture
    }
}

// MARK: - VisionKit

struct DataScannerView: UIViewControllerRepresentable {
    let isPaused: Bool
    /// Not read here: a change makes SwiftUI update this view, which starts a stopped scanner again
    /// when the app comes back from the background.
    let scenePhase: ScenePhase
    let camera: ScannerCamera
    /// Returns whether the scan was taken. A refused code is offered again later.
    let onDetect: (DetectedCode) -> Bool

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let controller = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.ean13, .ean8, .upce, .code128, .qr])],
            qualityLevel: .balanced,
            recognizesMultipleItems: true,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true
        )
        controller.delegate = context.coordinator
        camera.controller = controller
        return controller
    }

    func updateUIViewController(_ controller: DataScannerViewController, context: Context) {
        context.coordinator.onDetect = onDetect
        if context.coordinator.isPaused != isPaused {
            context.coordinator.isPaused = isPaused
            // Not during the view update: a code that is already in view may be scanned at once.
            Task { context.coordinator.scanVisible(in: controller) }
        }
        guard !controller.isScanning else { return }
        // Codes from before a stop may be long gone; those still in view are reported again.
        context.coordinator.forgetVisible()
        do {
            try controller.startScanning()
            Logger.scanner.notice("scanning started")
        } catch {
            Logger.scanner.error("scanning did not start: \(String(describing: error), privacy: .public)")
        }
    }

    static func dismantleUIViewController(_ controller: DataScannerViewController, coordinator: Coordinator) {
        controller.stopScanning()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onDetect: onDetect)
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        var onDetect: (DetectedCode) -> Bool
        var isPaused = false
        private var gate = BarcodeGate()
        private var visible: [RecognizedItem] = []

        init(onDetect: @escaping (DetectedCode) -> Bool) {
            self.onDetect = onDetect
        }

        // `didAdd` fires once when a code enters the picture, so the codes in view are kept and
        // `BarcodeGate` decides, on every change, whether one of them is a scan.
        func dataScanner(_ scanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            update(allItems, in: scanner)
        }

        func dataScanner(_ scanner: DataScannerViewController, didUpdate updatedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            update(allItems, in: scanner)
        }

        func dataScanner(_ scanner: DataScannerViewController, didRemove removedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            update(allItems, in: scanner)
        }

        /// A tap always scans the code, also one that was just handled.
        func dataScanner(_ scanner: DataScannerViewController, didTapOn item: RecognizedItem) {
            guard !isPaused, case let .barcode(barcode) = item else { return }
            detect(barcode)
        }

        func dataScanner(
            _ scanner: DataScannerViewController, becameUnavailableWithError error: DataScannerViewController.ScanningUnavailable
        ) {
            Logger.scanner.error("scanner became unavailable: \(String(describing: error), privacy: .public)")
        }

        func scanVisible(in scanner: DataScannerViewController) {
            let centre = CGPoint(x: scanner.view.bounds.midX, y: scanner.view.bounds.midY)
            let barcodes = visible.compactMap { item -> RecognizedItem.Barcode? in
                if case let .barcode(barcode) = item { barcode } else { nil }
            }
            let codes = barcodes.compactMap { barcode in
                barcode.payloadStringValue.map {
                    BarcodeGate.Visible(payload: $0, distance: barcode.bounds.distance(to: centre))
                }
            }
            guard let payload = gate.next(visible: codes, isPaused: isPaused, now: .now),
                  let barcode = barcodes.first(where: { $0.payloadStringValue == payload })
            else { return }
            detect(barcode)
        }

        func forgetVisible() {
            visible = []
        }

        private func update(_ items: [RecognizedItem], in scanner: DataScannerViewController) {
            visible = items
            scanVisible(in: scanner)
        }

        private func detect(_ barcode: RecognizedItem.Barcode) {
            guard let payload = barcode.payloadStringValue else { return }
            let symbology = Symbology(barcode.observation.symbology)
            if onDetect(DetectedCode(payload: payload, symbology: symbology)) { gate.markHandled(payload) }
        }
    }
}

private extension RecognizedItem.Bounds {
    func distance(to point: CGPoint) -> Double {
        let x = (topLeft.x + topRight.x + bottomLeft.x + bottomRight.x) / 4
        let y = (topLeft.y + topRight.y + bottomLeft.y + bottomRight.y) / 4
        return hypot(x - point.x, y - point.y)
    }
}

extension Logger {
    /// Camera and price reading. `.notice` and above are kept on the phone, so a failed shop can be
    /// looked into afterwards. Never log barcode values, prices or product names.
    static let scanner = Logger(subsystem: "com.fernandocorreia.scanit", category: "scanner")
}

nonisolated extension Symbology {
    init(_ vision: VNBarcodeSymbology) {
        switch vision {
        case .ean13: self = .ean13
        case .ean8: self = .ean8
        case .upce: self = .upce
        case .qr: self = .qr
        default: self = .code128 // the normaliser still accepts a valid numeric GTIN
        }
    }

    init(_ capture: AVMetadataObject.ObjectType) {
        switch capture {
        case .ean13: self = .ean13
        case .ean8: self = .ean8
        case .upce: self = .upce
        case .qr: self = .qr
        default: self = .code128
        }
    }
}

// MARK: - AVFoundation fallback

struct CaptureBarcodeView: UIViewControllerRepresentable {
    let isPaused: Bool
    let onDetect: (DetectedCode) -> Bool

    func makeUIViewController(context: Context) -> CaptureBarcodeController {
        CaptureBarcodeController()
    }

    func updateUIViewController(_ controller: CaptureBarcodeController, context: Context) {
        controller.onDetect = onDetect
        controller.isPaused = isPaused
    }
}

final class CaptureBarcodeController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var onDetect: ((DetectedCode) -> Bool)?
    var isPaused = false
    private(set) var hasCamera = false

    private let session = AVCaptureSession()
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var lastPayload: String?
    private var lastDetectionAt = Date.distantPast

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input)
        else { return }
        session.addInput(input)

        let output = AVCaptureMetadataOutput()
        guard session.canAddOutput(output) else { return }
        session.addOutput(output)
        output.setMetadataObjectsDelegate(self, queue: .main)
        let wanted: [AVMetadataObject.ObjectType] = [.ean13, .ean8, .upce, .code128, .qr]
        output.metadataObjectTypes = wanted.filter(output.availableMetadataObjectTypes.contains)

        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(layer)
        previewLayer = layer
        hasCamera = true
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard hasCamera else { return }
        nonisolated(unsafe) let session = session
        DispatchQueue.global(qos: .userInitiated).async { session.startRunning() }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        nonisolated(unsafe) let session = session
        DispatchQueue.global(qos: .userInitiated).async { session.stopRunning() }
    }

    nonisolated func metadataOutput(
        _ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection
    ) {
        guard let object = metadataObjects.lazy.compactMap({ $0 as? AVMetadataMachineReadableCodeObject }).first,
              let payload = object.stringValue
        else { return }
        let symbology = Symbology(object.type)
        // Delegate queue is `.main`.
        MainActor.assumeIsolated { handle(payload: payload, symbology: symbology) }
    }

    /// AVFoundation reports a code on every frame; only a new code, or the same one after a
    /// pause of 2 s, counts as a scan.
    private func handle(payload: String, symbology: Symbology) {
        guard !isPaused else { return }
        let now = Date()
        if payload == lastPayload, now.timeIntervalSince(lastDetectionAt) < 2 {
            lastDetectionAt = now
            return
        }
        lastPayload = payload
        lastDetectionAt = now
        _ = onDetect?(DetectedCode(payload: payload, symbology: symbology))
    }
}

// MARK: - Camera permission

enum CameraAccess {
    case notDetermined, authorized, denied

    static var current: CameraAccess {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: .authorized
        case .notDetermined: .notDetermined
        default: .denied
        }
    }

    static func request() async -> CameraAccess {
        await AVCaptureDevice.requestAccess(for: .video) ? .authorized : .denied
    }
}

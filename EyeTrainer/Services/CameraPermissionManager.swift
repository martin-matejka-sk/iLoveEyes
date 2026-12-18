import AVFoundation
import Foundation
import Observation

public enum CameraAccessState: Sendable, Equatable {
    case notDetermined
    case authorized
    case deniedOrRestricted
}

/// Manages front TrueDepth camera authorization with an explicit pre-prompt flow.
@MainActor
@Observable
public final class CameraPermissionManager {
    public private(set) var state: CameraAccessState

    public init() {
        self.state = Self.currentState()
    }

    public func refresh() {
        state = Self.currentState()
    }

    public func requestAccess() async -> Bool {
        let current = AVCaptureDevice.authorizationStatus(for: .video)
        switch current {
        case .authorized:
            state = .authorized
            return true
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            state = granted ? .authorized : .deniedOrRestricted
            return granted
        default:
            state = .deniedOrRestricted
            return false
        }
    }

    private static func currentState() -> CameraAccessState {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return .authorized
        case .notDetermined:
            return .notDetermined
        default:
            return .deniedOrRestricted
        }
    }
}

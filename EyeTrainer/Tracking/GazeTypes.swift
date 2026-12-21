import Foundation

public enum HeadAlignmentIssue: Sendable, Equatable {
    case faceNotVisible
    case eyesNotDetected
    case moveLeft
    case moveRight
    case moveUp
    case moveDown
    case moveCloser
    case moveFarther
    case straightenHead

    public func instruction(lang: AppLanguage) -> String {
        switch self {
        case .faceNotVisible: return L10n.t(.alignNotVisible, lang: lang)
        case .eyesNotDetected: return L10n.t(.alignEyesNotDetected, lang: lang)
        case .moveLeft: return L10n.t(.alignLeft, lang: lang)
        case .moveRight: return L10n.t(.alignRight, lang: lang)
        case .moveUp: return L10n.t(.alignUp, lang: lang)
        case .moveDown: return L10n.t(.alignDown, lang: lang)
        case .moveCloser: return L10n.t(.alignCloser, lang: lang)
        case .moveFarther: return L10n.t(.alignFarther, lang: lang)
        case .straightenHead: return L10n.t(.alignStraighten, lang: lang)
        }
    }

    public var instruction: String {
        instruction(lang: .sk)
    }

    public var symbolName: String {
        switch self {
        case .faceNotVisible: return "faceid"
        case .eyesNotDetected: return "eye.slash.circle.fill"
        case .moveLeft: return "arrow.left.circle.fill"
        case .moveRight: return "arrow.right.circle.fill"
        case .moveUp: return "arrow.up.circle.fill"
        case .moveDown: return "arrow.down.circle.fill"
        case .moveCloser: return "arrow.up.forward.and.arrow.down.backward.circle.fill"
        case .moveFarther: return "arrow.down.left.and.arrow.up.right.circle.fill"
        case .straightenHead: return "arrow.triangle.2.circlepath.circle.fill"
        }
    }
}

public struct RawFaceObservation: Sendable, Equatable {
    public let timestamp: TimeInterval
    public let isTracked: Bool
    /// Average horizontal eye rotation in radians (-screen left / ÁNO, +screen right / NIE).
    public let gazeYaw: Double
    /// Average blendShape for looking toward screen left (0...1).
    public let lookLeftBlend: Double
    /// Average blendShape for looking toward screen right (0...1).
    public let lookRightBlend: Double
    /// Eye blink blendShapes (0...1).
    public let blinkLeft: Double
    public let blinkRight: Double
    /// Camera-relative portrait head orientation in degrees (-left/NO, +right/YES for yaw & roll).
    public let headYawDegrees: Double
    public let headPitchDegrees: Double
    public let headRollDegrees: Double
    /// Normalized face position on mirrored portrait screen (0...1, 0.5 = center).
    public let faceScreenX: Double
    public let faceScreenY: Double
    /// Distance from front camera to face in centimeters.
    public let faceDistanceCm: Double

    public init(
        timestamp: TimeInterval,
        isTracked: Bool,
        gazeYaw: Double,
        lookLeftBlend: Double,
        lookRightBlend: Double,
        blinkLeft: Double,
        blinkRight: Double,
        headYawDegrees: Double,
        headPitchDegrees: Double,
        headRollDegrees: Double = 0.0,
        faceScreenX: Double = 0.5,
        faceScreenY: Double = 0.5,
        faceDistanceCm: Double = 40.0
    ) {
        self.timestamp = timestamp
        self.isTracked = isTracked
        self.gazeYaw = gazeYaw
        self.lookLeftBlend = lookLeftBlend
        self.lookRightBlend = lookRightBlend
        self.blinkLeft = blinkLeft
        self.blinkRight = blinkRight
        self.headYawDegrees = headYawDegrees
        self.headPitchDegrees = headPitchDegrees
        self.headRollDegrees = headRollDegrees
        self.faceScreenX = faceScreenX
        self.faceScreenY = faceScreenY
        self.faceDistanceCm = faceDistanceCm
    }
}

public enum GazeZone: Sendable, Equatable {
    case center
    case side(GazeSide)
}

public struct GazeSample: Sendable, Equatable {
    public let timestamp: TimeInterval
    public let isFaceTracked: Bool
    public let isBlinking: Bool
    /// Calibrated and smoothed horizontal gaze (-1.0 left/ÁNO ... +1.0 right/NIE).
    public let normalizedX: Double
    public let zone: GazeZone
    public let headDeltaDegrees: Double
    public let isHeadTurnedBeyondLimit: Bool
    /// `nil` when head position, distance, and angle are in the TrueDepth sweet spot.
    public let alignmentIssue: HeadAlignmentIssue?
    public let faceScreenX: Double
    public let faceScreenY: Double
    public let faceDistanceCm: Double
    public let rawObservation: RawFaceObservation?

    public init(
        timestamp: TimeInterval,
        isFaceTracked: Bool,
        isBlinking: Bool,
        normalizedX: Double,
        zone: GazeZone,
        headDeltaDegrees: Double,
        isHeadTurnedBeyondLimit: Bool,
        alignmentIssue: HeadAlignmentIssue? = nil,
        faceScreenX: Double = 0.5,
        faceScreenY: Double = 0.5,
        faceDistanceCm: Double = 40.0,
        rawObservation: RawFaceObservation? = nil
    ) {
        self.timestamp = timestamp
        self.isFaceTracked = isFaceTracked
        self.isBlinking = isBlinking
        self.normalizedX = normalizedX
        self.zone = zone
        self.headDeltaDegrees = headDeltaDegrees
        self.isHeadTurnedBeyondLimit = isHeadTurnedBeyondLimit
        self.alignmentIssue = alignmentIssue
        self.faceScreenX = faceScreenX
        self.faceScreenY = faceScreenY
        self.faceDistanceCm = faceDistanceCm
        self.rawObservation = rawObservation
    }
}

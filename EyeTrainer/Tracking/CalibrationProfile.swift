import Foundation

public struct CalibrationProfile: Sendable, Equatable, Codable {
    public let centerGazeYaw: Double
    public let centerHorizontalBlend: Double
    public let centerHeadYawDegrees: Double
    public let centerHeadPitchDegrees: Double
    public let centerHeadRollDegrees: Double
    public let centerFaceScreenX: Double

    public static let `default` = CalibrationProfile(
        centerGazeYaw: 0.0,
        centerHorizontalBlend: 0.0,
        centerHeadYawDegrees: 0.0,
        centerHeadPitchDegrees: 0.0,
        centerHeadRollDegrees: 0.0,
        centerFaceScreenX: 0.5
    )

    public init(
        centerGazeYaw: Double,
        centerHorizontalBlend: Double,
        centerHeadYawDegrees: Double,
        centerHeadPitchDegrees: Double,
        centerHeadRollDegrees: Double = 0.0,
        centerFaceScreenX: Double = 0.5
    ) {
        self.centerGazeYaw = centerGazeYaw
        self.centerHorizontalBlend = centerHorizontalBlend
        self.centerHeadYawDegrees = centerHeadYawDegrees
        self.centerHeadPitchDegrees = centerHeadPitchDegrees
        self.centerHeadRollDegrees = centerHeadRollDegrees
        self.centerFaceScreenX = centerFaceScreenX
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.centerGazeYaw = try c.decodeIfPresent(Double.self, forKey: .centerGazeYaw) ?? 0.0
        self.centerHorizontalBlend = try c.decodeIfPresent(Double.self, forKey: .centerHorizontalBlend) ?? 0.0
        self.centerHeadYawDegrees = try c.decodeIfPresent(Double.self, forKey: .centerHeadYawDegrees) ?? 0.0
        self.centerHeadPitchDegrees = try c.decodeIfPresent(Double.self, forKey: .centerHeadPitchDegrees) ?? 0.0
        self.centerHeadRollDegrees = try c.decodeIfPresent(Double.self, forKey: .centerHeadRollDegrees) ?? 0.0
        self.centerFaceScreenX = try c.decodeIfPresent(Double.self, forKey: .centerFaceScreenX) ?? 0.5
    }
}

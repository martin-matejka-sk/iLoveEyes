import Foundation

public struct CalibrationProfile: Sendable, Equatable, Codable {
    public let centerGazeYaw: Double
    public let centerHorizontalBlend: Double
    public let centerHeadYawDegrees: Double
    public let centerHeadPitchDegrees: Double

    public static let `default` = CalibrationProfile(
        centerGazeYaw: 0.0,
        centerHorizontalBlend: 0.0,
        centerHeadYawDegrees: 0.0,
        centerHeadPitchDegrees: 0.0
    )

    public init(
        centerGazeYaw: Double,
        centerHorizontalBlend: Double,
        centerHeadYawDegrees: Double,
        centerHeadPitchDegrees: Double
    ) {
        self.centerGazeYaw = centerGazeYaw
        self.centerHorizontalBlend = centerHorizontalBlend
        self.centerHeadYawDegrees = centerHeadYawDegrees
        self.centerHeadPitchDegrees = centerHeadPitchDegrees
    }
}

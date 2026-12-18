import XCTest
@testable import EyeTrainer

final class CalibrationCollectorTests: XCTestCase {

    func testCenterCalibrationRejectsTransientBlinkOutliers() {
        var collector = CalibrationCollector()
        var completedProfile: CalibrationProfile?

        for i in 0..<16 {
            let isOutlier = (i == 6)
            let obs = RawFaceObservation(
                timestamp: Double(i) * 0.1,
                isTracked: true,
                gazeYaw: isOutlier ? 0.55 : 0.03,
                lookLeftBlend: 0.05,
                lookRightBlend: isOutlier ? 0.90 : 0.09,
                blinkLeft: isOutlier ? 0.98 : 0.05,
                blinkRight: isOutlier ? 0.98 : 0.05,
                headYawDegrees: 2.5,
                headPitchDegrees: -1.5
            )
            if case .completed(let profile) = collector.ingest(observation: obs, dt: 0.1) {
                completedProfile = profile
                break
            }
        }

        let profile = try! XCTUnwrap(completedProfile)
        XCTAssertEqual(profile.centerGazeYaw, 0.03, accuracy: 0.01)
        XCTAssertEqual(profile.centerHorizontalBlend, 0.04, accuracy: 0.02)
        XCTAssertEqual(profile.centerHeadYawDegrees, 2.5, accuracy: 0.1)
        XCTAssertEqual(profile.centerHeadPitchDegrees, -1.5, accuracy: 0.1)
    }
}

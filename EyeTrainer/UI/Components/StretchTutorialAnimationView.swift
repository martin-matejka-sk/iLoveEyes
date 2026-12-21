import SwiftUI

/// Smooth 4-second looping SwiftUI vector animation illustrating Neck (ear-to-shoulder tilt & turn)
/// and Back (seated torso side-bend) stretch controls: Left = NO, Right = YES.
public struct StretchTutorialAnimationView: View {
    public enum BodyTarget: Sendable {
        case neck
        case back
    }

    public let target: BodyTarget
    public let language: AppLanguage

    public init(target: BodyTarget, language: AppLanguage) {
        self.target = target
        self.language = language
    }

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            let cycle = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 4.4) / 4.4
            let state = animationState(for: cycle)

            VStack(spacing: 12) {
                ZStack {
                    // Left (NO) & Right (YES) answer targets
                    HStack {
                        sidePill(
                            label: L10n.t(.no, lang: language),
                            symbol: "arrow.left",
                            isActive: state.activeSide == .left
                        )
                        Spacer()
                        sidePill(
                            label: L10n.t(.yes, lang: language),
                            symbol: "arrow.right",
                            isActive: state.activeSide == .right
                        )
                    }
                    .padding(.horizontal, 6)
                    .offset(y: -14)

                    if target == .neck {
                        neckFigure(deflection: state.deflection, isActive: state.activeSide != nil)
                    } else {
                        backFigure(deflection: state.deflection, isActive: state.activeSide != nil)
                    }
                }
                .frame(height: 144)

                Text(
                    target == .neck
                        ? L10n.t(.tutorialNeckCaption, lang: language)
                        : L10n.t(.tutorialBackCaption, lang: language)
                )
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 8)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke((target == .neck ? Theme.hitGreen : Theme.accent).opacity(0.28), lineWidth: 1)
            )
        }
    }

    private func neckFigure(deflection: Double, isActive: Bool) -> some View {
        let color = isActive ? Theme.detectionSoftGreen : Theme.accent
        return ZStack {
            // Fixed shoulders
            RoundedRectangle(cornerRadius: 16)
                .fill(Theme.surfaceElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Theme.textSecondary.opacity(0.35), lineWidth: 1.4)
                )
                .frame(width: 96, height: 34)
                .offset(y: 40)

            // Neck stem
            RoundedRectangle(cornerRadius: 6)
                .fill(color.opacity(0.35))
                .frame(width: 16, height: 22)
                .offset(y: 16)

            // Head tilting smoothly toward left/right shoulder + subtle horizontal turn cue
            ZStack {
                Circle()
                    .fill(Theme.surfaceElevated)
                    .overlay(
                        Circle()
                            .stroke(color, lineWidth: 2.2)
                    )
                    .frame(width: 54, height: 54)

                // Face eyes shifting slightly to also convey head rotation
                HStack(spacing: 12) {
                    Circle().fill(color).frame(width: 6, height: 6)
                    Circle().fill(color).frame(width: 6, height: 6)
                }
                .offset(x: deflection * 7, y: -2)
            }
            .rotationEffect(.degrees(deflection * 26), anchor: .bottom)
            .offset(x: deflection * 6, y: -14)
        }
    }

    private func backFigure(deflection: Double, isActive: Bool) -> some View {
        let color = isActive ? Theme.detectionSoftGreen : Theme.accent
        return ZStack {
            // Stationary phone outline in the center foreground
            RoundedRectangle(cornerRadius: 8)
                .stroke(Theme.textSecondary.opacity(0.35), style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
                .frame(width: 34, height: 52)
                .offset(y: 34)

            // Seated torso & head bending sideways together around hips
            VStack(spacing: 4) {
                Circle()
                    .fill(Theme.surfaceElevated)
                    .overlay(Circle().stroke(color, lineWidth: 2.2))
                    .frame(width: 34, height: 34)

                RoundedRectangle(cornerRadius: 14)
                    .fill(Theme.surfaceElevated)
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(color, lineWidth: 2.2))
                    .frame(width: 56, height: 54)
            }
            .rotationEffect(.degrees(deflection * 22), anchor: .bottom)
            .offset(x: deflection * 28, y: 2)
        }
    }

    private struct AnimState {
        let deflection: Double
        let activeSide: GazeSide?
    }

    private func animationState(for t: Double) -> AnimState {
        switch t {
        case 0.00..<0.12:
            return AnimState(deflection: 0, activeSide: nil)
        case 0.12..<0.24:
            let p = smoothstep((t - 0.12) / 0.12)
            return AnimState(deflection: -p, activeSide: p > 0.65 ? .left : nil)
        case 0.24..<0.44:
            return AnimState(deflection: -1.0, activeSide: .left)
        case 0.44..<0.54:
            let p = smoothstep((t - 0.44) / 0.10)
            return AnimState(deflection: -(1.0 - p), activeSide: p < 0.35 ? .left : nil)
        case 0.54..<0.66:
            let p = smoothstep((t - 0.54) / 0.12)
            return AnimState(deflection: p, activeSide: p > 0.65 ? .right : nil)
        case 0.66..<0.86:
            return AnimState(deflection: 1.0, activeSide: .right)
        default:
            let p = smoothstep((t - 0.86) / 0.14)
            return AnimState(deflection: 1.0 - p, activeSide: p < 0.35 ? .right : nil)
        }
    }

    private func smoothstep(_ x: Double) -> Double {
        let c = max(0, min(1, x))
        return c * c * (3 - 2 * c)
    }

    private func sidePill(label: String, symbol: String, isActive: Bool) -> some View {
        HStack(spacing: 4) {
            if symbol == "arrow.left" {
                Image(systemName: symbol).font(.caption2.bold())
            }
            Text(label).font(.caption.bold())
            if symbol == "arrow.right" {
                Image(systemName: symbol).font(.caption2.bold())
            }
        }
        .foregroundStyle(isActive ? Theme.background : Theme.textSecondary)
        .padding(.horizontal, 11)
        .padding(.vertical, 8)
        .background(isActive ? Theme.detectionSoftGreen : Theme.surfaceElevated, in: Capsule())
        .scaleEffect(isActive ? 1.08 : 1.0)
        .shadow(color: isActive ? Theme.detectionSoftGreen.opacity(0.45) : .clear, radius: 10)
        .animation(.easeOut(duration: 0.15), value: isActive)
    }
}

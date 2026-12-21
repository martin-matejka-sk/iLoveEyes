import AppKit
import Foundation
import SwiftUI

struct LocalePosterCopy: Decodable {
    let locale: String
    let appLanguage: String
    let isRTL: Bool

    let p1Pill: String
    let p1Title: String
    let p1Subtitle: String

    let p2Pill: String
    let p2Title: String
    let p2Subtitle: String

    let p3Pill: String
    let p3Title: String
    let p3Subtitle: String

    let p4Pill: String
    let p4Title: String
    let p4Subtitle: String

    let p5Pill: String
    let p5Title: String
    let p5Subtitle: String

    var usesZeroTracking: Bool {
        isRTL || ["ja", "ko", "zh-Hans"].contains(appLanguage)
    }
}

struct PosterSpec {
    let rawFilename: String
    let outputFilename: String
    let pillIcon: String
    let pillText: String
    let headline: String
    let subtitle: String
    let accentColor: Color
    let copy: LocalePosterCopy
}

struct ILoveResetPosterView: View {
    let screenshot: NSImage
    let spec: PosterSpec

    // Official 6.9" App Store Connect dimensions
    private let canvasWidth: CGFloat = 1320
    private let canvasHeight: CGFloat = 2868

    private let bgTop = Color(red: 0x07 / 255.0, green: 0x11 / 255.0, blue: 0x1A / 255.0)
    private let bgMid = Color(red: 0x0B / 255.0, green: 0x16 / 255.0, blue: 0x22 / 255.0)
    private let bgBottom = Color(red: 0x05 / 255.0, green: 0x0A / 255.0, blue: 0x10 / 255.0)

    private var textDir: LayoutDirection {
        spec.copy.isRTL ? .rightToLeft : .leftToRight
    }

    var body: some View {
        ZStack(alignment: .top) {
            // Deep calming night-slate backdrop
            LinearGradient(
                colors: [bgTop, bgMid, bgBottom],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Subtle ambient teal/emerald halo behind header
            RadialGradient(
                colors: [spec.accentColor.opacity(0.24), Color.clear],
                center: UnitPoint(x: 0.5, y: 0.12),
                startRadius: 40,
                endRadius: 820
            )

            // Secondary glow behind iPhone frame
            RadialGradient(
                colors: [spec.accentColor.opacity(0.14), Color.clear],
                center: UnitPoint(x: 0.5, y: 0.65),
                startRadius: 80,
                endRadius: 760
            )

            VStack(spacing: 0) {
                // Top marketing header
                VStack(spacing: 28) {
                    // Pill badge
                    HStack(spacing: 14) {
                        Image(systemName: spec.pillIcon)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(spec.accentColor)
                        Text(spec.pillText)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .tracking(spec.copy.usesZeroTracking ? 0 : 2.2)
                            .foregroundStyle(spec.accentColor)
                    }
                    .padding(.horizontal, 34)
                    .padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(spec.accentColor.opacity(0.14))
                            .overlay(
                                Capsule()
                                    .stroke(spec.accentColor.opacity(0.45), lineWidth: 2)
                            )
                    )

                    // Main headline
                    Text(spec.headline)
                        .font(.system(size: 88, weight: .heavy, design: .rounded))
                        .tracking(spec.copy.usesZeroTracking ? 0 : -1.2)
                        .foregroundStyle(Color.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                        .padding(.horizontal, 56)

                    // Subtitle
                    Text(spec.subtitle)
                        .font(.system(size: 42, weight: .medium, design: .rounded))
                        .foregroundStyle(Color(red: 0.72, green: 0.80, blue: 0.86))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 74)
                }
                .environment(\.layoutDirection, textDir)
                .padding(.top, 118)
                .frame(height: 610, alignment: .top)

                // iPhone 17 Pro Titanium bezel with real localized screenshot
                iphoneMockup
                    .padding(.top, 10)

                Spacer(minLength: 0)
            }
        }
        .frame(width: canvasWidth, height: canvasHeight)
        .clipped()
    }

    private var iphoneMockup: some View {
        let screenW: CGFloat = 958
        let screenH: CGFloat = 2080
        let bezel: CGFloat = 26
        let outerCorner: CGFloat = 138
        let innerCorner: CGFloat = 114

        return ZStack(alignment: .top) {
            // Outer titanium frame + drop shadow
            RoundedRectangle(cornerRadius: outerCorner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.24, green: 0.27, blue: 0.31),
                            Color(red: 0.13, green: 0.15, blue: 0.18),
                            Color(red: 0.20, green: 0.23, blue: 0.27)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: screenW + bezel * 2, height: screenH + bezel * 2)
                .overlay(
                    RoundedRectangle(cornerRadius: outerCorner, style: .continuous)
                        .stroke(Color.white.opacity(0.22), lineWidth: 3)
                )
                .shadow(color: Color.black.opacity(0.70), radius: 70, x: 0, y: 40)

            // Inner black screen surround
            RoundedRectangle(cornerRadius: innerCorner + 6, style: .continuous)
                .fill(Color.black)
                .frame(width: screenW + 10, height: screenH + 10)
                .padding(.top, bezel - 5)

            // Real localized iPhone screenshot
            Image(nsImage: screenshot)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: screenW, height: screenH)
                .clipShape(RoundedRectangle(cornerRadius: innerCorner, style: .continuous))
                .padding(.top, bezel)

            // Subtle Dynamic Island
            Capsule()
                .fill(Color.black)
                .frame(width: 248, height: 66)
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.08), lineWidth: 1.5)
                )
                .padding(.top, bezel + 26)
        }
    }
}

@MainActor
func runAll() throws {
    let root = URL(fileURLWithPath: "/Users/mat/Documents/IOS/Eye-trainer", isDirectory: true)
    let rawRoot = URL(fileURLWithPath: "/tmp/iLoveResetRawScreenshots", isDirectory: true)
    let outRoot = root.appendingPathComponent("docs/asc/screenshots", isDirectory: true)
    let translationsURL = root.appendingPathComponent("scripts/poster_translations.json")

    let data = try Data(contentsOf: translationsURL)
    let copies = try JSONDecoder().decode([LocalePosterCopy].self, from: data)

    let teal = Color(red: 0.25, green: 0.78, blue: 0.76)
    let emerald = Color(red: 0.34, green: 0.84, blue: 0.62)
    let sky = Color(red: 0.36, green: 0.74, blue: 0.96)

    let fm = FileManager.default
    var renderedCount = 0

    for copy in copies {
        let rawLocaleDir = rawRoot.appendingPathComponent(copy.locale, isDirectory: true)
        let outLocaleDir = outRoot.appendingPathComponent(copy.locale, isDirectory: true)
        try fm.createDirectory(at: outLocaleDir, withIntermediateDirectories: true)

        let specs: [PosterSpec] = [
            PosterSpec(
                rawFilename: "01_home.png",
                outputFilename: "01_hero_mix_reset.png",
                pillIcon: "sparkles",
                pillText: copy.p1Pill,
                headline: copy.p1Title,
                subtitle: copy.p1Subtitle,
                accentColor: teal,
                copy: copy
            ),
            PosterSpec(
                rawFilename: "02_eyes.png",
                outputFilename: "02_eyes_gaze_quiz.png",
                pillIcon: "eye.fill",
                pillText: copy.p2Pill,
                headline: copy.p2Title,
                subtitle: copy.p2Subtitle,
                accentColor: sky,
                copy: copy
            ),
            PosterSpec(
                rawFilename: "03_neck.png",
                outputFilename: "03_neck_stretch_hold.png",
                pillIcon: "arrow.left.and.right.circle.fill",
                pillText: copy.p3Pill,
                headline: copy.p3Title,
                subtitle: copy.p3Subtitle,
                accentColor: emerald,
                copy: copy
            ),
            PosterSpec(
                rawFilename: "04_back.png",
                outputFilename: "04_back_spine_stretch.png",
                pillIcon: "figure.flexibility",
                pillText: copy.p4Pill,
                headline: copy.p4Title,
                subtitle: copy.p4Subtitle,
                accentColor: teal,
                copy: copy
            ),
            PosterSpec(
                rawFilename: "05_summary.png",
                outputFilename: "05_summary_privacy.png",
                pillIcon: "lock.shield.fill",
                pillText: copy.p5Pill,
                headline: copy.p5Title,
                subtitle: copy.p5Subtitle,
                accentColor: emerald,
                copy: copy
            ),
        ]

        for spec in specs {
            try autoreleasepool {
                let rawURL = rawLocaleDir.appendingPathComponent(spec.rawFilename)
                guard let nsImage = NSImage(contentsOf: rawURL) else {
                    throw NSError(domain: "PosterRenderer", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing raw screenshot: \(rawURL.path)"])
                }
                let renderer = ImageRenderer(content: ILoveResetPosterView(screenshot: nsImage, spec: spec))
                renderer.scale = 1.0
                renderer.isOpaque = true
                guard let cg = renderer.cgImage else {
                    throw NSError(domain: "PosterRenderer", code: 2, userInfo: [NSLocalizedDescriptionKey: "CGImage render failed for \(copy.locale)/\(spec.outputFilename)"])
                }
                let rep = NSBitmapImageRep(cgImage: cg)
                guard let pngData = rep.representation(using: .png, properties: [:]) else {
                    throw NSError(domain: "PosterRenderer", code: 3, userInfo: [NSLocalizedDescriptionKey: "PNG encode failed for \(copy.locale)/\(spec.outputFilename)"])
                }
                let outURL = outLocaleDir.appendingPathComponent(spec.outputFilename)
                try pngData.write(to: outURL, options: .atomic)
                renderedCount += 1
            }
        }
        print("[\(copy.locale)] Rendered 5 posters (1320x2868)")
    }

    print("DONE: Rendered \(renderedCount) posters across \(copies.count) locales.")
}

MainActor.assumeIsolated {
    do {
        try runAll()
    } catch {
        fputs("Error: \(error.localizedDescription)\n", stderr)
        exit(1)
    }
}

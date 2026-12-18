import SwiftUI

public enum Theme {
    /// Deep calming night-slate background (reading phase & menus).
    public static let background = Color(red: 0.043, green: 0.059, blue: 0.078)
    /// Distinct deep midnight-indigo background during the active answering phase.
    public static let answeringBackground = Color(red: 0.063, green: 0.145, blue: 0.275)
    public static let surface = Color(red: 0.082, green: 0.106, blue: 0.137)
    public static let surfaceElevated = Color(red: 0.118, green: 0.149, blue: 0.192)

    public static let textPrimary = Color(red: 0.92, green: 0.95, blue: 0.97)
    public static let textSecondary = Color(red: 0.58, green: 0.65, blue: 0.72)

    /// Calm teal accent for controls & countdown.
    public static let accent = Color(red: 0.25, green: 0.78, blue: 0.76)

    /// Soft sage green for live peripheral side-detection arrows (same for both sides).
    public static let detectionSoftGreen = Color(red: 0.44, green: 0.84, blue: 0.68)

    /// Distinct full-screen result colors (emerald green, warm amber yellow, coral red).
    public static let hitGreen = Color(red: 0.14, green: 0.72, blue: 0.36)
    public static let missYellow = Color(red: 0.92, green: 0.72, blue: 0.16)
    public static let timeoutRed = Color(red: 0.86, green: 0.24, blue: 0.26)
    public static let warningAmber = Color(red: 0.95, green: 0.62, blue: 0.20)
}

import SwiftUI

/// cabin-interior teal with a seatbelt-green accent
enum Theme {
    static let background = Color(red: 0.043, green: 0.122, blue: 0.11)
    static let accent = Color(red: 0.169, green: 0.714, blue: 0.463)
    static let ink = Color(red: 0.918, green: 0.969, blue: 0.945)
    static let cardBackground = Color(red: 0.114, green: 0.192, blue: 0.18)
    static let secondaryInk = Color(red: 0.761, green: 0.812, blue: 0.788)

    static let titleFont = Font.system(.largeTitle, design: .rounded).weight(.bold)
    static let headingFont = Font.system(.headline, design: .rounded).weight(.semibold)
    static let bodyFont = Font.system(.body, design: .rounded)
    static let captionFont = Font.system(.caption, design: .rounded)

    static let cornerRadius: CGFloat = 18
}

extension View {
    func themedBackground() -> some View {
        self.background(Theme.background.ignoresSafeArea())
    }
}

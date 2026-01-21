import SwiftUI

extension Font {
    // MARK: - Display

    /// Large title - App name, major headers
    static let displayLarge: Font = .system(size: 34, weight: .bold, design: .default)

    /// Medium display - Section headers
    static let displayMedium: Font = .system(size: 28, weight: .bold, design: .default)

    // MARK: - Headings

    /// Heading 1 - Screen titles
    static let heading1: Font = .system(size: 24, weight: .semibold, design: .default)

    /// Heading 2 - Card titles, list section headers
    static let heading2: Font = .system(size: 20, weight: .semibold, design: .default)

    /// Heading 3 - Subsection headers
    static let heading3: Font = .system(size: 17, weight: .semibold, design: .default)

    // MARK: - Body

    /// Body - Primary content text
    static let bodyRegular: Font = .system(size: 17, weight: .regular, design: .default)

    /// Body Medium - Emphasized body text
    static let bodyMedium: Font = .system(size: 17, weight: .medium, design: .default)

    /// Body Small - Secondary content
    static let bodySmall: Font = .system(size: 15, weight: .regular, design: .default)

    // MARK: - Caption

    /// Caption - Labels, metadata
    static let captionRegular: Font = .system(size: 13, weight: .regular, design: .default)

    /// Caption Medium - Emphasized captions
    static let captionMedium: Font = .system(size: 13, weight: .medium, design: .default)

    // MARK: - Monospace (for technical data)

    /// Monospace - Part numbers, dates, technical info
    static let mono: Font = .system(size: 15, weight: .regular, design: .monospaced)
}

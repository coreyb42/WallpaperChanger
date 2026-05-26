import SwiftUI

struct WallpaperTopic: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var keywords: [String]
    var accentHex: String

    init(id: UUID = UUID(), title: String, keywords: [String], accentHex: String) {
        self.id = id
        self.title = title
        self.keywords = keywords
        self.accentHex = accentHex
    }

    var accentColor: Color { Color(hex: accentHex) }
    var remoteQueryValue: String { keywords.joined(separator: ",") }
}

extension WallpaperTopic {
    static let catalog: [WallpaperTopic] = [
        WallpaperTopic(title: "Calm Landscapes", keywords: ["misty valley", "sunrise", "soft gradient"], accentHex: "4C7DF0"),
        WallpaperTopic(title: "City Noir", keywords: ["city skyline", "night", "neon"], accentHex: "FF7B54"),
        WallpaperTopic(title: "Space", keywords: ["nebula", "stars", "deep space"], accentHex: "9055FF"),
        WallpaperTopic(title: "Botanical", keywords: ["macro leaves", "dew", "green"], accentHex: "4CAF50"),
        WallpaperTopic(title: "Minimal", keywords: ["geometric", "clean", "texture"], accentHex: "F2C94C"),
        WallpaperTopic(title: "Abstract", keywords: ["fluid art", "marble", "bright"], accentHex: "F06A6A")
    ]
}

extension Color {
    init(hex: String) {
        let sanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&value)

        let r, g, b: Double
        if sanitized.count == 6 {
            r = Double((value >> 16) & 0xFF) / 255
            g = Double((value >> 8) & 0xFF) / 255
            b = Double(value & 0xFF) / 255
        } else if sanitized.count == 3 {
            r = Double((value >> 8) & 0xF) / 15
            g = Double((value >> 4) & 0xF) / 15
            b = Double(value & 0xF) / 15
        } else {
            r = 0.5; g = 0.5; b = 0.5
        }

        self = Color(.displayP3, red: r, green: g, blue: b, opacity: 1.0)
    }
}

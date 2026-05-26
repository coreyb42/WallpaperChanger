import Foundation

struct WallpaperPreference: Codable, Equatable {
    enum Style: String, CaseIterable, Identifiable, Codable {
        case photo
        case illustration
        case typography

        var id: String { rawValue }
        var title: String {
            switch self {
            case .photo: return "Photography"
            case .illustration: return "Illustration"
            case .typography: return "Typography"
            }
        }
    }

    enum RefreshInterval: String, CaseIterable, Identifiable, Codable {
        case hourly
        case daily
        case weekly

        var id: String { rawValue }
        var seconds: TimeInterval {
            switch self {
            case .hourly: return 3_600
            case .daily: return 86_400
            case .weekly: return 604_800
            }
        }

        var title: String {
            switch self {
            case .hourly: return "Every hour"
            case .daily: return "Once per day"
            case .weekly: return "Weekly"
            }
        }
    }

    var selectedTopics: [WallpaperTopic]
    var preferredStyle: Style
    var refreshInterval: RefreshInterval
    var allowCellularDownloads: Bool
    var autoSaveToPhotos: Bool
    var brightnessBoost: Double

    static let `default` = WallpaperPreference(
        selectedTopics: Array(WallpaperTopic.catalog.prefix(2)),
        preferredStyle: .photo,
        refreshInterval: .daily,
        allowCellularDownloads: true,
        autoSaveToPhotos: false,
        brightnessBoost: 0.0
    )
}

final class PreferenceStore {
    private let key = "com.corey.wallpaperchanger.pref"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> WallpaperPreference {
        guard let data = defaults.data(forKey: key),
              let preference = try? decoder.decode(WallpaperPreference.self, from: data) else {
            return .default
        }
        return preference
    }

    func save(_ preference: WallpaperPreference) {
        guard let data = try? encoder.encode(preference) else { return }
        defaults.set(data, forKey: key)
    }
}

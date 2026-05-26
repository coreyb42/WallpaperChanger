import Foundation

struct WallpaperScheduler {
    func nextRefreshDate(from lastUpdated: Date?, interval: WallpaperPreference.RefreshInterval) -> Date {
        let baseline = lastUpdated ?? .distantPast
        return baseline.addingTimeInterval(interval.seconds)
    }

    func shouldRefresh(now: Date = Date(), lastUpdated: Date?, interval: WallpaperPreference.RefreshInterval) -> Bool {
        now >= nextRefreshDate(from: lastUpdated, interval: interval)
    }
}

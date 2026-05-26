import SwiftUI
import UIKit

@MainActor final class WallpaperViewModel: ObservableObject {
    enum ViewState: Equatable {
        case idle
        case loading
        case saving
        case error(String)
    }

    @Published private(set) var preference: WallpaperPreference
    @Published var currentImage: UIImage?
    @Published var lastUpdated: Date?
    @Published var state: ViewState = .idle
    @Published var statusMessage: String?

    private let remoteService: RemoteImageService
    private let wallpaperManager: WallpaperManager
    private let preferenceStore: PreferenceStore
    private let scheduler: WallpaperScheduler

    init(remoteService: RemoteImageService = RemoteImageService(),
         wallpaperManager: WallpaperManager = WallpaperManager(),
         preferenceStore: PreferenceStore = PreferenceStore(),
         scheduler: WallpaperScheduler = WallpaperScheduler()) {
        self.remoteService = remoteService
        self.wallpaperManager = wallpaperManager
        self.preferenceStore = preferenceStore
        self.scheduler = scheduler
        self.preference = preferenceStore.load()
    }

    func bindingForPreference() -> Binding<WallpaperPreference> {
        Binding(
            get: { self.preference },
            set: { newValue in
                self.preference = newValue
                self.preferenceStore.save(newValue)
            }
        )
    }

    func refreshWallpaper(force: Bool = false) async {
        guard force || scheduler.shouldRefresh(now: Date(), lastUpdated: lastUpdated, interval: preference.refreshInterval) else {
            return
        }
        state = .loading
        statusMessage = "Contacting wallpaper service…"
        do {
            let image = try await remoteService.fetchImage(for: preference)
            currentImage = image
            lastUpdated = Date()
            state = .idle
            statusMessage = "Updated at " + (lastUpdated?.formatted(date: .omitted, time: .shortened) ?? "just now")
            if preference.autoSaveToPhotos {
                try await saveCurrentWallpaper()
            }
        } catch {
            currentImage = currentImage ?? PlaceholderRenderer().render(for: preference)
            state = .error(error.localizedDescription)
            statusMessage = "Last attempt failed: \(error.localizedDescription)"
        }
    }

    func saveCurrentWallpaper() async throws {
        guard let image = currentImage else { return }
        state = .saving
        do {
            try await wallpaperManager.saveToPhotos(image)
            state = .idle
            statusMessage = "Saved to Photos"
        } catch {
            state = .error(error.localizedDescription)
            statusMessage = "Save failed: \(error.localizedDescription)"
            throw error
        }
    }

    func updatePreference(_ newValue: WallpaperPreference) {
        preference = newValue
        preferenceStore.save(newValue)
    }
}

import Foundation
import Photos
import UIKit

enum WallpaperManagerError: LocalizedError {
    case photoLibraryDenied

    var errorDescription: String? {
        switch self {
        case .photoLibraryDenied:
            return "Please allow Photos access so we can save wallpapers for you."
        }
    }
}

final class WallpaperManager {
    func saveToPhotos(_ image: UIImage) async throws {
        let status = await authorizationStatus()
        guard status == .authorized || status == .limited else {
            let newStatus = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
            guard newStatus == .authorized || newStatus == .limited else {
                throw WallpaperManagerError.photoLibraryDenied
            }
            return try await save(image)
        }
        try await save(image)
    }

    private func authorizationStatus() async -> PHAuthorizationStatus {
        if #available(iOS 14, *) {
            return PHPhotoLibrary.authorizationStatus(for: .addOnly)
        } else {
            return PHPhotoLibrary.authorizationStatus()
        }
    }

    private func save(_ image: UIImage) async throws {
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        }
    }
}

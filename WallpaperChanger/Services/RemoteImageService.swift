import Foundation
import UIKit

struct RemoteImageService {
    struct RequestPayload: Codable {
        let topics: [String]
        let style: String
        let brightnessBoost: Double
    }

    struct ResponsePayload: Decodable {
        let imageUrl: URL
    }

    enum ServiceError: LocalizedError {
        case invalidResponse
        case unsupportedImage

        var errorDescription: String? {
            switch self {
            case .invalidResponse:
                return "The wallpaper service returned an unexpected response."
            case .unsupportedImage:
                return "The downloaded file is not a supported image."
            }
        }
    }

    let endpoint: URL
    var session: URLSession = .shared

    init(endpoint: URL = URL(string: "https://example.com/api/wallpapers")!, session: URLSession = .shared) {
        self.endpoint = endpoint
        self.session = session
    }

    func fetchImage(for preference: WallpaperPreference) async throws -> UIImage {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload = RequestPayload(
            topics: preference.selectedTopics.flatMap { $0.keywords },
            style: preference.preferredStyle.rawValue,
            brightnessBoost: preference.brightnessBoost
        )
        request.httpBody = try JSONEncoder().encode(payload)

        let (data, response) = try await session.data(for: request)
        let imageData: Data

        if let http = response as? HTTPURLResponse,
           http.mimeType == "application/json",
           let remote = try? JSONDecoder().decode(ResponsePayload.self, from: data) {
            let (fetchedImageData, _) = try await session.data(from: remote.imageUrl)
            imageData = fetchedImageData
        } else {
            imageData = data
        }

        if let image = UIImage(data: imageData) {
            return image
        }

        throw ServiceError.unsupportedImage
    }
}

struct PlaceholderRenderer {
    func render(for preference: WallpaperPreference, size: CGSize = CGSize(width: 1170, height: 2532)) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        let colors = gradientColors(from: preference)
        return renderer.image { context in
            let cgContext = context.cgContext
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let cgColors = colors.map { $0.cgColor }
            let gradient = CGGradient(colorsSpace: colorSpace, colors: cgColors as CFArray, locations: [0.0, 1.0])
            let start = CGPoint(x: 0, y: 0)
            let end = CGPoint(x: size.width, y: size.height)
            if let gradient {
                cgContext.drawLinearGradient(gradient, start: start, end: end, options: [])
            } else {
                cgContext.setFillColor(UIColor.systemBlue.cgColor)
                cgContext.fill(CGRect(origin: .zero, size: size))
            }

            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .center
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.preferredFont(forTextStyle: .title2),
                .foregroundColor: UIColor(white: 1, alpha: 0.85),
                .paragraphStyle: paragraph
            ]
            let text = preference.selectedTopics.first?.title ?? "Wallpaper"
            text.draw(in: CGRect(x: 0, y: size.height * 0.35, width: size.width, height: 80), withAttributes: attrs)
        }
    }

    private func gradientColors(from preference: WallpaperPreference) -> [UIColor] {
        let top = preference.selectedTopics.first?.accentColor ?? .blue
        let bottom = preference.selectedTopics.last?.accentColor ?? .purple
        return [UIColor(top), UIColor(bottom)]
    }
}

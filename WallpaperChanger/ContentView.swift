import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var viewModel = WallpaperViewModel()
    @State private var showErrorAlert = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    previewPanel
                    statusSection
                    actionButtons
                    PreferenceEditorView(preference: viewModel.bindingForPreference())
                        .padding(.bottom)
                }
                .padding()
            }
            .navigationTitle("Wallpaper Studio")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await viewModel.refreshWallpaper(force: true) }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.state == .loading)
                }
            }
            .refreshable {
                await viewModel.refreshWallpaper(force: true)
            }
            .task {
                await viewModel.refreshWallpaper(force: true)
            }
            .onChange(of: viewModel.state) { _, newValue in
                if case let .error(message) = newValue {
                    errorMessage = message
                    showErrorAlert = true
                }
            }
            .alert("Something went wrong", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private var previewPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemBackground))
                    .frame(height: 360)
                if let image = viewModel.currentImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 360)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(alignment: .bottomTrailing) {
                            Text(viewModel.lastUpdated?.formatted(date: .abbreviated, time: .shortened) ?? "Preview")
                                .font(.caption)
                                .padding(8)
                                .background(.thinMaterial, in: Capsule())
                                .padding(12)
                        }
                } else {
                    VStack(spacing: 12) {
                        ProgressView()
                            .controlSize(.large)
                        Text("Fetching your next wallpaper…")
                            .font(.headline)
                    }
                }
            }
        }
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Status")
                .font(.headline)
            Text(viewModel.statusMessage ?? "Idle")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            HStack {
                Button {
                    Task { await viewModel.refreshWallpaper(force: true) }
                } label: {
                    Label("Regenerate", systemImage: "wand.and.stars")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.state == .loading)

                Button {
                    Task {
                        try? await viewModel.saveCurrentWallpaper()
                    }
                } label: {
                    Label("Save", systemImage: "square.and.arrow.down")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(viewModel.currentImage == nil)
            }

            if let image = viewModel.currentImage {
                ShareLink(item: WallpaperShareItem(image: image)) {
                    Label("Share preview", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }
}

struct WallpaperShareItem: Transferable {
    let image: UIImage

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .image) { item in
            guard let data = item.image.pngData() else {
                throw WallpaperManagerError.photoLibraryDenied
            }
            return data
        }
    }
}

#Preview {
    ContentView()
}

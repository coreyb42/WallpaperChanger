import SwiftUI

struct PreferenceEditorView: View {
    @Binding var preference: WallpaperPreference

    var body: some View {
        Form {
            Section("Topics") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 8)], spacing: 8) {
                    ForEach(WallpaperTopic.catalog) { topic in
                        TopicChip(topic: topic, isSelected: preference.selectedTopics.contains(where: { $0.id == topic.id })) {
                            toggle(topic)
                        }
                    }
                }
            }

            Section("Style") {
                Picker("Wallpaper Style", selection: $preference.preferredStyle) {
                    ForEach(WallpaperPreference.Style.allCases) { style in
                        Text(style.title).tag(style)
                    }
                }
                Picker("Refresh", selection: $preference.refreshInterval) {
                    ForEach(WallpaperPreference.RefreshInterval.allCases) { interval in
                        Text(interval.title).tag(interval)
                    }
                }
            }

            Section("Delivery") {
                Toggle("Allow cellular downloads", isOn: $preference.allowCellularDownloads)
                Toggle("Auto-save to Photos", isOn: $preference.autoSaveToPhotos)
                VStack(alignment: .leading) {
                    Text("Brightness boost")
                    Slider(value: $preference.brightnessBoost, in: -0.2...0.4, step: 0.05)
                    Text(brightnessLabel)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var brightnessLabel: String {
        if preference.brightnessBoost == 0 { return "Neutral" }
        if preference.brightnessBoost > 0 { return "+\(Int(preference.brightnessBoost * 100))% brighter" }
        return "-\(Int(abs(preference.brightnessBoost) * 100))% darker"
    }

    private func toggle(_ topic: WallpaperTopic) {
        if let index = preference.selectedTopics.firstIndex(where: { $0.id == topic.id }) {
            preference.selectedTopics.remove(at: index)
        } else {
            preference.selectedTopics.append(topic)
        }
    }
}

private struct TopicChip: View {
    let topic: WallpaperTopic
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(topic.title)
                        .font(.headline)
                    Text(topic.keywords.joined(separator: ", "))
                        .font(.caption2)
                        .lineLimit(2)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.white)
                }
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? topic.accentColor : topic.accentColor.opacity(0.2))
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

import SwiftUI
import PhotosUI
import AVKit

struct MediaScreen: View {
    @Environment(AppViewModel.self) private var viewModel

    @State private var selectedTab = 0 // 0: videos, 1: images
    @State private var showImagePicker = false
    @State private var showVideoPicker = false
    @State private var selectedImageItems: [PhotosPickerItem] = []
    @State private var selectedVideoItems: [PhotosPickerItem] = []
    @State private var isMultiSelectMode = false
    @State private var selectedIndices: Set<Int> = []
    @State private var fullScreenVideoURL: URL? = nil
    @State private var fullScreenImageURL: URL? = nil
    @State private var showFABMenu = false

    private var localImages: [(url: URL, thumbnail: URL?)] {
        MediaManager.scanImages()
    }

    private var localVideos: [(url: URL, thumbnail: URL?)] {
        MediaManager.scanVideos()
    }

    private var currentItems: [(url: URL, thumbnail: URL?)] {
        selectedTab == 0 ? localVideos : localImages
    }

    private let columns = [
        GridItem(.flexible(), spacing: 4),
        GridItem(.flexible(), spacing: 4),
        GridItem(.flexible(), spacing: 4)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Tab picker
                Picker("类型", selection: $selectedTab) {
                    Text("视频 (\(localVideos.count))").tag(0)
                    Text("图片 (\(localImages.count))").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, AppTheme.Padding.page)
                .padding(.vertical, AppTheme.Spacing.sm)

                // Grid content
                ZStack(alignment: .bottomTrailing) {
                    if currentItems.isEmpty {
                        emptyState
                    } else {
                        mediaGrid
                    }

                    // FAB area
                    fabButton
                }
            }
            .navigationTitle("媒体")
            .toolbar {
                if !currentItems.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(isMultiSelectMode ? "完成" : "选择") {
                            isMultiSelectMode.toggle()
                            if !isMultiSelectMode {
                                selectedIndices.removeAll()
                            }
                        }
                    }
                }

                if isMultiSelectMode && !selectedIndices.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(role: .destructive) {
                            deleteSelected()
                        } label: {
                            Label("删除(\(selectedIndices.count))", systemImage: "trash")
                        }
                    }
                }
            }
            .photosPicker(
                isPresented: $showImagePicker,
                selection: $selectedImageItems,
                maxSelectionCount: 20,
                matching: .images
            )
            .photosPicker(
                isPresented: $showVideoPicker,
                selection: $selectedVideoItems,
                maxSelectionCount: 10,
                matching: .videos
            )
            .onChange(of: selectedImageItems) { _, newItems in
                Task { await importImages(newItems) }
            }
            .onChange(of: selectedVideoItems) { _, newItems in
                Task { await importVideos(newItems) }
            }
            .fullScreenCover(item: $fullScreenVideoURL) { url in
                VideoPlayerView(url: url)
            }
            .fullScreenCover(item: $fullScreenImageURL) { url in
                ImagePreviewView(url: url)
            }
        }
    }

    // MARK: - Media Grid
    private var mediaGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(0..<currentItems.count, id: \.self) { index in
                    let item = currentItems[index]
                    mediaCell(item: item, index: index)
                }
            }
            .padding(4)
            .padding(.bottom, 80)
        }
    }

    private func mediaCell(item: (url: URL, thumbnail: URL?), index: Int) -> some View {
        let isSelected = selectedIndices.contains(index)

        return Button {
            if isMultiSelectMode {
                if isSelected {
                    selectedIndices.remove(index)
                } else {
                    selectedIndices.insert(index)
                }
            } else {
                if selectedTab == 0 {
                    fullScreenVideoURL = item.url
                } else {
                    fullScreenImageURL = item.url
                }
            }
        } label: {
            ZStack(alignment: .topTrailing) {
                if let thumbURL = item.thumbnail,
                   let thumbData = try? Data(contentsOf: thumbURL),
                   let uiImage = UIImage(data: thumbData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(1, contentMode: .fill)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .aspectRatio(1, contentMode: .fill)
                        .overlay {
                            Image(systemName: selectedTab == 0 ? "video.fill" : "photo.fill")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                        }
                }

                // Video indicator
                if selectedTab == 0 {
                    Image(systemName: "play.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.white)
                        .padding(4)
                }

                // Selection indicator
                if isMultiSelectMode {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isSelected ? AppTheme.primary : .white)
                        .shadow(radius: 2)
                        .padding(6)
                }
            }
        }
        .buttonStyle(.plain)
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }

    // MARK: - FAB
    private var fabButton: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            if showFABMenu {
                Button {
                    showFABMenu = false
                    showVideoPicker = true
                } label: {
                    Label("添加视频", systemImage: "video.badge.plus")
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                }

                Button {
                    showFABMenu = false
                    showImagePicker = true
                } label: {
                    Label("添加图片", systemImage: "photo.badge.plus")
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                }
            }

            Button {
                withAnimation(.spring(duration: 0.25)) {
                    showFABMenu.toggle()
                }
            } label: {
                Image(systemName: showFABMenu ? "xmark" : "plus")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(AppTheme.primary)
                    .clipShape(Circle())
                    .shadow(color: AppTheme.primary.opacity(0.4), radius: 8, y: 4)
                    .rotationEffect(.degrees(showFABMenu ? 90 : 0))
            }
        }
        .padding(.trailing, AppTheme.Padding.page + 4)
        .padding(.bottom, AppTheme.Padding.page + 4)
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: selectedTab == 0 ? "video.slash" : "photo.on.rectangle.angled")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(selectedTab == 0 ? "暂无视频" : "暂无图片")
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Import
    private func importImages(_ items: [PhotosPickerItem]) async {
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self) {
                let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".jpg")
                try? data.write(to: tempURL)
                if let relativePath = MediaManager.saveImage(from: tempURL) {
                    viewModel.addMedia(type: "image", uri: relativePath, title: "", description: "")
                }
                try? FileManager.default.removeItem(at: tempURL)
            }
        }
        selectedImageItems.removeAll()
    }

    private func importVideos(_ items: [PhotosPickerItem]) async {
        for item in items {
            if let movie = try? await item.loadTransferable(type: VideoTransferable.self) {
                if let relativePath = MediaManager.saveVideo(from: movie.url) {
                    viewModel.addMedia(type: "video", uri: relativePath, title: "", description: "")
                }
            }
        }
        selectedVideoItems.removeAll()
    }

    // MARK: - Delete
    private func deleteSelected() {
        let items = currentItems
        let sorted = selectedIndices.sorted(by: >)
        for index in sorted {
            guard index < items.count else { continue }
            let item = items[index]
            let relativePath = item.url.lastPathComponent
            let prefix = selectedTab == 0 ? "Videos/" : "Images/"
            MediaManager.deleteFile(relativePath: prefix + relativePath)
        }
        selectedIndices.removeAll()
        isMultiSelectMode = false
    }
}

// MARK: - Video Transferable
struct VideoTransferable: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { video in
            SentTransferredFile(video.url)
        } importing: { received in
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(received.file.lastPathComponent)
            try FileManager.default.copyItem(at: received.file, to: tempURL)
            return Self(url: tempURL)
        }
    }
}

// MARK: - URL Identifiable
extension URL: @retroactive Identifiable {
    public var id: String { absoluteString }
}

// MARK: - Video Player View
struct VideoPlayerView: View {
    let url: URL
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topLeading) {
            VideoPlayer(player: AVPlayer(url: url))
                .ignoresSafeArea()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title)
                    .foregroundStyle(.white)
                    .shadow(radius: 4)
            }
            .padding(.top, 50)
            .padding(.leading, 20)
        }
        .background(.black)
    }
}

// MARK: - Image Preview View
struct ImagePreviewView: View {
    let url: URL
    @Environment(\.dismiss) private var dismiss
    @State private var scale: CGFloat = 1.0

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black.ignoresSafeArea()

            if let data = try? Data(contentsOf: url),
               let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .scaleEffect(scale)
                    .gesture(
                        MagnifyGesture()
                            .onChanged { value in
                                scale = value.magnification
                            }
                            .onEnded { _ in
                                withAnimation { scale = 1.0 }
                            }
                    )
            }

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title)
                    .foregroundStyle(.white)
                    .shadow(radius: 4)
            }
            .padding(.top, 50)
            .padding(.leading, 20)
        }
    }
}

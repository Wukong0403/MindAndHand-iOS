import Foundation
import UIKit
import AVFoundation

final class MediaManager {
    // MARK: - Directories
    static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }

    static var imagesDirectory: URL {
        let dir = documentsDirectory.appendingPathComponent("Images")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    static var videosDirectory: URL {
        let dir = documentsDirectory.appendingPathComponent("Videos")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    static var thumbnailsDirectory: URL {
        let dir = documentsDirectory.appendingPathComponent("thumbnails")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    // MARK: - Save Media
    static func saveImage(from sourceURL: URL) -> String? {
        let fileName = "\(Int(Date().timeIntervalSince1970))_\(UUID().uuidString.prefix(8)).jpg"
        let destURL = imagesDirectory.appendingPathComponent(fileName)

        do {
            if sourceURL.startAccessingSecurityScopedResource() {
                defer { sourceURL.stopAccessingSecurityScopedResource() }
                let data = try Data(contentsOf: sourceURL)
                try data.write(to: destURL)
            } else {
                let data = try Data(contentsOf: sourceURL)
                try data.write(to: destURL)
            }

            generateImageThumbnail(for: destURL)
            return "Images/\(fileName)"
        } catch {
            print("Save image failed: \(error)")
            return nil
        }
    }

    static func saveVideo(from sourceURL: URL) -> String? {
        let ext = sourceURL.pathExtension.isEmpty ? "mp4" : sourceURL.pathExtension
        let fileName = "\(Int(Date().timeIntervalSince1970))_\(UUID().uuidString.prefix(8)).\(ext)"
        let destURL = videosDirectory.appendingPathComponent(fileName)

        do {
            if sourceURL.startAccessingSecurityScopedResource() {
                defer { sourceURL.stopAccessingSecurityScopedResource() }
                let data = try Data(contentsOf: sourceURL)
                try data.write(to: destURL)
            } else {
                let data = try Data(contentsOf: sourceURL)
                try data.write(to: destURL)
            }

            generateVideoThumbnail(for: destURL)
            return "Videos/\(fileName)"
        } catch {
            print("Save video failed: \(error)")
            return nil
        }
    }

    // MARK: - Get File URL
    static func fileURL(for relativePath: String) -> URL {
        documentsDirectory.appendingPathComponent(relativePath)
    }

    // MARK: - Get Thumbnail
    static func thumbnailURL(for relativePath: String) -> URL? {
        let name = (relativePath as NSString).lastPathComponent
        let thumbName = "\(name)_thumb.jpg"
        let url = thumbnailsDirectory.appendingPathComponent(thumbName)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    // MARK: - Delete
    static func deleteFile(relativePath: String) {
        let fileURL = documentsDirectory.appendingPathComponent(relativePath)
        try? FileManager.default.removeItem(at: fileURL)

        // Delete thumbnail
        let name = (relativePath as NSString).lastPathComponent
        let thumbURL = thumbnailsDirectory.appendingPathComponent("\(name)_thumb.jpg")
        try? FileManager.default.removeItem(at: thumbURL)
    }

    // MARK: - Storage Size
    static func getMediaStorageSize() -> Double {
        let fm = FileManager.default
        var totalSize: Int64 = 0

        for dir in [imagesDirectory, videosDirectory, thumbnailsDirectory] {
            totalSize += calculateDirectorySize(dir)
        }

        return Double(totalSize) / (1024.0 * 1024.0) // MB
    }

    static func clearAllMedia() {
        let fm = FileManager.default
        for dir in [imagesDirectory, videosDirectory, thumbnailsDirectory] {
            try? fm.removeItem(at: dir)
        }
        // Recreate directories
        _ = imagesDirectory
        _ = videosDirectory
        _ = thumbnailsDirectory
    }

    // MARK: - Scan Local Media
    static func scanImages() -> [(url: URL, thumbnail: URL?)] {
        scanDirectory(imagesDirectory, extensions: ["jpg", "jpeg", "png", "gif", "webp", "heic", "heif"])
    }

    static func scanVideos() -> [(url: URL, thumbnail: URL?)] {
        scanDirectory(videosDirectory, extensions: ["mp4", "mov", "m4v", "avi", "mkv", "webm"])
    }

    // MARK: - Private Helpers
    private static func scanDirectory(_ directory: URL, extensions: [String]) -> [(url: URL, thumbnail: URL?)] {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: .skipsHiddenFiles
        ) else { return [] }

        return files
            .filter { extensions.contains($0.pathExtension.lowercased()) }
            .sorted { url1, url2 in
                let date1 = (try? url1.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
                let date2 = (try? url2.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date.distantPast
                return date1 > date2
            }
            .map { url in
                let name = url.lastPathComponent
                let thumbURL = thumbnailsDirectory.appendingPathComponent("\(name)_thumb.jpg")
                let thumb = fm.fileExists(atPath: thumbURL.path) ? thumbURL : nil
                return (url: url, thumbnail: thumb)
            }
    }

    private static func calculateDirectorySize(_ url: URL) -> Int64 {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey]) else { return 0 }

        var totalSize: Int64 = 0
        while let fileURL = enumerator.nextObject() as? URL {
            if let size = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                totalSize += Int64(size)
            }
        }
        return totalSize
    }

    // MARK: - Thumbnail Generation
    private static func generateImageThumbnail(for imageURL: URL) {
        guard let imageData = try? Data(contentsOf: imageURL),
              let image = UIImage(data: imageData) else { return }

        let targetSize: CGFloat = 400
        let scale = min(targetSize / image.size.width, targetSize / image.size.height)
        let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)

        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let thumbnail = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        if let thumbData = thumbnail?.jpegData(compressionQuality: 0.85) {
            let thumbName = "\(imageURL.lastPathComponent)_thumb.jpg"
            let thumbURL = thumbnailsDirectory.appendingPathComponent(thumbName)
            try? thumbData.write(to: thumbURL)
        }
    }

    private static func generateVideoThumbnail(for videoURL: URL) {
        let asset = AVURLAsset(url: videoURL)
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        imageGenerator.maximumSize = CGSize(width: 400, height: 400)

        let time = CMTime(seconds: 0, preferredTimescale: 600)
        guard let cgImage = try? imageGenerator.copyCGImage(at: time, actualTime: nil) else { return }

        let image = UIImage(cgImage: cgImage)
        if let thumbData = image.jpegData(compressionQuality: 0.85) {
            let thumbName = "\(videoURL.lastPathComponent)_thumb.jpg"
            let thumbURL = thumbnailsDirectory.appendingPathComponent(thumbName)
            try? thumbData.write(to: thumbURL)
        }
    }
}

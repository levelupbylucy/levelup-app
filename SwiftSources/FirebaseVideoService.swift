import Foundation

#if canImport(FirebaseStorage)
import FirebaseStorage
#endif

struct LucyVideo: Identifiable, Equatable {
    var id: String
    var title: String
    var storagePath: String
    var thumbnailPath: String
    var durationLabel: String
    var createdAt: Date?
}

final class FirebaseVideoService {
    static let defaultVideos = [
        LucyVideo(id: "video_03", title: "Building your future self", storagePath: "assets/videos/video_03.mp4", thumbnailPath: "assets/videos/video_03.jpg", durationLabel: "3:20", createdAt: nil),
        LucyVideo(id: "video_02", title: "What to do when motivation disappears", storagePath: "assets/videos/video_02.mp4", thumbnailPath: "assets/videos/video_02.jpg", durationLabel: "4:58", createdAt: nil),
        LucyVideo(id: "video_01", title: "Small steps, real momentum", storagePath: "assets/videos/video_01.mp4", thumbnailPath: "assets/videos/video_01.jpg", durationLabel: "0:00", createdAt: nil)
    ]

    private let videoFolderPath = "assets/videos"

    func latestVideos(limit: Int = 6) async throws -> [LucyVideo] {
        #if canImport(FirebaseStorage)
        let folder = Storage.storage().reference(withPath: videoFolderPath)
        let result = try await folder.listAll()
        let videos = await result.items
            .filter { $0.name.lowercased().hasSuffix(".mp4") }
            .asyncCompactMap { reference -> LucyVideo? in
                let metadata = try? await reference.getMetadata()
                let id = reference.name.deletingPathExtension
                let thumbnailPath = "\(self.videoFolderPath)/\(id).jpg"

                return LucyVideo(
                    id: id,
                    title: Self.title(for: id),
                    storagePath: reference.fullPath,
                    thumbnailPath: thumbnailPath,
                    durationLabel: "",
                    createdAt: metadata?.timeCreated
                )
            }

        return videos
            .sorted { first, second in
                switch (first.createdAt, second.createdAt) {
                case let (firstDate?, secondDate?):
                    return firstDate > secondDate
                case (_?, nil):
                    return true
                case (nil, _?):
                    return false
                case (nil, nil):
                    return first.id > second.id
                }
            }
            .prefix(limit)
            .map { $0 }
        #else
        return Self.defaultVideos.prefix(limit).map { $0 }
        #endif
    }

    func downloadURL(for storagePath: String) async throws -> URL? {
        #if canImport(FirebaseStorage)
        return try await Storage.storage().reference(withPath: storagePath).downloadURL()
        #else
        return nil
        #endif
    }

    private static func title(for id: String) -> String {
        if let defaultVideo = defaultVideos.first(where: { $0.id == id }) {
            return defaultVideo.title
        }

        return id
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
    }
}

private extension String {
    var deletingPathExtension: String {
        (self as NSString).deletingPathExtension
    }
}

private extension Sequence {
    func asyncCompactMap<T>(_ transform: (Element) async -> T?) async -> [T] {
        var values: [T] = []

        for element in self {
            if let value = await transform(element) {
                values.append(value)
            }
        }

        return values
    }
}

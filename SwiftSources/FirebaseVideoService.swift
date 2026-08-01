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
}

final class FirebaseVideoService {
    static let defaultVideos = [
        LucyVideo(id: "video_01", title: "Small steps, real momentum", storagePath: "assets/videos/video_01.mp4", thumbnailPath: "assets/videos/video_02.jpg", durationLabel: "0:00"),
        LucyVideo(id: "video_02", title: "What to do when motivation disappears", storagePath: "assets/videos/video_02.mp4", thumbnailPath: "assets/videos/video_01.jpg", durationLabel: "4:58"),
        LucyVideo(id: "video_03", title: "Building your future self", storagePath: "assets/videos/video_03.mp4", thumbnailPath: "assets/videos/video_03.jpg", durationLabel: "3:20")
    ]

    func downloadURL(for storagePath: String) async throws -> URL? {
        #if canImport(FirebaseStorage)
        return try await Storage.storage().reference(withPath: storagePath).downloadURL()
        #else
        return nil
        #endif
    }
}

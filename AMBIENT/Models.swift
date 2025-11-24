//
//  Models.swift
//  AMBIENT
//
//  Defines AmbientScene and Playlist plus sample data.
//

import Foundation

struct AmbientScene: Identifiable, Hashable {
    let id: UUID
    let title: String
    let thumbnailURL: URL?
    let videoURL: URL
    let tags: [String]

    init(id: UUID = UUID(), title: String, thumbnailURL: URL?, videoURL: URL, tags: [String] = []) {
        self.id = id
        self.title = title
        self.thumbnailURL = thumbnailURL
        self.videoURL = videoURL
        self.tags = tags
    }
}

struct Playlist: Identifiable, Hashable {
    let id: UUID
    let title: String
    let sceneIDs: [UUID]
}

struct UserProfile: Identifiable, Hashable {
    let id: UUID
    let name: String
    let colorHex: String

    init(id: UUID = UUID(), name: String, colorHex: String) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
    }
}

enum SampleData {
    static let scenes: [AmbientScene] = [
        AmbientScene(
            title: "Ocean Waves",
            thumbnailURL: URL(string: "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200&q=80&auto=format&fit=crop"),
            videoURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4")!,
            tags: ["Calm", "Blue", "Water"]
        ),
        AmbientScene(
            title: "Cozy Fireplace",
            thumbnailURL: URL(string: "https://images.unsplash.com/photo-1519681393784-d120267933ba?w=1200&q=80&auto=format&fit=crop"),
            videoURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4")!,
            tags: ["Warm", "Cozy"]
        ),
        AmbientScene(
            title: "City at Night",
            thumbnailURL: URL(string: "https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=1200&q=80&auto=format&fit=crop"),
            videoURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4")!,
            tags: ["Neon", "Night"]
        ),
        AmbientScene(
            title: "Forest Rain",
            thumbnailURL: URL(string: "https://images.unsplash.com/photo-1509021436665-8f07dbf5bf1d?w=1200&q=80&auto=format&fit=crop"),
            videoURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4")!,
            tags: ["Green", "Rain"]
        )
    ]

    static let playlists: [Playlist] = {
        let ids = scenes.map { $0.id }
        return [
            Playlist(id: UUID(), title: "Calm Evening", sceneIDs: [ids[0], ids[1]]),
            Playlist(id: UUID(), title: "Deep Focus", sceneIDs: [ids[2], ids[3]]),
            Playlist(id: UUID(), title: "Cozy Home", sceneIDs: [ids[1], ids[0]])
        ]
    }()

    static let users: [UserProfile] = [
        UserProfile(name: "Alex", colorHex: "#8E7CC3"),
        UserProfile(name: "Sam", colorHex: "#6FA8DC"),
        UserProfile(name: "Riley", colorHex: "#93C47D"),
        UserProfile(name: "Taylor", colorHex: "#E06666")
    ]
}

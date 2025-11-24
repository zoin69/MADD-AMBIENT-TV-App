import Foundation
import Combine

final class AppState: ObservableObject {
    @Published var currentUserID: UUID? {
        didSet { persist() }
    }

    @Published private(set) var favoritesByUser: [UUID: Set<UUID>] = [:] {
        didSet { persist() }
    }

    var currentUser: UserProfile? {
        guard let id = currentUserID else { return nil }
        return SampleData.users.first(where: { $0.id == id })
    }

    init() {
        restore()
    }

    func isFavorite(sceneID: UUID) -> Bool {
        guard let uid = currentUserID else { return false }
        return favoritesByUser[uid]?.contains(sceneID) ?? false
    }

    func toggleFavorite(sceneID: UUID) {
        guard let uid = currentUserID else { return }
        var set = favoritesByUser[uid] ?? []
        if set.contains(sceneID) { set.remove(sceneID) } else { set.insert(sceneID) }
        favoritesByUser[uid] = set
    }

    func switchUser(_ id: UUID) {
        print("[AppState] switchUser ->", id)
        currentUserID = id
    }
}

private extension AppState {
    struct PersistModel: Codable { let currentUserID: String?; let favorites: [String: [String]] }

    func persist() {
        print("[AppState] persist currentUserID=\(String(describing: currentUserID)) favoritesByUser.count=\(favoritesByUser.count)")
        let favs = favoritesByUser.reduce(into: [String: [String]]()) { acc, entry in
            acc[entry.key.uuidString] = entry.value.map { $0.uuidString }
        }
        let model = PersistModel(currentUserID: currentUserID?.uuidString, favorites: favs)
        if let data = try? JSONEncoder().encode(model) {
            UserDefaults.standard.set(data, forKey: "AppStatePersist")
        }
    }

    func restore() {
        guard let data = UserDefaults.standard.data(forKey: "AppStatePersist"),
              let model = try? JSONDecoder().decode(PersistModel.self, from: data) else { return }
        if let idStr = model.currentUserID, let id = UUID(uuidString: idStr) { currentUserID = id }
        var dict: [UUID: Set<UUID>] = [:]
        for (k, v) in model.favorites {
            if let uid = UUID(uuidString: k) {
                dict[uid] = Set(v.compactMap(UUID.init))
            }
        }
        favoritesByUser = dict
    }
}

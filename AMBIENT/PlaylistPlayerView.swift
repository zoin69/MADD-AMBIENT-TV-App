import SwiftUI
import AVKit
import Combine

final class PlaylistPlayerViewModel: ObservableObject {
    @Published var isPlaying: Bool = true
    @Published private(set) var currentIndex: Int = 0

    let playlist: Playlist
    let scenes: [AmbientScene]
    let player: AVPlayer

    private var endObserver: Any?

    init(playlist: Playlist, scenes: [AmbientScene]) {
        self.playlist = playlist
        self.scenes = scenes
        let firstURL = scenes.first?.videoURL ?? URL(string: "about:blank")!
        self.player = AVPlayer(url: firstURL)
        self.player.actionAtItemEnd = .none
        addLooping()
    }

    deinit {
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
    }

    private func addLooping() {
        endObserver = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: nil, queue: .main) { [weak self] _ in
            self?.advance()
        }
    }

    func play() {
        isPlaying = true
        player.play()
    }

    func pause() {
        isPlaying = false
        player.pause()
    }

    func load(index: Int) {
        guard scenes.indices.contains(index) else { return }
        currentIndex = index
        let url = scenes[index].videoURL
        let item = AVPlayerItem(url: url)
        player.replaceCurrentItem(with: item)
        if isPlaying { player.play() }
    }

    func advance() {
        let next = (currentIndex + 1) % scenes.count
        load(index: next)
    }

    func previous() {
        let prev = (currentIndex - 1 + scenes.count) % scenes.count
        load(index: prev)
    }

    var currentScene: AmbientScene? { scenes.indices.contains(currentIndex) ? scenes[currentIndex] : nil }
}

struct PlaylistPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    @StateObject private var vm: PlaylistPlayerViewModel

    init(playlist: Playlist) {
        let scenes = playlist.sceneIDs.compactMap { id in SampleData.scenes.first(where: { $0.id == id }) }
        _vm = StateObject(wrappedValue: PlaylistPlayerViewModel(playlist: playlist, scenes: scenes))
    }

    var body: some View {
        ZStack {
            VideoPlayer(player: vm.player)
                .ignoresSafeArea()
                .onAppear { vm.load(index: 0); vm.play() }
                .onDisappear { vm.pause() }

            if let scene = vm.currentScene {
                PlaylistOverlay(
                    title: scene.title,
                    isPlaying: vm.isPlaying,
                    isFavorite: appState.isFavorite(sceneID: scene.id),
                    onBack: { dismiss() },
                    onPrev: { vm.previous() },
                    onNext: { vm.advance() },
                    onTogglePlay: { vm.isPlaying ? vm.pause() : vm.play() },
                    onToggleFavorite: { appState.toggleFavorite(sceneID: scene.id) },
                    progressText: "\(vm.currentIndex + 1)/\(vm.scenes.count)"
                )
            }
        }
        .background(Color.black)
    }
}

private struct PlaylistOverlay: View {
    let title: String
    let isPlaying: Bool
    let isFavorite: Bool
    let onBack: () -> Void
    let onPrev: () -> Void
    let onNext: () -> Void
    let onTogglePlay: () -> Void
    let onToggleFavorite: () -> Void
    let progressText: String

    @State private var show: Bool = true

    var body: some View {
        VStack {
            HStack(spacing: 20) {
                Button(action: onBack) {
                    Label("Back", systemImage: "chevron.left").labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderedProminent)
                .tint(.white)
                .foregroundStyle(.black)
                .focusable()

                Spacer()

                Text(title)
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundColor(.white)

                Text(progressText)
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.8))

                Spacer()

                Button(action: onPrev) { Label("Prev", systemImage: "backward.fill").labelStyle(.titleAndIcon) }
                    .buttonStyle(.borderedProminent)
                    .tint(.white)
                    .foregroundStyle(.black)
                    .focusable()

                Button(action: onTogglePlay) { Label(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill").labelStyle(.titleAndIcon) }
                    .buttonStyle(.borderedProminent)
                    .tint(.white)
                    .foregroundStyle(.black)
                    .focusable()

                Button(action: onNext) { Label("Next", systemImage: "forward.fill").labelStyle(.titleAndIcon) }
                    .buttonStyle(.borderedProminent)
                    .tint(.white)
                    .foregroundStyle(.black)
                    .focusable()

                Button(action: onToggleFavorite) {
                    Label(isFavorite ? "Unfavorite" : "Favorite", systemImage: isFavorite ? "heart.fill" : "heart").labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderedProminent)
                .tint(.white)
                .foregroundStyle(isFavorite ? .red : .black)
                .focusable()
            }
            .padding(.horizontal, 60)
            .padding(.top, 40)
            .opacity(show ? 1 : 0)

            Spacer()
        }
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(.easeInOut(duration: 0.25)) { show.toggle() } }
    }
}

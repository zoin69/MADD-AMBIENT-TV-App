//
//  PlayerView.swift
//  AMBIENT
//
//  Full-screen looping player with minimal overlay controls.
//

import SwiftUI
import AVKit
import Combine

final class PlayerViewModel: ObservableObject {
    @Published var isPlaying: Bool = true
    let scene: AmbientScene
    let player: AVPlayer

    private var endObserver: Any?

    init(scene: AmbientScene) {
        self.scene = scene
        self.player = AVPlayer(url: scene.videoURL)
        self.player.actionAtItemEnd = .none
        addLooping()
    }

    deinit {
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
    }

    private func addLooping() {
        endObserver = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: player.currentItem, queue: .main) { [weak self] _ in
            guard let self else { return }
            self.player.seek(to: .zero)
            if self.isPlaying { self.player.play() }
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
}

private struct OverlayButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.titleAndIcon)
                .padding(.vertical, 10)
                .padding(.horizontal, 18)
                .background(Color.white.opacity(0.06))
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(Color.white.opacity(focused ? 0.95 : 0.25), lineWidth: focused ? 3 : 1)
                )
                .foregroundColor(.white)
        }
        .buttonStyle(.plain)
        .focusEffectDisabled(true)
        .focused($focused)
    }
}

struct PlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    @StateObject private var vm: PlayerViewModel
    @State private var volume: Float = 1.0

    init(scene: AmbientScene) {
        _vm = StateObject(wrappedValue: PlayerViewModel(scene: scene))
    }

    var body: some View {
        ZStack {
            VideoPlayer(player: vm.player)
                .ignoresSafeArea()
                .onAppear { vm.player.volume = volume; vm.play() }
                .onDisappear { vm.pause() }

            ControlOverlay(
                isPlaying: vm.isPlaying,
                isFavorite: appState.isFavorite(sceneID: vm.scene.id),
                onBack: { dismiss() },
                onTogglePlay: {
                vm.isPlaying ? vm.pause() : vm.play()
                },
                onToggleFavorite: { appState.toggleFavorite(sceneID: vm.scene.id) },
                title: vm.scene.title,
                volume: $volume
            )
        }
        .background(Color.black)
        .onChange(of: volume) { _, new in
            vm.player.volume = new
        }
    }
}

private struct ControlOverlay: View {
    let isPlaying: Bool
    let isFavorite: Bool
    let onBack: () -> Void
    let onTogglePlay: () -> Void
    let onToggleFavorite: () -> Void
    let title: String
    @Binding var volume: Float

    @State private var show: Bool = true
    @State private var hideWorkItem: DispatchWorkItem?

    private func restartHideTimer() {
        hideWorkItem?.cancel()
        let item = DispatchWorkItem { withAnimation(.easeInOut(duration: 0.25)) { show = false } }
        hideWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: item)
    }

    var body: some View {
        VStack {
            HStack {
                OverlayButton(title: "Back", systemImage: "chevron.left") { show = true; restartHideTimer(); onBack() }

                Spacer()

                Text(title)
                    .font(.system(size: 48, weight: .semibold))
                    .foregroundColor(.white)

                Spacer()

                OverlayButton(title: isFavorite ? "Unfavorite" : "Favorite", systemImage: isFavorite ? "heart.fill" : "heart") { show = true; restartHideTimer(); onToggleFavorite() }

                OverlayButton(title: isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill") { show = true; restartHideTimer(); onTogglePlay() }
            }
            .padding(.horizontal, 60)
            .padding(.top, 40)
            .opacity(show ? 1 : 0)

            HStack(spacing: 20) {
                Button(action: { volume = max(0.0, volume - 0.1); show = true; restartHideTimer() }) {
                    Image(systemName: "minus.circle.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 40))
                }
                .buttonStyle(.plain)
                .focusable(false)

                Image(systemName: "speaker.fill")
                    .foregroundColor(.white)

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 420, height: 10)
                    Capsule()
                        .fill(Color.white)
                        .frame(width: 420 * CGFloat(max(0, min(1, volume))), height: 10)
                }

                Image(systemName: "speaker.wave.3.fill")
                    .foregroundColor(.white)

                Button(action: { volume = min(1.0, volume + 0.1); show = true; restartHideTimer() }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 40))
                }
                .buttonStyle(.plain)
                .focusable(false)
            }
            .padding(.top, 120)
            .padding(.horizontal, 60)
            .opacity(show ? 1 : 0)

            Spacer()
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.25)) { show.toggle() }
            if show { restartHideTimer() }
        }
        .onAppear { restartHideTimer() }
    }
}

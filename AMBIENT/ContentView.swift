//
//  ContentView.swift
//  AMBIENT
//
//  Home grid of ambient scenes for tvOS
//

import SwiftUI
import AVKit

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var showFavoritesOnly: Bool = false
    @FocusState private var favFocused: Bool
    private let columns: [GridItem] = Array(repeating: GridItem(.fixed(380), spacing: 40), count: 3)

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 32) {
                HStack(spacing: 32) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("RelaxLoop")
                            .font(.system(size: 72, weight: .bold))
                            .foregroundColor(.white)
                        if let name = appState.currentUser?.name {
                            Text("Welcome, \(name)")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    Spacer()

                    Toggle(isOn: $showFavoritesOnly) {
                        Text("Favorites")
                            .font(.title3)
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .toggleStyle(.switch)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 14)
                    .background(Color.white.opacity(0.06))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().stroke(Color(hex: appState.currentUser?.colorHex ?? "#FFFFFF").opacity(favFocused ? 0.9 : 0.0), lineWidth: 3)
                    )
                    .focusEffectDisabled(true)
                    .focused($favFocused)

                    SwitchUserButton()
                }
                .padding(.top, 40)

                ScrollView {
                    // Playlists rail
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Playlists")
                            .font(.title)
                            .foregroundColor(.white)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 28) {
                                ForEach(SampleData.playlists) { playlist in
                                    NavigationLink(destination: PlaylistPlayerView(playlist: playlist)) {
                                        PlaylistCard(playlist: playlist)
                                    }
                                    .buttonStyle(.plain)
                                    .focusEffectDisabled(true)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                    }
                    .padding(.bottom, 24)

                    // Scenes grid
                    LazyVGrid(columns: columns, spacing: 40) {
                        ForEach(filteredScenes) { scene in
                            NavigationLink(destination: PlayerView(scene: scene)) {
                                SceneCard(scene: scene)
                            }
                            .buttonStyle(.plain)
                            .focusEffectDisabled(true)
                        }
                    }
                    .padding(.bottom, 60)
                }
            }
            .padding(.horizontal, 80)
            .background(
                LinearGradient(
                    colors: [
                        Color(hex: "#0F2027"),
                        Color(hex: "#203A43"),
                        Color(hex: "#2C5364")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ).ignoresSafeArea()
            )
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

private extension ContentView {
    var filteredScenes: [AmbientScene] {
        if !showFavoritesOnly { return SampleData.scenes }
        return SampleData.scenes.filter { appState.isFavorite(sceneID: $0.id) }
    }
}

private struct SceneCard: View {
    let scene: AmbientScene
    @FocusState private var isFocused: Bool
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: scene.thumbnailURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure(_):
                    Color.gray.opacity(0.3)
                case .empty:
                    Color.gray.opacity(0.1)
                @unknown default:
                    Color.gray
                }
            }
            .frame(width: 380, height: 214)
            .clipped()

            LinearGradient(gradient: Gradient(colors: [Color.black.opacity(0.0), Color.black.opacity(0.7)]), startPoint: .center, endPoint: .bottom)
                .frame(height: 120)
                .frame(maxWidth: .infinity, alignment: .bottom)
                .offset(y: 47)

            Text(scene.title)
                .font(.title2)
                .bold()
                .foregroundColor(.white)
                .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color(hex: appState.currentUser?.colorHex ?? "#FFFFFF").opacity(isFocused ? 0.9 : 0.0), lineWidth: 4)
        )
        .shadow(color: Color.black.opacity(isFocused ? 0.5 : 0.0), radius: isFocused ? 24 : 0, x: 0, y: 12)
        .overlay(alignment: .topTrailing) {
            Button(action: { appState.toggleFavorite(sceneID: scene.id) }) {
                Image(systemName: appState.isFavorite(sceneID: scene.id) ? "heart.fill" : "heart")
                    .foregroundColor(appState.isFavorite(sceneID: scene.id) ? Color(hex: appState.currentUser?.colorHex ?? "#FF3B30") : .white)
                    .font(.system(size: 36))
                    .padding(12)
                    .background(Color.black.opacity(0.35))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .focusable()
            .padding(12)
        }
        .scaleEffect(isFocused ? 1.06 : 1.0)
        .animation(.easeOut(duration: 0.2), value: isFocused)
        .focusable(true)
        .focusEffectDisabled(true)
        .focused($isFocused)
    }
}

private struct PlaylistCard: View {
    let playlist: Playlist
    @FocusState private var isFocused: Bool

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(gradient: Gradient(colors: [Color.white.opacity(0.10), Color.white.opacity(0.03)]), startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(width: 520, height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(Color.white.opacity(isFocused ? 0.9 : 0.15), lineWidth: isFocused ? 4 : 1)
                )

            VStack(alignment: .leading, spacing: 6) {
                Text(playlist.title)
                    .font(.title2)
                    .bold()
                    .foregroundColor(.white)
                Text("\(playlist.sceneIDs.count) scenes")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(16)
        }
        .shadow(color: Color.black.opacity(isFocused ? 0.45 : 0.0), radius: isFocused ? 22 : 0, x: 0, y: 12)
        .focusable(true)
        .focusEffectDisabled(true)
        .focused($isFocused)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}

private struct SwitchUserButton: View {
    @EnvironmentObject private var appState: AppState
    @FocusState private var isFocused: Bool

    var body: some View {
        Button {
            appState.currentUserID = nil
        } label: {
            Label("Switch User", systemImage: "person.2")
                .labelStyle(.titleAndIcon)
                .padding(.vertical, 10)
                .padding(.horizontal, 18)
                .background(Color.white.opacity(0.06))
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(Color(hex: appState.currentUser?.colorHex ?? "#FFFFFF").opacity(isFocused ? 0.95 : 0.25), lineWidth: isFocused ? 3 : 1)
                )
                .foregroundColor(.white)
        }
        .buttonStyle(.plain)
        .focusEffectDisabled(true)
        .focused($isFocused)
    }
}

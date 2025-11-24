import SwiftUI

struct ProfileSelectionView: View {
    @EnvironmentObject var appState: AppState
    @State private var presentHome: Bool = false

    private let columns: [GridItem] = Array(repeating: GridItem(.fixed(320), spacing: 40), count: 3)

    var body: some View {
        Group {
            if presentHome {
                ContentView()
                    .environmentObject(appState)
            } else {
                NavigationView {
                    VStack(spacing: 40) {
            Text("Who's watching?")
                .font(.system(size: 72, weight: .bold))
                .foregroundColor(.white)
                .padding(.top, 80)

            LazyVGrid(columns: columns, spacing: 40) {
                ForEach(SampleData.users) { user in
                    ProfileTile(user: user) {
                        print("[ProfileSelection] Nav select for user:\(user.name)")
                        appState.switchUser(user.id)
                        presentHome = true
                    }

                }
            }

            Spacer()

            if let first = SampleData.users.first {
                Button {
                    appState.switchUser(first.id)
                    withAnimation { presentHome = true }
                } label: {
                    Label("Continue as \(first.name)", systemImage: "arrow.right.circle.fill")
                        .labelStyle(.titleAndIcon)
                        .font(.title2)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 20)
                        .background(Color.white)
                        .foregroundStyle(Color.black)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .focusable()
            }
                    }
                    .padding(.horizontal, 80)
                    .background(Color.black.ignoresSafeArea())
                }
            }
        }
        .onChange(of: appState.currentUserID) { _, newID in
            if newID != nil { withAnimation { presentHome = true } }
        }
        .onAppear {
            guard appState.currentUserID == nil, presentHome == false, let first = SampleData.users.first else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                print("[ProfileSelection] Auto-selecting user: \(first.name)")
                appState.switchUser(first.id)
                withAnimation { presentHome = true }
            }
        }
    }
}

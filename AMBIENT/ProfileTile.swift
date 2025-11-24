import SwiftUI

struct ProfileTile: View {
    let user: UserProfile
    let onSelect: () -> Void
    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: onSelect) {
            ZStack {
                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .fill(Color(hex: user.colorHex))
                    .overlay(
                        RoundedRectangle(cornerRadius: 32, style: .continuous)
                            .strokeBorder(Color.white.opacity(isFocused ? 0.9 : 0.15), lineWidth: isFocused ? 4 : 1)
                    )
                    .frame(width: 320, height: 200)

                Text(user.name)
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundColor(.white)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .scaleEffect(isFocused ? 1.06 : 1.0)
        .animation(.easeOut(duration: 0.18), value: isFocused)
        .focusable(true)
        .focusEffectDisabled(true)
        .focused($isFocused)
    }
}

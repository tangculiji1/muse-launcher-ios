import SwiftUI
import MuseCore

/// Renders an account's avatar (uploaded PNG from `AvatarStore` or adaptive 1-2 char / Emoji tile)
/// with an optional login status dot (`hatch_sess` active).
struct AccountAvatarView: View {
    let account: Account
    let avatarStore: AvatarStore
    let palette: ThemePalette
    var size: CGFloat = 38
    var isActive: Bool = false
    var showLoginDot: Bool = true

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if account.hasImage, let uiImg = avatarStore.loadImage(for: account.id) {
                    Image(uiImage: uiImg)
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        LinearGradient(colors: gradientColors,
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                        Text(displayGlyph)
                            .font(.system(size: glyphFontSize, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color(red: 0.99, green: 0.95, blue: 0.90))
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(
                Circle().strokeBorder(
                    isActive ? Color(red: 0.99, green: 0.78, blue: 0.68) : Color.white.opacity(0.16),
                    lineWidth: isActive ? 2.2 : 0.8)
            )
            .shadow(color: isActive ? Color(red: 0.98, green: 0.62, blue: 0.55).opacity(0.55) : .clear,
                    radius: isActive ? 9 : 0)

            if showLoginDot {
                Circle()
                    .fill(account.logged ? palette.green : palette.dotOff)
                    .frame(width: max(8, size * 0.24), height: max(8, size * 0.24))
                    .overlay(
                        Circle().stroke(palette.railBg, lineWidth: 1.5)
                    )
                    .offset(x: 2, y: 2)
            }
        }
    }

    private var displayGlyph: String {
        let trimmed = account.avatar.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            return String(trimmed.prefix(2))
        }
        return String(account.name.prefix(1)).isEmpty ? "m" : String(account.name.prefix(1))
    }

    /// 每人不同柔和渐变（按账号 id 派生，与首页头像一致）。
    private var gradientColors: [Color] {
        let palettes: [[Color]] = [
            [Color(red: 0.85, green: 0.45, blue: 0.38), Color(red: 0.45, green: 0.20, blue: 0.16)],
            [Color(red: 0.62, green: 0.42, blue: 0.55), Color(red: 0.30, green: 0.18, blue: 0.32)],
            [Color(red: 0.45, green: 0.55, blue: 0.62), Color(red: 0.20, green: 0.28, blue: 0.36)],
            [Color(red: 0.78, green: 0.58, blue: 0.32), Color(red: 0.42, green: 0.28, blue: 0.14)],
            [Color(red: 0.55, green: 0.62, blue: 0.45), Color(red: 0.26, green: 0.34, blue: 0.22)],
        ]
        return palettes[Int(abs(account.id)) % palettes.count]
    }

    private var glyphFontSize: CGFloat {
        displayGlyph.count >= 2 ? size * 0.38 : size * 0.48
    }
}

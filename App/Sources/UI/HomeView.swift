import SwiftUI
import MuseCore

/// 五朵金花首页（深可可黑 + 粉桃点缀）。
/// 只做 UI：账号数据来自 LauncherViewModel / AccountsStore，
/// 启动仍走原有 selectAccount + WebView 隔离容器，不碰 Cookie/Keychain/代理/插件逻辑。
struct HomeView: View {
    @ObservedObject var vm: LauncherViewModel
    /// 点「启动」后由 MainView 切到 WebView 区域。
    var onLaunch: () -> Void

    // MARK: - 配色（深可可黑，粉桃只做小面积点缀）
    private let cocoaBg = Color(red: 0.09, green: 0.055, blue: 0.045)
    private let cocoaCard = Color(red: 0.16, green: 0.10, blue: 0.085)
    private let cream = Color(red: 0.98, green: 0.93, blue: 0.87)
    private let creamMuted = Color(red: 0.98, green: 0.93, blue: 0.87).opacity(0.62)
    private let peach = Color(red: 0.98, green: 0.62, blue: 0.55)
    private let peachSoft = Color(red: 0.99, green: 0.78, blue: 0.68)
    private let line = Color.white.opacity(0.10)

    private var selected: Account? {
        vm.activeAccount ?? vm.accounts.first
    }

    var body: some View {
        GeometryReader { geo in
            // iPhone 16 Pro Max 逻辑宽 440pt；小屏按比例收，不写死。
            let width = geo.size.width
            let isLarge = width >= 430
            let hPad: CGFloat = isLarge ? 22 : 16

            ZStack {
                background
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: isLarge ? 22 : 16) {
                        header(isLarge: isLarge)
                        if vm.accounts.isEmpty {
                            emptyCard(isLarge: isLarge)
                        } else {
                            Text("选择一位，开始陪伴")
                                .font(.system(size: isLarge ? 19 : 17, weight: .semibold))
                                .foregroundStyle(cream)
                            Text("轻点头像切换账号，长按头像设置形象图")
                                .font(.system(size: 13))
                                .foregroundStyle(creamMuted)
                                .padding(.top, -14)
                            avatarRow(width: width, hPad: hPad, isLarge: isLarge)
                            if let acct = selected {
                                bigCard(acct, isLarge: isLarge)
                            }
                            HStack(spacing: 12) {
                                secondaryCard(icon: "plus.circle", title: "添加账号", sub: "新建隔离容器") {
                                    vm.addAccount()
                                }
                                secondaryCard(icon: "person.2", title: "账号管理", sub: "切换 · 排序 · 备注") {
                                    withAnimation(.easeOut(duration: 0.2)) { vm.isDrawerOpen = true }
                                }
                            }
                        }
                        Spacer(minLength: 96) // 给底部胶囊导航留位
                    }
                    .padding(.horizontal, hPad)
                    .padding(.top, isLarge ? 14 : 8)
                }
            }
        }
    }

    private var background: some View {
        ZStack {
            cocoaBg.ignoresSafeArea()
            RadialGradient(
                colors: [peach.opacity(0.16), .clear],
                center: .topTrailing, startRadius: 20, endRadius: 420
            ).ignoresSafeArea()
            RadialGradient(
                colors: [Color(red: 0.45, green: 0.22, blue: 0.14).opacity(0.35), .clear],
                center: .bottomLeading, startRadius: 20, endRadius: 460
            ).ignoresSafeArea()
        }
    }

    // MARK: - 顶部：小栗子 + 五朵金花
    private func header(isLarge: Bool) -> some View {
        HStack(alignment: .center, spacing: 12) {
            chestnutMark(size: isLarge ? 46 : 40)
            VStack(alignment: .leading, spacing: 3) {
                Text("五朵金花")
                    .font(.system(size: isLarge ? 30 : 26, weight: .bold, design: .serif))
                    .foregroundStyle(cream)
                Text(vm.accounts.isEmpty
                     ? "Muse 多账号启动器"
                     : "Muse 多账号启动器 · \(vm.accounts.count) 个账号 · \(vm.accounts.filter(\.logged).count) 个已登录")
                    .font(.system(size: 12.5))
                    .foregroundStyle(creamMuted)
                    .lineLimit(1)
            }
            Spacer()
            Button { vm.addAccount() } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(cream)
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().strokeBorder(line, lineWidth: 1))
            }
            Button { vm.isGlobalSettingsPresented = true } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(cream)
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().strokeBorder(line, lineWidth: 1))
            }
        }
    }

    /// 小栗子标志：栗子身 + 奶油心形果肉，纯 SwiftUI 形状绘制。
    private func chestnutMark(size: CGFloat) -> some View {
        ZStack {
            Ellipse()
                .fill(LinearGradient(
                    colors: [Color(red: 0.55, green: 0.30, blue: 0.16),
                             Color(red: 0.32, green: 0.16, blue: 0.09)],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.86, height: size)
                .overlay(
                    Ellipse().strokeBorder(peachSoft.opacity(0.55), lineWidth: 1)
                        .frame(width: size * 0.86, height: size)
                )
            Image(systemName: "heart.fill")
                .font(.system(size: size * 0.34))
                .foregroundStyle(Color(red: 0.98, green: 0.90, blue: 0.78))
                .offset(y: size * 0.10)
            Capsule()
                .fill(Color(red: 0.35, green: 0.20, blue: 0.10))
                .frame(width: size * 0.10, height: size * 0.26)
                .rotationEffect(.degrees(18))
                .offset(x: size * 0.10, y: -size * 0.52)
        }
        .frame(width: size, height: size * 1.12)
        .shadow(color: peach.opacity(0.35), radius: 10, y: 4)
    }

    // MARK: - 头像横排（选中放大）
    private func avatarRow(width: CGFloat, hPad: CGFloat, isLarge: Bool) -> some View {
        let count = max(vm.accounts.count, 1)
        let spacing: CGFloat = 10
        let avail = width - hPad * 2 - spacing * CGFloat(count - 1)
        let base = min(isLarge ? 76 : 64, avail / CGFloat(count))
        return HStack(alignment: .top, spacing: spacing) {
            ForEach(vm.accounts) { acct in
                let isSel = acct.id == selected?.id
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        vm.selectAccount(id: acct.id)
                    }
                } label: {
                    VStack(spacing: 7) {
                        ZStack(alignment: .top) {
                            if isSel {
                                Text("当前")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(Color(red: 0.25, green: 0.12, blue: 0.08))
                                    .padding(.horizontal, 8).padding(.vertical, 2)
                                    .background(peachSoft, in: Capsule())
                                    .offset(y: -11)
                                    .zIndex(1)
                            }
                            circleAvatar(acct, size: isSel ? base : base * 0.86, ring: isSel)
                        }
                        .padding(.top, 11)
                        Text(acct.name)
                            .font(.system(size: isSel ? 15 : 13.5, weight: isSel ? .semibold : .regular))
                            .foregroundStyle(isSel ? cream : creamMuted)
                            .lineLimit(1)
                        Text(acct.logged ? "已登录" : "未登录")
                            .font(.system(size: 11))
                            .foregroundStyle(acct.logged ? Color.green.opacity(0.9) : creamMuted.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button {
                        vm.editingAccount = acct
                    } label: {
                        Label("设置头像 / 名字", systemImage: "photo.circle")
                    }
                }
            }
        }
    }

    /// 圆形头像：有图用图，没有用名字首字 + 按账号 id 派生的渐变占位。
    private func circleAvatar(_ acct: Account, size: CGFloat, ring: Bool) -> some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if acct.hasImage, let img = vm.avatarStore.loadImage(for: acct.id) {
                    Image(uiImage: img).resizable().scaledToFill()
                } else {
                    ZStack {
                        LinearGradient(colors: gradientColors(for: acct.id),
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                        Text(String(acct.name.prefix(1)).isEmpty ? "m" : String(acct.name.prefix(1)))
                            .font(.system(size: size * 0.42, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(
                Circle().strokeBorder(
                    ring ? peachSoft : line,
                    lineWidth: ring ? 2.5 : 1)
            )
            .shadow(color: ring ? peach.opacity(0.55) : .clear, radius: 12)
            Circle()
                .fill(acct.logged ? Color.green : Color.gray.opacity(0.7))
                .frame(width: max(10, size * 0.20), height: max(10, size * 0.20))
                .overlay(Circle().stroke(cocoaBg, lineWidth: 2))
        }
    }

    private func gradientColors(for id: Int64) -> [Color] {
        let palettes: [[Color]] = [
            [Color(red: 0.85, green: 0.45, blue: 0.38), Color(red: 0.45, green: 0.20, blue: 0.16)],
            [Color(red: 0.62, green: 0.42, blue: 0.55), Color(red: 0.30, green: 0.18, blue: 0.32)],
            [Color(red: 0.45, green: 0.55, blue: 0.62), Color(red: 0.20, green: 0.28, blue: 0.36)],
            [Color(red: 0.78, green: 0.58, blue: 0.32), Color(red: 0.42, green: 0.28, blue: 0.14)],
            [Color(red: 0.55, green: 0.62, blue: 0.45), Color(red: 0.26, green: 0.34, blue: 0.22)],
        ]
        return palettes[Int(abs(id)) % palettes.count]
    }

    // MARK: - 选中大卡片
    private func bigCard(_ acct: Account, isLarge: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                Group {
                    if acct.hasImage, let img = vm.avatarStore.loadImage(for: acct.id) {
                        Image(uiImage: img).resizable().scaledToFill()
                    } else {
                        ZStack {
                            LinearGradient(colors: gradientColors(for: acct.id),
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                            Text(String(acct.name.prefix(1)).isEmpty ? "m" : String(acct.name.prefix(1)))
                                .font(.system(size: 120, weight: .bold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.85))
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: isLarge ? 360 : 280)
                .clipped()

                LinearGradient(colors: [.clear, cocoaCard],
                               startPoint: .center, endPoint: .bottom)

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(acct.name)
                            .font(.system(size: isLarge ? 30 : 26, weight: .bold, design: .serif))
                            .foregroundStyle(cream)
                        Circle()
                            .fill(acct.logged ? Color.green : Color.gray)
                            .frame(width: 9, height: 9)
                        Text(acct.logged ? "已登录" : "未登录，启动后登录")
                            .font(.system(size: 13))
                            .foregroundStyle(creamMuted)
                    }
                    if !acct.tags.isEmpty {
                        HStack(spacing: 6) {
                            ForEach(acct.tags, id: \.self) { tag in
                                Text(tag)
                                    .font(.system(size: 11.5))
                                    .foregroundStyle(cream)
                                    .padding(.horizontal, 9).padding(.vertical, 4)
                                    .background(.ultraThinMaterial, in: Capsule())
                            }
                        }
                    }
                }
                .padding(18)
            }

            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("当前账号")
                        .font(.system(size: 12))
                        .foregroundStyle(creamMuted)
                    Text("\(acct.name) · Muse")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(cream)
                        .lineLimit(1)
                    if !acct.proxy.isEmpty {
                        Text("已配置独立代理")
                            .font(.system(size: 12))
                            .foregroundStyle(creamMuted)
                    }
                }
                Spacer()
                Button {
                    vm.selectAccount(id: acct.id)
                    onLaunch()
                } label: {
                    HStack(spacing: 6) {
                        Text("启动 Muse")
                            .font(.system(size: 16, weight: .semibold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .bold))
                    }
                    .foregroundStyle(Color(red: 0.28, green: 0.13, blue: 0.09))
                    .padding(.horizontal, 22)
                    .padding(.vertical, 13)
                    .background(
                        LinearGradient(colors: [peachSoft, peach],
                                       startPoint: .leading, endPoint: .trailing),
                        in: Capsule())
                    .shadow(color: peach.opacity(0.45), radius: 12, y: 5)
                }
                .buttonStyle(.plain)
            }
            .padding(18)
        }
        .background(cocoaCard)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(line, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.45), radius: 22, y: 12)
    }

    private func secondaryCard(icon: String, title: String, sub: String,
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(peachSoft)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundStyle(cream)
                    Text(sub)
                        .font(.system(size: 11.5))
                        .foregroundStyle(creamMuted)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(creamMuted)
            }
            .padding(14)
            .frame(maxWidth: .infinity)
            .background(cocoaCard.opacity(0.85))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(line, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func emptyCard(isLarge: Bool) -> some View {
        VStack(spacing: 14) {
            chestnutMark(size: 64)
            Text("还没有账号")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(cream)
            Text("添加第一个账号，每个账号独立隔离、互不串号。")
                .font(.system(size: 13.5))
                .foregroundStyle(creamMuted)
                .multilineTextAlignment(.center)
            Button { vm.addAccount() } label: {
                Label("添加账号", systemImage: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color(red: 0.28, green: 0.13, blue: 0.09))
                    .padding(.horizontal, 26).padding(.vertical, 13)
                    .background(LinearGradient(colors: [peachSoft, peach],
                                               startPoint: .leading, endPoint: .trailing),
                                in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
        .padding(.horizontal, 20)
        .background(cocoaCard)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous)
            .strokeBorder(line, lineWidth: 1))
    }
}

/// 底部液态玻璃胶囊导航：首页 / 账号 / 设置。贴底，避开 home indicator。
struct CapsuleNavBar: View {
    var showingHome: Bool
    var onHome: () -> Void
    var onAccounts: () -> Void
    var onSettings: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            item(icon: "house.fill", title: "首页", active: showingHome, action: onHome)
            item(icon: "person.2.fill", title: "账号", active: false, action: onAccounts)
            item(icon: "gearshape.fill", title: "设置", active: false, action: onSettings)
        }
        .padding(6)
        .background(Color(red: 0.14, green: 0.09, blue: 0.075).opacity(0.82), in: Capsule())
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.16), lineWidth: 1))
        .shadow(color: .black.opacity(0.45), radius: 18, y: 8)
        .padding(.horizontal, 28)
    }

    private func item(icon: String, title: String, active: Bool,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundStyle(active
                ? Color(red: 0.28, green: 0.13, blue: 0.09)
                : Color(red: 0.98, green: 0.93, blue: 0.87).opacity(0.85))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(
                active
                    ? AnyShapeStyle(LinearGradient(
                        colors: [Color(red: 0.99, green: 0.78, blue: 0.68),
                                 Color(red: 0.98, green: 0.62, blue: 0.55)],
                        startPoint: .leading, endPoint: .trailing))
                    : AnyShapeStyle(Color.clear),
                in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

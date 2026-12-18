import SwiftUI

private enum EzzPalette {
    static let background = Color(red: 0.045, green: 0.052, blue: 0.065)
    static let panel = Color(red: 0.085, green: 0.095, blue: 0.115)
    static let panelRaised = Color(red: 0.115, green: 0.125, blue: 0.145)
    static let orange = Color(red: 1.0, green: 0.43, blue: 0.12)
    static let muted = Color(red: 0.58, green: 0.61, blue: 0.66)
    static let green = Color(red: 0.25, green: 0.78, blue: 0.48)
}

enum AppTab: String, CaseIterable, Identifiable {
    case home = "خانه"
    case gaming = "گیمینگ"
    case favorites = "علاقه‌مندی‌ها"
    case dns = "DNS"
    case pro = "اشتراک پرو"
    case stats = "آمار"

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .home: return "house.fill"
        case .gaming: return "gamecontroller.fill"
        case .favorites: return "star.fill"
        case .dns: return "network"
        case .pro: return "crown.fill"
        case .stats: return "chart.xyaxis.line"
        }
    }
}

struct MainTabView: View {
    @State private var selected: AppTab = .home
    @State private var showNotice = false

    var body: some View {
        ZStack {
            EzzPalette.background.ignoresSafeArea()
            Group {
                switch selected {
                case .home: HomeScreen(onSelect: { selected = $0 })
                case .gaming: GamingScreen()
                case .favorites: FavoritesScreen()
                case .dns: DNSScreen()
                case .pro: ProScreen()
                case .stats: StatsScreen()
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack(spacing: 2) {
                ForEach(AppTab.allCases) { tab in
                    Button { selected = tab } label: {
                        VStack(spacing: 5) {
                            Image(systemName: tab.symbol).font(.system(size: 17, weight: .semibold))
                            Text(tab.rawValue).font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundStyle(selected == tab ? EzzPalette.orange : EzzPalette.muted)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 7)
            .background(EzzPalette.panel.opacity(0.98))
            .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.07)).frame(height: 1) }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
        .alert("نسخه آزمایشی رابط کاربری", isPresented: $showNotice) {
            Button("متوجه شدم", role: .cancel) {}
        } message: {
            Text("اتصال واقعی VPN و آزمون شبکه پس از یکپارچه‌سازی موتورهای سازگار با iOS فعال می‌شود.")
        }
    }
}

private struct ScreenScroll<Content: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("EZZ GAME BOOST")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .tracking(2.2)
                        .foregroundStyle(EzzPalette.orange)
                    Text(title).font(.system(size: 27, weight: .black))
                        .foregroundStyle(.white)
                    Text(subtitle).font(.system(size: 13, weight: .medium))
                        .foregroundStyle(EzzPalette.muted)
                }
                content
            }
            .padding(.horizontal, 18)
            .padding(.top, 22)
            .padding(.bottom, 28)
        }
    }
}

private struct HomeScreen: View {
    let onSelect: (AppTab) -> Void

    var body: some View {
        ScreenScroll(title: "تجربه بهتر گیمینگ", subtitle: "مدیریت اتصال و سرورهای بازی در یک‌جا") {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 25).fill(
                    LinearGradient(colors: [Color(red: 0.30, green: 0.12, blue: 0.07), EzzPalette.panel], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                Circle().fill(EzzPalette.orange.opacity(0.16)).frame(width: 170).blur(radius: 3).offset(x: 28, y: 30)
                VStack(alignment: .leading, spacing: 12) {
                    Text("EzzGameBoost").font(.system(size: 23, weight: .black))
                    Text("اتصال هوشمند برای بازی‌های آنلاین")
                        .font(.system(size: 13, weight: .medium)).foregroundStyle(.white.opacity(0.76))
                    HStack(spacing: 7) {
                        Circle().fill(EzzPalette.orange).frame(width: 7, height: 7)
                        Text("نسخه iOS در حال توسعه")
                            .font(.system(size: 11, weight: .bold)).foregroundStyle(EzzPalette.orange)
                    }
                }
                .padding(22)
            }
            .frame(height: 165)
            .clipShape(RoundedRectangle(cornerRadius: 25))

            HStack(spacing: 10) {
                MetricTile(title: "پینگ", value: "—", unit: "ms", icon: "waveform.path")
                MetricTile(title: "Packet Loss", value: "—", unit: "%", icon: "chart.line.downtrend.xyaxis")
                MetricTile(title: "وضعیت", value: "آفلاین", unit: "", icon: "wifi.slash")
            }

            Text("دسترسی سریع").font(.system(size: 17, weight: .bold))
            HStack(spacing: 10) {
                QuickAction(title: "سرور گیمینگ", detail: "مدیریت سرورها", icon: "gamecontroller.fill") { onSelect(.gaming) }
                QuickAction(title: "DNS گیمینگ", detail: "تنظیم و بررسی DNS", icon: "network") { onSelect(.dns) }
            }
            HStack(spacing: 10) {
                QuickAction(title: "اشتراک پرو", detail: "حساب کاربری", icon: "crown.fill") { onSelect(.pro) }
                QuickAction(title: "آمار شبکه", detail: "بررسی کیفیت اتصال", icon: "chart.xyaxis.line") { onSelect(.stats) }
            }

            InfoNote(text: "اتصال واقعی و داده‌های زنده هنوز فعال نیستند. این نسخه، رابط کاربری اولیه iOS است.")
        }
    }
}

private struct GamingScreen: View {
    @State private var servers: [GamingServerEntry] = []
    @State private var v2Servers: [V2ServerEntry] = []
    @State private var favorites = Set(UserDefaults.standard.stringArray(forKey: "ezz.favorite.ids") ?? [])
    @State private var isLoading = false
    @State private var message = "برای دریافت سرورهای اختصاصی، ابتدا در بخش اشتراک پرو وارد شوید."

    var body: some View {
        ScreenScroll(title: "سرور گیمینگ", subtitle: "فهرست سرورهای حساب کاربری") {
            Button {
                Task { await loadServers() }
            } label: {
                HStack {
                    if isLoading { ProgressView().tint(.black) }
                    Text(isLoading ? "در حال دریافت..." : "به‌روزرسانی فهرست سرورها")
                }
                .font(.system(size: 13, weight: .bold))
                .frame(maxWidth: .infinity).padding(13)
                .background(EzzPalette.orange, in: RoundedRectangle(cornerRadius: 13))
                .foregroundStyle(.black)
            }.disabled(isLoading)
            Text(message).font(.system(size: 11)).foregroundStyle(EzzPalette.muted)
            if !servers.isEmpty {
                Text("WireGuard Gaming").font(.system(size: 14, weight: .bold))
                VStack(spacing: 9) {
                ForEach(servers) { server in
                    HStack(spacing: 11) {
                        Image(systemName: "server.rack")
                            .foregroundStyle(EzzPalette.orange)
                            .frame(width: 40, height: 40)
                            .background(EzzPalette.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(server.displayName?.isEmpty == false ? server.displayName! : server.name)
                                .font(.system(size: 13, weight: .bold))
                            Text([server.country, server.city, server.group].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " • "))
                                .font(.system(size: 10)).foregroundStyle(EzzPalette.muted)
                        }
                        Spacer()
                        Button {
                            if favorites.contains(server.name) { favorites.remove(server.name) }
                            else { favorites.insert(server.name) }
                        } label: {
                            Image(systemName: favorites.contains(server.name) ? "star.fill" : "star")
                                .foregroundStyle(EzzPalette.orange).padding(7)
                        }.buttonStyle(.plain)
                    }
                    .padding(12).background(EzzPalette.panel, in: RoundedRectangle(cornerRadius: 15))
                }
                }
            }
            if !v2Servers.isEmpty {
                Text("V2Gaming").font(.system(size: 14, weight: .bold))
                VStack(spacing: 9) {
                    ForEach(v2Servers) { server in
                        HStack(spacing: 11) {
                            Image(systemName: "network")
                                .foregroundStyle(EzzPalette.orange)
                                .frame(width: 40, height: 40)
                                .background(EzzPalette.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(server.name).font(.system(size: 13, weight: .bold))
                                Text([server.country, server.city, server.group].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " • "))
                                    .font(.system(size: 10)).foregroundStyle(EzzPalette.muted)
                            }
                            Spacer()
                            Button {
                                if favorites.contains(server.id) { favorites.remove(server.id) }
                                else { favorites.insert(server.id) }
                            } label: {
                                Image(systemName: favorites.contains(server.id) ? "star.fill" : "star")
                                    .foregroundStyle(EzzPalette.orange).padding(7)
                            }.buttonStyle(.plain)
                        }
                        .padding(12).background(EzzPalette.panel, in: RoundedRectangle(cornerRadius: 15))
                    }
                }
            }
            InfoNote(text: "فهرست WireGuard و V2Gaming از API اشتراک دریافت می‌شود. اتصال واقعی هنوز به موتورهای Network Extension و مجوز اپل نیاز دارد؛ بنابراین وضعیت اتصال جعلی نمایش داده نمی‌شود.")
        }
        .onChange(of: favorites) { newValue in
            UserDefaults.standard.set(Array(newValue), forKey: "ezz.favorite.ids")
        }
        .task {
            if KeychainStore.read(account: "subscription-token") != nil { await loadServers() }
        }
    }

    @MainActor
    private func loadServers() async {
        isLoading = true
        defer { isLoading = false }
        async let wgResult = SubscriptionService.shared.gamingServers(file: "wireguard.json")
        async let v2Result = SubscriptionService.shared.v2Servers()
        do {
            let catalog = try await wgResult
            servers = catalog.configs
        } catch {
            message = error.localizedDescription
        }
        do {
            v2Servers = try await v2Result
        } catch {
            if servers.isEmpty { message = error.localizedDescription }
        }
        if !servers.isEmpty || !v2Servers.isEmpty {
            message = "\(servers.count) سرور WireGuard و \(v2Servers.count) سرور V2Gaming دریافت شد."
        } else if message.isEmpty {
            message = "در حساب کاربری هنوز سروری ثبت نشده است."
        }
    }
}

private struct FavoritesScreen: View {
    @State private var servers: [GamingServerEntry] = []
    @State private var v2Servers: [V2ServerEntry] = []
    @State private var favorites = Set(UserDefaults.standard.stringArray(forKey: "ezz.favorite.ids") ?? [])
    @State private var message = "در حال دریافت فهرست علاقه‌مندی‌ها..."

    var body: some View {
        ScreenScroll(title: "علاقه‌مندی‌ها", subtitle: "سرورهای ذخیره‌شده برای دسترسی سریع") {
            if favorites.isEmpty {
                InfoNote(text: "هنوز سروری به علاقه‌مندی‌ها اضافه نشده است. در بخش گیمینگ روی ستاره کنار سرور بزنید.")
            } else {
                if !servers.filter({ favorites.contains($0.name) }).isEmpty {
                    Text("WireGuard Gaming").font(.system(size: 14, weight: .bold))
                    ForEach(servers.filter { favorites.contains($0.name) }) { server in
                        favoriteRow(name: server.displayName?.isEmpty == false ? server.displayName! : server.name,
                                    detail: [server.country, server.city, server.group].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " • "),
                                    id: server.name)
                    }
                }
                if !v2Servers.filter({ favorites.contains($0.id) }).isEmpty {
                    Text("V2Gaming").font(.system(size: 14, weight: .bold))
                    ForEach(v2Servers.filter { favorites.contains($0.id) }) { server in
                        favoriteRow(name: server.name,
                                    detail: [server.country, server.city, server.group].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " • "),
                                    id: server.id)
                    }
                }
            }
            Text(message).font(.system(size: 11)).foregroundStyle(EzzPalette.muted)
        }
        .onChange(of: favorites) { newValue in
            UserDefaults.standard.set(Array(newValue), forKey: "ezz.favorite.ids")
        }
        .task {
            do {
                async let wg = SubscriptionService.shared.gamingServers(file: "wireguard.json")
                async let v2 = SubscriptionService.shared.v2Servers()
                let wgResult = try await wg
                let v2Result = try await v2
                servers = wgResult.configs
                v2Servers = v2Result
                message = "فهرست علاقه‌مندی‌ها به‌روز شد."
            } catch {
                message = error.localizedDescription
            }
        }
    }

    private func favoriteRow(name: String, detail: String, id: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "star.fill").foregroundStyle(EzzPalette.orange)
            VStack(alignment: .leading, spacing: 3) {
                Text(name).font(.system(size: 13, weight: .bold))
                if !detail.isEmpty {
                    Text(detail).font(.system(size: 10)).foregroundStyle(EzzPalette.muted)
                }
            }
            Spacer()
            Button {
                favorites.remove(id)
            } label: {
                Image(systemName: "star.slash").foregroundStyle(EzzPalette.muted).padding(8)
            }.buttonStyle(.plain)
        }
        .padding(12).background(EzzPalette.panel, in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct DNSScreen: View {
    @State private var customDomain = ""
    @State private var resolvers: [PublicDNSResolver] = []
    @State private var isLoading = false
    @State private var isTesting = false
    @State private var message = "فهرست DNS هنوز دریافت نشده است."
    @State private var latencyText = ""

    var body: some View {
        ScreenScroll(title: "DNS گیمینگ", subtitle: "فهرست DNSهای عمومی و بررسی تأخیر شبکه") {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label("وضعیت اتصال", systemImage: "network")
                        .font(.system(size: 14, weight: .bold))
                    Spacer()
                    Text("بدون تونل فعال").font(.system(size: 11, weight: .bold)).foregroundStyle(EzzPalette.muted)
                }
                Text("در iOS تغییر DNS دستگاه از داخل برنامه به موتور Network Extension نیاز دارد؛ این بخش فعلاً فهرست و آزمون شبکه را انجام می‌دهد.")
                    .font(.system(size: 11)).foregroundStyle(EzzPalette.muted).lineSpacing(4)
                Button {
                    Task { await loadResolvers() }
                } label: {
                    HStack {
                        if isLoading { ProgressView().tint(.black) }
                        Text(isLoading ? "در حال دریافت..." : "دریافت DNSهای سالم")
                    }
                    .font(.system(size: 13, weight: .bold))
                    .frame(maxWidth: .infinity).padding(13)
                    .background(EzzPalette.orange, in: RoundedRectangle(cornerRadius: 13))
                    .foregroundStyle(.black)
                }.disabled(isLoading)
                Text(message).font(.system(size: 11)).foregroundStyle(EzzPalette.muted)
                if !resolvers.isEmpty {
                    VStack(spacing: 8) {
                        ForEach(resolvers.prefix(12)) { resolver in
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(resolver.ip).font(.system(size: 12, weight: .semibold))
                                    Text("کشور: \(resolver.countryID ?? "نامشخص")")
                                        .font(.system(size: 10)).foregroundStyle(EzzPalette.muted)
                                }
                                Spacer()
                                Text("\(Int((resolver.reliability ?? 0) * 100))٪")
                                    .font(.system(size: 11, weight: .bold)).foregroundStyle(EzzPalette.orange)
                            }
                            .padding(11).background(EzzPalette.background, in: RoundedRectangle(cornerRadius: 11))
                        }
                    }
                }
                Divider().overlay(.white.opacity(0.08))
                Text("آزمون تأخیر دامنه").font(.system(size: 13, weight: .bold))
                TextField("مثلاً example.com", text: $customDomain)
                    .textInputAutocapitalization(.never).keyboardType(.URL)
                    .autocorrectionDisabled()
                    .padding(13).background(EzzPalette.background, in: RoundedRectangle(cornerRadius: 12))
                Button {
                    Task { await testDomain() }
                } label: {
                    HStack {
                        if isTesting { ProgressView().tint(.black) }
                        Text(isTesting ? "در حال بررسی..." : "اندازه‌گیری تأخیر HTTPS")
                    }
                    .font(.system(size: 13, weight: .bold))
                    .frame(maxWidth: .infinity).padding(13)
                    .background(EzzPalette.orange.opacity(0.14), in: RoundedRectangle(cornerRadius: 13))
                    .foregroundStyle(EzzPalette.orange)
                }.disabled(isTesting)
                if !latencyText.isEmpty {
                    Text(latencyText).font(.system(size: 12, weight: .semibold)).foregroundStyle(EzzPalette.orange)
                }
            }
            .padding(16).background(EzzPalette.panel, in: RoundedRectangle(cornerRadius: 20))
        }
    }

    @MainActor
    private func loadResolvers() async {
        isLoading = true
        defer { isLoading = false }
        do {
            resolvers = try await DNSCatalogService.shared.loadHealthy()
            message = "\(resolvers.count) DNS با قابلیت اطمینان حداقل ۹۰٪ دریافت شد."
        } catch {
            message = error.localizedDescription
        }
    }

    @MainActor
    private func testDomain() async {
        isTesting = true
        defer { isTesting = false }
        do {
            let result = try await NetworkDiagnostics.measureHTTPSLatency(host: customDomain)
            latencyText = "تأخیر برقراری TCP روی HTTPS: \(result.milliseconds) ms"
        } catch {
            latencyText = error.localizedDescription
        }
    }
}

private struct ProScreen: View {
    @State private var username = ""
    @State private var password = ""
    @State private var isBusy = false
    @State private var isLoggedIn = KeychainStore.read(account: "subscription-token") != nil
    @State private var statusText = "برای مشاهده وضعیت، وارد حساب کاربری شوید."
    @State private var errorText = ""

    var body: some View {
        ScreenScroll(title: "اشتراک پرو", subtitle: "حساب کاربری") {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 42)).foregroundStyle(EzzPalette.orange)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("حساب کاربری").font(.system(size: 17, weight: .bold))
                        Text(isLoggedIn ? "نشست ذخیره‌شده در Keychain" : "ورود به حساب EzzGameBoost")
                            .font(.system(size: 11)).foregroundStyle(EzzPalette.muted)
                    }
                }
                if isLoggedIn {
                    Text(statusText).font(.system(size: 13, weight: .semibold)).foregroundStyle(EzzPalette.orange)
                    Button("بررسی وضعیت اشتراک") {
                        Task { await refreshStatus() }
                    }
                    .buttonStyle(.borderedProminent).tint(EzzPalette.orange).foregroundStyle(.black)
                    Button("خروج از حساب", role: .destructive) {
                        SubscriptionService.shared.logout()
                        isLoggedIn = false
                        statusText = "از حساب خارج شدید."
                    }
                    .buttonStyle(.bordered)
                } else {
                    TextField("نام کاربری", text: $username)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .padding(13).background(EzzPalette.background, in: RoundedRectangle(cornerRadius: 12))
                    SecureField("رمز عبور", text: $password)
                        .padding(13).background(EzzPalette.background, in: RoundedRectangle(cornerRadius: 12))
                    Button {
                        Task { await login() }
                    } label: {
                        HStack {
                            if isBusy { ProgressView().tint(.black) }
                            Text(isBusy ? "در حال ورود..." : "ورود به حساب")
                        }
                        .font(.system(size: 13, weight: .bold))
                        .frame(maxWidth: .infinity).padding(13)
                        .background(EzzPalette.orange, in: RoundedRectangle(cornerRadius: 13))
                        .foregroundStyle(.black)
                    }.disabled(isBusy || username.isEmpty || password.isEmpty)
                }
                if !errorText.isEmpty {
                    Text(errorText).font(.system(size: 11)).foregroundStyle(.red)
                }
                Text("توکن ورود در Keychain دستگاه نگهداری می‌شود و در UserDefaults ذخیره نمی‌شود.")
                    .font(.system(size: 10)).foregroundStyle(EzzPalette.muted).lineSpacing(4)
            }
            .padding(17).background(EzzPalette.panel, in: RoundedRectangle(cornerRadius: 20))
        }
        .task {
            if isLoggedIn { await refreshStatus() }
        }
    }

    @MainActor
    private func login() async {
        isBusy = true
        errorText = ""
        defer { isBusy = false }
        do {
            _ = try await SubscriptionService.shared.login(username: username, password: password)
            password = ""
            isLoggedIn = true
            await refreshStatus()
        } catch {
            errorText = error.localizedDescription
        }
    }

    @MainActor
    private func refreshStatus() async {
        do {
            let status = try await SubscriptionService.shared.status()
            statusText = status.active
                ? "اشتراک فعال" + (status.expires.map { " • پایان: \($0)" } ?? "")
                : "اشتراک فعال نیست"
        } catch {
            errorText = error.localizedDescription
            if let apiError = error as? APIError, case .notAuthenticated = apiError { isLoggedIn = false }
        }
    }
}

private struct StatsScreen: View {
    var body: some View {
        ScreenScroll(title: "آمار شبکه", subtitle: "نمای کلی کیفیت اتصال و آزمون‌ها") {
            HStack(spacing: 10) {
                MetricTile(title: "میانگین پینگ", value: "—", unit: "ms", icon: "waveform.path")
                MetricTile(title: "دانلود", value: "—", unit: "Mbps", icon: "arrow.down")
            }
            HStack(spacing: 10) {
                MetricTile(title: "آپلود", value: "—", unit: "Mbps", icon: "arrow.up")
                MetricTile(title: "Packet Loss", value: "—", unit: "%", icon: "chart.bar")
            }
            VStack(alignment: .leading, spacing: 9) {
                Text("آموزش مختصر").font(.system(size: 15, weight: .bold))
                Text("پینگ کمتر معمولاً به معنی تأخیر کمتر است. Packet Loss نشان می‌دهد چه بخشی از بسته‌های آزمایشی به مقصد نرسیده‌اند. نتیجه واقعی به شبکه و سرور مقصد بستگی دارد.")
                    .font(.system(size: 12)).foregroundStyle(EzzPalette.muted).lineSpacing(5)
            }
            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(EzzPalette.panel, in: RoundedRectangle(cornerRadius: 18))
            InfoNote(text: "نمایش آمار زنده پس از اتصال سرویس اندازه‌گیری شبکه اضافه می‌شود.")
        }
    }
}

private struct MetricTile: View {
    let title: String
    let value: String
    let unit: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: icon).foregroundStyle(EzzPalette.orange)
            Text(title).font(.system(size: 10, weight: .medium)).foregroundStyle(EzzPalette.muted)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value).font(.system(size: 19, weight: .black, design: .rounded)).foregroundStyle(.white)
                Text(unit).font(.system(size: 9)).foregroundStyle(EzzPalette.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(13).background(EzzPalette.panel, in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct QuickAction: View {
    let title: String
    let detail: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon).font(.system(size: 18)).foregroundStyle(EzzPalette.orange)
                    .frame(width: 38, height: 38).background(EzzPalette.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                    Text(detail).font(.system(size: 9)).foregroundStyle(EzzPalette.muted)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.left").font(.system(size: 10, weight: .bold)).foregroundStyle(EzzPalette.muted)
            }
            .padding(12).background(EzzPalette.panel, in: RoundedRectangle(cornerRadius: 16))
        }.buttonStyle(.plain).frame(maxWidth: .infinity)
    }
}

private struct InfoNote: View {
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: "info.circle.fill").foregroundStyle(EzzPalette.orange)
            Text(text).font(.system(size: 11)).foregroundStyle(EzzPalette.muted).lineSpacing(4)
        }
        .padding(13).frame(maxWidth: .infinity, alignment: .leading)
        .background(EzzPalette.orange.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
    }
}

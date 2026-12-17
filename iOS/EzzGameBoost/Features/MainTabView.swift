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
    case dns = "DNS"
    case pro = "اشتراک پرو"
    case stats = "آمار"

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .home: return "house.fill"
        case .gaming: return "gamecontroller.fill"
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
    @State private var category = "همه"
    @State private var favorites: Set<String> = []
    private let servers = [
        ("آلمان", "Germany", "WireGuard"),
        ("هلند", "Netherlands", "WireGuard"),
        ("ترکیه", "Turkey", "V2Ray / Xray"),
        ("بلغارستان", "Bulgaria", "AmneziaWG"),
        ("امارات", "UAE", "WireGuard")
    ]

    var body: some View {
        ScreenScroll(title: "سرور گیمینگ", subtitle: "سرور موردنظر خود را انتخاب کنید") {
            HStack(spacing: 8) {
                ForEach(["همه", "WireGuard", "V2Ray"], id: \.self) { item in
                    Button { category = item } label: {
                        Text(item).font(.system(size: 11, weight: .bold))
                            .foregroundStyle(category == item ? .black : EzzPalette.muted)
                            .padding(.horizontal, 13).padding(.vertical, 9)
                            .background(category == item ? EzzPalette.orange : EzzPalette.panel, in: Capsule())
                    }.buttonStyle(.plain)
                }
            }
            VStack(spacing: 10) {
                ForEach(servers.filter { category == "همه" || (category == "WireGuard" ? $0.2 == "WireGuard" : $0.2.contains("V2Ray")) }, id: \.0) { server in
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12).fill(EzzPalette.orange.opacity(0.13))
                            Image(systemName: "server.rack").foregroundStyle(EzzPalette.orange)
                        }.frame(width: 43, height: 43)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(server.0).font(.system(size: 14, weight: .bold))
                            Text(server.2).font(.system(size: 11)).foregroundStyle(EzzPalette.muted)
                        }
                        Spacer()
                        Button {
                            if favorites.contains(server.0) { favorites.remove(server.0) }
                            else { favorites.insert(server.0) }
                        } label: {
                            Image(systemName: favorites.contains(server.0) ? "star.fill" : "star")
                                .foregroundStyle(favorites.contains(server.0) ? EzzPalette.orange : EzzPalette.muted)
                                .padding(8)
                        }.buttonStyle(.plain)
                        Text("آماده‌سازی").font(.system(size: 10, weight: .bold))
                            .foregroundStyle(EzzPalette.orange)
                            .padding(.horizontal, 10).padding(.vertical, 8)
                            .background(EzzPalette.orange.opacity(0.10), in: Capsule())
                    }
                    .padding(13).background(EzzPalette.panel, in: RoundedRectangle(cornerRadius: 17))
                }
            }
            InfoNote(text: "فهرست بالا نمونه اولیه رابط است؛ دریافت کانفیگ و اتصال VPN هنوز پیاده‌سازی نشده است.")
        }
    }
}

private struct DNSScreen: View {
    @State private var customDomain = ""
    @State private var showInfo = false

    var body: some View {
        ScreenScroll(title: "DNS گیمینگ", subtitle: "مدیریت DNS و بررسی کیفیت پاسخ‌گویی") {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label("وضعیت اتصال", systemImage: "network")
                        .font(.system(size: 14, weight: .bold))
                    Spacer()
                    Text("متصل نیست").font(.system(size: 11, weight: .bold)).foregroundStyle(EzzPalette.muted)
                }
                HStack(spacing: 8) {
                    Circle().fill(EzzPalette.muted).frame(width: 8, height: 8)
                    Text("برای فعال‌سازی، موتور DNS مخصوص iOS لازم است")
                        .font(.system(size: 11)).foregroundStyle(EzzPalette.muted)
                }
                Divider().overlay(.white.opacity(0.08))
                Text("دامنه برای تست دستی").font(.system(size: 13, weight: .bold))
                TextField("مثلاً example.com", text: $customDomain)
                    .textInputAutocapitalization(.never).keyboardType(.URL)
                    .padding(13).background(EzzPalette.background, in: RoundedRectangle(cornerRadius: 12))
                Button { showInfo = true } label: {
                    Label("آماده‌سازی تست DNS", systemImage: "waveform.path")
                        .font(.system(size: 13, weight: .bold))
                        .frame(maxWidth: .infinity).padding(14)
                        .background(EzzPalette.orange, in: RoundedRectangle(cornerRadius: 13))
                        .foregroundStyle(.black)
                }.buttonStyle(.plain)
            }
            .padding(16).background(EzzPalette.panel, in: RoundedRectangle(cornerRadius: 20))
            InfoNote(text: "در نسخه بعد، فهرست DNSهای سالم، انتخاب بر اساس موقعیت، تست پینگ و تست سرعت به این بخش متصل می‌شود.")
        }
        .alert("قابلیت در دست پیاده‌سازی", isPresented: $showInfo) {
            Button("باشه", role: .cancel) {}
        } message: {
            Text("این دکمه فعلاً تست شبکه اجرا نمی‌کند. اتصال واقعی باید از طریق قابلیت‌های مجاز Network Extension در iOS انجام شود.")
        }
    }
}

private struct ProScreen: View {
    var body: some View {
        ScreenScroll(title: "اشتراک پرو", subtitle: "مدیریت حساب کاربری و وضعیت اشتراک") {
            VStack(spacing: 14) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 48)).foregroundStyle(EzzPalette.orange)
                Text("حساب کاربری").font(.system(size: 18, weight: .bold))
                Text("برای مشاهده اطلاعات حساب، ابتدا اتصال به سرویس حساب کاربری پیکربندی می‌شود.")
                    .font(.system(size: 12)).foregroundStyle(EzzPalette.muted)
                    .multilineTextAlignment(.center)
                Text("ورود و همگام‌سازی در مرحله بعد فعال می‌شود")
                    .font(.system(size: 11, weight: .semibold)).foregroundStyle(EzzPalette.orange)
            }
            .frame(maxWidth: .infinity).padding(25)
            .background(EzzPalette.panel, in: RoundedRectangle(cornerRadius: 22))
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

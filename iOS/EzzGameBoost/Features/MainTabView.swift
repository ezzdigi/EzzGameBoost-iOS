import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case home = "خانه"
    case gaming = "سرور گیمینگ"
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

    var body: some View {
        ZStack {
            Color(red: 0.055, green: 0.065, blue: 0.08).ignoresSafeArea()
            Group {
                switch selected {
                case .home: FeaturePlaceholder(title: "EzzGameBoost", subtitle: "تجربه گیمینگ هوشمند")
                case .gaming: FeaturePlaceholder(title: "سرور گیمینگ", subtitle: "سرورهای رایگان و اختصاصی")
                case .dns: FeaturePlaceholder(title: "DNS Gaming", subtitle: "اتصال و تست DNS")
                case .pro: FeaturePlaceholder(title: "اشتراک پرو", subtitle: "حساب کاربری و سرویس‌های ویژه")
                case .stats: FeaturePlaceholder(title: "آمار شبکه", subtitle: "پینگ و کیفیت اتصال")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 0) {
                ForEach(AppTab.allCases) { tab in
                    Button { selected = tab } label: {
                        VStack(spacing: 5) {
                            Image(systemName: tab.symbol).font(.system(size: 17, weight: .semibold))
                            Text(tab.rawValue).font(.system(size: 10, weight: .medium))
                        }
                        .foregroundStyle(selected == tab ? Color.orange : Color.gray)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(.ultraThinMaterial)
        }
    }
}

struct FeaturePlaceholder: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "bolt.shield.fill")
                .font(.system(size: 54))
                .foregroundStyle(.orange)
            Text(title)
                .font(.system(size: 27, weight: .black))
                .foregroundStyle(.white)
            Text(subtitle)
                .font(.system(size: 14))
                .foregroundStyle(.gray)
            Text("نسخه iOS در حال توسعه")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.orange)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color.orange.opacity(0.12), in: Capsule())
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}
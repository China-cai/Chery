import SwiftUI

@main
struct CheryConnectApp: App {
    @StateObject private var container = AppContainer.shared
    @State private var selectedTab = 0

    var body: some Scene {
        WindowGroup {
            if container.auth.isLoggedIn {
                MainTabView(selectedTab: $selectedTab)
                    .environmentObject(container)
                    .task {
                        await container.auth.restoreIfNeeded()
                    }
            } else {
                LoginView()
                    .environmentObject(container)
            }
        }
    }
}

// MARK: - Main Tab Container

struct MainTabView: View {
    @Binding var selectedTab: Int
    @EnvironmentObject var container: AppContainer

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("首页")
                }
                .tag(0)
                .environmentObject(container)

            PlaceholderView(title: "同学", systemImage: "person.2.fill")
                .tabItem {
                    Image(systemName: "person.2.fill")
                    Text("同学")
                }
                .tag(1)

            HomeView()
                .tabItem {
                    Image(systemName: "car.fill")
                    Text("爱车")
                }
                .tag(2)
                .environmentObject(container)

            PlaceholderView(title: "商城", systemImage: "bag.fill")
                .tabItem {
                    Image(systemName: "bag.fill")
                    Text("商城")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Image(systemName: "person.circle.fill")
                    Text("我的")
                }
                .tag(4)
                .environmentObject(container)
        }
        .tint(Color(red: 0.09, green: 0.38, blue: 0.16))
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithDefaultBackground()
            UITabBar.appearance().standardAppearance = appearance
            if #available(iOS 15.0, *) {
                UITabBar.appearance().scrollEdgeAppearance = appearance
            }
        }
    }
}

struct PlaceholderView: View {
    let title: String
    let systemImage: String
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: systemImage)
                    .font(.system(size: 60))
                    .foregroundColor(.gray.opacity(0.5))
                Text(title)
                    .font(.title2)
                    .foregroundColor(.secondary)
                Text("功能开发中")
                    .font(.subheadline)
                    .foregroundColor(.secondary.opacity(0.5))
            }
            .navigationTitle(title)
        }
    }
}
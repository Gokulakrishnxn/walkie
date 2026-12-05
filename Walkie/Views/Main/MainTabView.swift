import SwiftUI

struct MainTabView: View {
    enum Tab: Hashable { case home, friends, profile }
    @State private var tab: Tab = .home

    var body: some View {
        TabView(selection: $tab) {
            HomeView(openFriends: { tab = .friends })
                .tabItem { Label("Home", systemImage: "antenna.radiowaves.left.and.right") }
                .tag(Tab.home)
            FriendsView()
                .tabItem { Label("Friends", systemImage: "person.2.fill") }
                .tag(Tab.friends)
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
                .tag(Tab.profile)
        }
        .tint(W.signal)
    }
}

import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("홈", systemImage: "house.fill") }
            PastMeetingsView()
                .tabItem { Label("지난모임", systemImage: "calendar") }
            MembersView()
                .tabItem { Label("멤버", systemImage: "person.2.fill") }
        }
        .tint(Theme.accent)
    }
}

// 멤버 탭은 Phase 1에서 채움 (지금은 더미 표시)
struct MembersView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        NavigationStack {
            List(store.group.members) { m in
                HStack {
                    AvatarView(member: m)
                    Text(m.name).font(.body)
                    Spacer()
                    if m.id == store.me.id {
                        Text("나").font(.caption).foregroundStyle(Theme.accent)
                    }
                }
            }
            .navigationTitle(store.group.name)
        }
    }
}

#Preview {
    RootTabView().environmentObject(AppStore())
}

import SwiftUI

@main
struct MoyeoraApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .onAppear { NotificationManager.requestAuthorization() }
        }
    }
}

// 앱 공통 색/스타일
enum Theme {
    static let accent = Color(hex: "4F7CFF")
    static let accentSoft = Color(hex: "EAF0FF")
    static let ink = Color(hex: "1F2430")
    static let sub = Color(hex: "6B7280")
    static let ok = Color(hex: "1FB574")
    static let bg = Color(hex: "F4F6FB")
    static let line = Color(hex: "E2E6EF")
}

import SwiftUI

struct PastMeetingsView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(store.past) { m in
                        pastCard(m)
                    }
                    Text("📌 끝난 모임은 정산 요약 카드로 자동 보관돼요.\n\"1년 전 오늘\" 회고 알림은 v2 예정.")
                        .font(.caption).foregroundStyle(Theme.sub)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                }
                .padding(16)
            }
            .background(Theme.bg)
            .navigationTitle("지난 모임")
        }
    }

    private func pastCard(_ m: Meeting) -> some View {
        let total = m.expenses.reduce(0) { $0 + $1.amount }
        return Card {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Theme.accentSoft)
                    .frame(width: 64, height: 64)
                    .overlay(Text(m.emoji).font(.system(size: 28)))
                VStack(alignment: .leading, spacing: 4) {
                    Text(m.title).font(.headline)
                    Text("\(m.attendeeIds.count)명").font(.caption).foregroundStyle(Theme.sub)
                    Text(total > 0 ? "정산 완료 · \(total.won)" : "정산 없음")
                        .font(.caption).foregroundStyle(Theme.sub)
                }
                Spacer()
            }
        }
    }
}

#Preview {
    PastMeetingsView().environmentObject(AppStore())
}

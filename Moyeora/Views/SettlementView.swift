import SwiftUI

struct SettlementView: View {
    @EnvironmentObject var store: AppStore
    let meetingId: UUID
    @State private var showingAdd = false

    private var meeting: Meeting? { store.meetings.first { $0.id == meetingId } }

    var body: some View {
        if let m = meeting {
            let transfers = Settlement.minimalTransfers(expenses: m.expenses)
            let total = m.expenses.reduce(0) { $0 + $1.amount }
            let attendeesOnly = store.group.members.filter { m.attendeeIds.contains($0.id) }
            let attendees = attendeesOnly.isEmpty ? store.group.members : attendeesOnly

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    SectionLabel("누가 얼마 냈나")
                    Spacer()
                    Button { showingAdd = true } label: {
                        Label("추가", systemImage: "plus.circle.fill")
                            .font(.subheadline).foregroundStyle(Theme.accent)
                    }
                }
                Card {
                    VStack(spacing: 0) {
                        if m.expenses.isEmpty {
                            Text("아직 지출이 없어요. + 추가로 입력하세요.")
                                .font(.subheadline).foregroundStyle(Theme.sub)
                                .padding(.vertical, 8)
                        }
                        ForEach(m.expenses) { e in
                            HStack {
                                Text(e.label)
                                if let p = store.member(e.payerId) {
                                    Text("(\(p.name))").foregroundStyle(Theme.sub)
                                }
                                Spacer()
                                Text(e.amount.won).fontWeight(.semibold)
                                Button {
                                    store.removeExpense(meetingId: m.id, expenseId: e.id)
                                } label: {
                                    Image(systemName: "minus.circle")
                                        .foregroundStyle(Theme.sub)
                                }
                            }
                            .font(.subheadline)
                            .padding(.vertical, 8)
                            Divider()
                        }
                        HStack {
                            Text("총합 / \(m.attendeeIds.count)명").fontWeight(.bold)
                            Spacer()
                            Text(total.won).fontWeight(.bold)
                        }
                        .padding(.top, 8)
                    }
                }

                SectionLabel("이렇게 보내면 끝! (최소 송금)")
                if transfers.isEmpty {
                    Card { Text("정산할 내역이 없어요").foregroundStyle(Theme.sub) }
                } else {
                    ForEach(transfers) { t in
                        transferRow(t)
                    }
                }

                Text("💡 1/N로 나눠서, 더 낸 사람은 받고 덜 낸 사람은 보냄. 송금 횟수를 최소로 정리해요.")
                    .font(.caption).foregroundStyle(Theme.sub)

                if m.status != .done {
                    PrimaryButton(title: "모임 종료 (지난 모임으로)", ghost: true) {
                        store.finishMeeting(meetingId: m.id)
                    }
                    .padding(.top, 4)
                }
            }
            .padding(16)
            .sheet(isPresented: $showingAdd) {
                AddExpenseView(meetingId: m.id, candidates: attendees)
            }
        }
    }

    private func transferRow(_ t: Transfer) -> some View {
        HStack {
            if let from = store.member(t.fromId), let to = store.member(t.toId) {
                Text(from.name).fontWeight(.bold)
                Image(systemName: "arrow.right").foregroundStyle(Theme.sub)
                Text(to.name)
            }
            Spacer()
            Text(t.amount.won).fontWeight(.bold)
        }
        .padding(12)
        .background(Theme.ok.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    let store = AppStore()
    return SettlementView(meetingId: store.meetings[0].id)
        .environmentObject(store)
}

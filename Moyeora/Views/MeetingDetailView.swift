import SwiftUI

struct MeetingDetailView: View {
    @EnvironmentObject var store: AppStore
    let meetingId: UUID
    @State private var tab = 0

    private var meeting: Meeting? {
        store.meetings.first { $0.id == meetingId }
    }

    var body: some View {
        Group {
            if let m = meeting {
                VStack(spacing: 0) {
                    Picker("", selection: $tab) {
                        Text("투표").tag(0)
                        Text("정보").tag(1)
                        Text("정산").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    ScrollView {
                        switch tab {
                        case 0: votingTab(m)
                        case 1: infoTab(m)
                        default: SettlementView(meetingId: m.id)
                        }
                    }
                }
                .background(Theme.bg)
                .navigationTitle(m.title)
                .navigationBarTitleDisplayMode(.inline)
            } else {
                Text("모임을 찾을 수 없어요")
            }
        }
    }

    // MARK: 투표 탭
    private func votingTab(_ m: Meeting) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionLabel("언제 가능해? (가능한 날 탭)")
            Card {
                FlowChips(m.dateOptions.map { d in
                    (d.label, m.voteCount(forDate: d.id), m.topDateOption()?.id == d.id, d.id)
                }) { id in
                    store.toggleDateVote(meetingId: m.id, dateId: id)
                }
                if let top = m.topDateOption() {
                    Text("👍 \(top.label)이 제일 많이 돼요")
                        .font(.caption).foregroundStyle(Theme.sub).padding(.top, 8)
                }
            }
            SectionLabel("어디서?")
            Card {
                FlowChips(m.placeOptions.map { p in
                    (p.label, m.voteCount(forPlace: p.id), false, p.id)
                }) { id in
                    store.togglePlaceVote(meetingId: m.id, placeId: id)
                }
            }
            SectionLabel("참석 (\(m.attendeeIds.count)명)")
            AvatarStack(members: store.group.members.filter { m.attendeeIds.contains($0.id) })

            if m.status == .voting {
                PrimaryButton(title: "이 날로 확정하기 (방장)") {
                    store.confirmMeeting(meetingId: m.id)
                }
                .padding(.top, 8)
                PrimaryButton(
                    title: store.isAttending(meetingId: m.id) ? "참석 취소" : "나도 참석!",
                    ghost: true
                ) {
                    store.toggleAttendance(meetingId: m.id)
                }
            }
        }
        .padding(16)
    }

    // MARK: 정보 탭
    private func infoTab(_ m: Meeting) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if m.status == .confirmed {
                Card(highlighted: true) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("✅ 확정됨").font(.headline)
                        if let d = m.dateOptions.first(where: { $0.id == m.confirmedDateId }) {
                            Label(d.label, systemImage: "calendar")
                        }
                        if let p = m.placeOptions.first(where: { $0.id == m.confirmedPlaceId }) {
                            Label(p.label, systemImage: "mappin.and.ellipse")
                        }
                    }
                }
            }
            if !m.memo.isEmpty {
                Card { Text("📝 \(m.memo)") }
            }
        }
        .padding(16)
    }
}

// 칩들을 감싸는 간단한 래핑 레이아웃
struct FlowChips: View {
    let items: [(String, Int, Bool, UUID)]
    let onTap: (UUID) -> Void
    init(_ items: [(String, Int, Bool, UUID)], onTap: @escaping (UUID) -> Void) {
        self.items = items; self.onTap = onTap
    }
    var body: some View {
        HStack {
            ForEach(items, id: \.3) { it in
                Button { onTap(it.3) } label: {
                    VoteChip(label: it.0, count: it.1, isBest: it.2)
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
    }
}

#Preview {
    let store = AppStore()
    return NavigationStack {
        MeetingDetailView(meetingId: store.meetings[0].id)
            .environmentObject(store)
    }
}

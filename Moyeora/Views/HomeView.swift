import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AppStore
    @State private var showingCreate = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {

                    if store.upcoming.isEmpty && store.voting.isEmpty {
                        VStack(spacing: 8) {
                            Text("🗓️").font(.system(size: 44))
                            Text("아직 잡힌 모임이 없어요")
                                .font(.headline)
                            Text("아래 버튼으로 첫 모임을 만들어보세요!")
                                .font(.subheadline).foregroundStyle(Theme.sub)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    }

                    if !store.upcoming.isEmpty {
                        SectionLabel("다가오는 모임")
                        ForEach(store.upcoming) { m in
                            NavigationLink(value: m.id) { upcomingCard(m) }
                                .buttonStyle(.plain)
                        }
                    }

                    if !store.voting.isEmpty {
                        SectionLabel("투표 진행 중")
                        ForEach(store.voting) { m in
                            NavigationLink(value: m.id) { votingCard(m) }
                                .buttonStyle(.plain)
                        }
                    }

                    PrimaryButton(title: "+ 새 모임 만들기") { showingCreate = true }
                        .padding(.top, 4)
                }
                .padding(16)
            }
            .background(Theme.bg)
            .navigationTitle("우리 모임")
            .navigationDestination(for: UUID.self) { id in
                if let m = store.meetings.first(where: { $0.id == id }) {
                    MeetingDetailView(meetingId: m.id)
                }
            }
            .sheet(isPresented: $showingCreate) {
                CreateMeetingView()
            }
        }
    }

    private func upcomingCard(_ m: Meeting) -> some View {
        Card(highlighted: true) {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(m.emoji) \(m.title)").font(.headline)
                if let d = m.confirmedDate, let p = m.confirmedPlace {
                    Text("\(DateHelper.label(d)) · \(p.label)")
                        .font(.subheadline).foregroundStyle(Theme.sub)
                }
                AvatarStack(members: store.group.members.filter { m.attendeeIds.contains($0.id) })
                let dday = m.confirmedDate.map { DateHelper.dDayText($0) } ?? ""
                Text("⏰ \(dday) · \(m.attendeeIds.count)명 참석")
                    .font(.caption).foregroundStyle(Theme.sub)
            }
        }
    }

    private func votingCard(_ m: Meeting) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(m.emoji) \(m.title)").font(.headline)
                Text("날짜 투표 중 · \(m.votes.count)/\(store.group.members.count) 응답")
                    .font(.subheadline).foregroundStyle(Theme.sub)
                HStack {
                    ForEach(m.dateOptions) { d in
                        VoteChip(label: d.label, count: m.voteCount(forDate: d.id),
                                 isBest: m.topDateOption()?.id == d.id)
                    }
                }
            }
        }
    }
}

struct SectionLabel: View {
    let text: String
    init(_ t: String) { text = t }
    var body: some View {
        Text(text).font(.subheadline.bold()).foregroundStyle(Theme.ink)
    }
}

#Preview {
    HomeView().environmentObject(AppStore())
}

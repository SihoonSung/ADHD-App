import Foundation
import SwiftUI

// 앱 전역 상태 (더미 데이터). Firebase 연동은 v다음 단계에서 이 계층만 교체.
@MainActor
final class AppStore: ObservableObject {
    @Published var group: FriendGroup
    @Published var meetings: [Meeting]

    /// 현재 로그인한 "나" (더미)
    var me: Member { group.members[0] }

    init() {
        let mem = MockData.members
        self.group = FriendGroup(name: "절친 5인방", inviteCode: "MOYEORA", members: mem)
        self.meetings = MockData.meetings(members: mem)
    }

    func member(_ id: UUID) -> Member? {
        group.members.first { $0.id == id }
    }

    var upcoming: [Meeting] { meetings.filter { $0.status == .confirmed } }
    var voting: [Meeting] { meetings.filter { $0.status == .voting } }
    var past: [Meeting] { meetings.filter { $0.status == .done } }

    func addMeeting(_ m: Meeting) { meetings.insert(m, at: 0) }

    // 내 투표 row를 보장하고 인덱스 반환
    private func myVoteIndex(_ mi: Int) -> Int {
        if let vi = meetings[mi].votes.firstIndex(where: { $0.memberId == me.id }) { return vi }
        meetings[mi].votes.append(Vote(memberId: me.id))
        return meetings[mi].votes.count - 1
    }

    func toggleDateVote(meetingId: UUID, dateId: UUID) {
        guard let mi = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        let vi = myVoteIndex(mi)
        if meetings[mi].votes[vi].dateIds.contains(dateId) {
            meetings[mi].votes[vi].dateIds.remove(dateId)
        } else {
            meetings[mi].votes[vi].dateIds.insert(dateId)
        }
    }

    func togglePlaceVote(meetingId: UUID, placeId: UUID) {
        guard let mi = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        let vi = myVoteIndex(mi)
        if meetings[mi].votes[vi].placeIds.contains(placeId) {
            meetings[mi].votes[vi].placeIds.remove(placeId)
        } else {
            meetings[mi].votes[vi].placeIds.insert(placeId)
        }
    }

    // 내 참석 여부 토글
    func toggleAttendance(meetingId: UUID) {
        guard let mi = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        if meetings[mi].attendeeIds.contains(me.id) {
            meetings[mi].attendeeIds.remove(me.id)
        } else {
            meetings[mi].attendeeIds.insert(me.id)
        }
    }

    func isAttending(meetingId: UUID) -> Bool {
        meetings.first { $0.id == meetingId }?.attendeeIds.contains(me.id) ?? false
    }

    // 방장 확정: 최다 득표 날짜/장소로 자동 확정 (없으면 첫 후보)
    func confirmMeeting(meetingId: UUID) {
        guard let mi = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        let m = meetings[mi]
        let bestDate = m.topDateOption()?.id ?? m.dateOptions.first?.id
        let bestPlace = m.placeOptions.max { a, b in
            m.voteCount(forPlace: a.id) < m.voteCount(forPlace: b.id)
        }?.id ?? m.placeOptions.first?.id
        meetings[mi].confirmedDateId = bestDate
        meetings[mi].confirmedPlaceId = bestPlace
        meetings[mi].status = .confirmed
        // 투표 참여자를 참석자로 흡수
        for v in m.votes where !v.dateIds.isEmpty {
            meetings[mi].attendeeIds.insert(v.memberId)
        }
        // D-3 / D-DAY 로컬 알림 등록
        NotificationManager.scheduleReminders(for: meetings[mi])
    }

    // 모임 종료 (지난 모임으로)
    func finishMeeting(meetingId: UUID) {
        guard let mi = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        meetings[mi].status = .done
        NotificationManager.cancel(meetingId: meetingId)
    }

    // 지출 추가 / 삭제
    func addExpense(meetingId: UUID, _ e: Expense) {
        guard let mi = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        meetings[mi].expenses.append(e)
    }

    func removeExpense(meetingId: UUID, expenseId: UUID) {
        guard let mi = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        meetings[mi].expenses.removeAll { $0.id == expenseId }
    }
}

// MARK: - 더미 데이터
enum MockData {
    static let members: [Member] = [
        Member(name: "민지", emoji: "🦊", colorHex: "4F7CFF"),
        Member(name: "수현", emoji: "🐻", colorHex: "F0A500"),
        Member(name: "지우", emoji: "🐸", colorHex: "1FB574"),
        Member(name: "현우", emoji: "🐰", colorHex: "E06FAE"),
        Member(name: "태양", emoji: "🐵", colorHex: "8B5CF6"),
    ]

    static func meetings(members m: [Member]) -> [Meeting] {
        let cal = Calendar.current
        let d1 = cal.date(byAdding: .day, value: 3, to: Date())!
        let d2 = cal.date(byAdding: .day, value: 4, to: Date())!

        // 확정된 모임 (정산 더미 포함)
        let dOpt = DateOption(label: "4/20 (토)", date: d1)
        let pOpt = PlaceOption(label: "망원한강공원")
        let allIds = Set(m.map { $0.id })
        let confirmed = Meeting(
            title: "4월 한강 고기파티", emoji: "🍖",
            memo: "돗자리랑 고기는 민지가 준비!",
            status: .confirmed,
            dateOptions: [dOpt], placeOptions: [pOpt],
            confirmedDateId: dOpt.id, confirmedPlaceId: pOpt.id,
            attendeeIds: Set(m.prefix(4).map { $0.id }),
            expenses: [
                Expense(payerId: m[0].id, amount: 72000, label: "🥩 고기값", participantIds: Set(m.prefix(4).map { $0.id })),
                Expense(payerId: m[1].id, amount: 36000, label: "🍺 술/음료", participantIds: Set(m.prefix(4).map { $0.id })),
                Expense(payerId: m[2].id, amount: 12000, label: "🚕 택시", participantIds: Set(m.prefix(4).map { $0.id })),
            ]
        )

        // 투표 중 모임
        let v1 = DateOption(label: "토", date: d1)
        let v2 = DateOption(label: "일", date: d2)
        let vp = PlaceOption(label: "CGV 용산")
        let voting = Meeting(
            title: "영화 보러 가기", emoji: "🎬",
            status: .voting,
            dateOptions: [v1, v2], placeOptions: [vp],
            votes: [
                Vote(memberId: m[0].id, dateIds: [v1.id], placeIds: [vp.id]),
                Vote(memberId: m[1].id, dateIds: [v1.id, v2.id], placeIds: [vp.id]),
                Vote(memberId: m[2].id, dateIds: [v1.id], placeIds: [vp.id]),
            ]
        )

        // 지난 모임
        let past = Meeting(
            title: "민지 생일파티", emoji: "🎂",
            status: .done,
            attendeeIds: allIds,
            expenses: [
                Expense(payerId: m[1].id, amount: 84000, label: "🎂 케이크+식사", participantIds: allIds)
            ]
        )

        return [confirmed, voting, past]
    }
}

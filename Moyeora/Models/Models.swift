import Foundation
import SwiftUI

// MARK: - 멤버
struct Member: Identifiable, Hashable {
    let id: UUID
    var name: String
    var emoji: String
    var colorHex: String

    var color: Color { Color(hex: colorHex) }

    init(id: UUID = UUID(), name: String, emoji: String, colorHex: String) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.colorHex = colorHex
    }
}

// MARK: - 투표 후보
struct DateOption: Identifiable, Hashable {
    let id: UUID
    var label: String        // "4/20 (토)"
    var date: Date
    init(id: UUID = UUID(), label: String, date: Date) {
        self.id = id; self.label = label; self.date = date
    }
}

struct PlaceOption: Identifiable, Hashable {
    let id: UUID
    var label: String        // "망원한강공원"
    init(id: UUID = UUID(), label: String) {
        self.id = id; self.label = label
    }
}

// MARK: - 투표 (멤버별)
struct Vote: Hashable {
    var memberId: UUID
    var dateIds: Set<UUID> = []
    var placeIds: Set<UUID> = []
}

// MARK: - 지출
struct Expense: Identifiable, Hashable {
    let id: UUID
    var payerId: UUID
    var amount: Int
    var label: String
    var participantIds: Set<UUID>   // 이 항목을 나눠 낼 사람
    init(id: UUID = UUID(), payerId: UUID, amount: Int, label: String, participantIds: Set<UUID>) {
        self.id = id; self.payerId = payerId; self.amount = amount
        self.label = label; self.participantIds = participantIds
    }
}

// MARK: - 모임
enum MeetingStatus: String {
    case voting     // 투표 중
    case confirmed  // 확정됨
    case done       // 끝남
}

struct Meeting: Identifiable, Hashable {
    let id: UUID
    var title: String
    var emoji: String
    var memo: String
    var status: MeetingStatus
    var dateOptions: [DateOption]
    var placeOptions: [PlaceOption]
    var votes: [Vote]
    var confirmedDateId: UUID?
    var confirmedPlaceId: UUID?
    var attendeeIds: Set<UUID>
    var expenses: [Expense]

    init(id: UUID = UUID(), title: String, emoji: String = "📌", memo: String = "",
         status: MeetingStatus = .voting, dateOptions: [DateOption] = [],
         placeOptions: [PlaceOption] = [], votes: [Vote] = [],
         confirmedDateId: UUID? = nil, confirmedPlaceId: UUID? = nil,
         attendeeIds: Set<UUID> = [], expenses: [Expense] = []) {
        self.id = id; self.title = title; self.emoji = emoji; self.memo = memo
        self.status = status; self.dateOptions = dateOptions; self.placeOptions = placeOptions
        self.votes = votes; self.confirmedDateId = confirmedDateId
        self.confirmedPlaceId = confirmedPlaceId; self.attendeeIds = attendeeIds
        self.expenses = expenses
    }

    // 가장 많이 득표한 날짜 후보
    func topDateOption() -> DateOption? {
        dateOptions.max { a, b in voteCount(forDate: a.id) < voteCount(forDate: b.id) }
    }
    func voteCount(forDate id: UUID) -> Int {
        votes.filter { $0.dateIds.contains(id) }.count
    }
    func voteCount(forPlace id: UUID) -> Int {
        votes.filter { $0.placeIds.contains(id) }.count
    }
}

// MARK: - 그룹 (SwiftUI의 Group 뷰와 충돌 방지를 위해 FriendGroup)
struct FriendGroup: Identifiable {
    let id: UUID
    var name: String
    var inviteCode: String
    var members: [Member]
    init(id: UUID = UUID(), name: String, inviteCode: String, members: [Member]) {
        self.id = id; self.name = name; self.inviteCode = inviteCode; self.members = members
    }
}

// MARK: - Color(hex) 헬퍼
extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var rgb: UInt64 = 0
        Scanner(string: h).scanHexInt64(&rgb)
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}

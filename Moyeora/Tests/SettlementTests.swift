import XCTest
@testable import Moyeora

// 정산 알고리즘 단위 테스트.
// Xcode에서 Test 타깃에 이 파일과 Models/Settlement.swift, Models/Models.swift 포함 후 ⌘U.
final class SettlementTests: XCTestCase {

    // 테스트용 멤버 UUID 4개
    let a = UUID(), b = UUID(), c = UUID(), d = UUID()
    var all: Set<UUID> { [a, b, c, d] }

    // MARK: net 합은 항상 0
    func testNetSumsToZero() {
        let expenses = [
            Expense(payerId: a, amount: 72000, label: "고기", participantIds: all),
            Expense(payerId: b, amount: 36000, label: "술", participantIds: all),
            Expense(payerId: c, amount: 12000, label: "택시", participantIds: all),
        ]
        let net = Settlement.netBalances(expenses: expenses)
        XCTAssertEqual(net.values.reduce(0, +), 0)
        XCTAssertTrue(Settlement.isBalanced(expenses: expenses))
    }

    // MARK: 한강 고기파티 시나리오 — 정확한 net 값
    func testKnownScenarioNet() {
        let expenses = [
            Expense(payerId: a, amount: 72000, label: "고기", participantIds: all),
            Expense(payerId: b, amount: 36000, label: "술", participantIds: all),
            Expense(payerId: c, amount: 12000, label: "택시", participantIds: all),
        ]
        let net = Settlement.netBalances(expenses: expenses)
        XCTAssertEqual(net[a], 42000)   // 72000 - 30000
        XCTAssertEqual(net[b], 6000)    // 36000 - 30000
        XCTAssertEqual(net[c], -18000)  // 12000 - 30000
        XCTAssertEqual(net[d], -30000)  // 0 - 30000
    }

    // MARK: 송금 후 모두 정산되어 잔액 0
    func testTransfersSettleEveryone() {
        let expenses = [
            Expense(payerId: a, amount: 72000, label: "고기", participantIds: all),
            Expense(payerId: b, amount: 36000, label: "술", participantIds: all),
            Expense(payerId: c, amount: 12000, label: "택시", participantIds: all),
        ]
        var net = Settlement.netBalances(expenses: expenses)
        for t in Settlement.minimalTransfers(expenses: expenses) {
            net[t.fromId, default: 0] += t.amount
            net[t.toId, default: 0] -= t.amount
        }
        XCTAssertTrue(net.values.allSatisfy { $0 == 0 })
    }

    // MARK: 채권자 수가 송금 횟수 상한 — greedy는 (참여자-1) 이하
    func testTransferCountReasonable() {
        let expenses = [
            Expense(payerId: a, amount: 72000, label: "고기", participantIds: all),
            Expense(payerId: b, amount: 36000, label: "술", participantIds: all),
            Expense(payerId: c, amount: 12000, label: "택시", participantIds: all),
        ]
        let transfers = Settlement.minimalTransfers(expenses: expenses)
        XCTAssertLessThanOrEqual(transfers.count, all.count - 1)
    }

    // MARK: 반올림 — 10000을 3명이 나눠도 합계 보존
    func testRoundingPreservesTotal() {
        let three: Set<UUID> = [a, b, c]
        let expenses = [
            Expense(payerId: a, amount: 10000, label: "간식", participantIds: three)
        ]
        let net = Settlement.netBalances(expenses: expenses)
        // 부담액 합 = 결제액 (반올림 오차로 새 돈이 생기지 않음)
        let owed = [b, c].compactMap { net[$0] }.reduce(0, +)  // b,c는 음수
        // a는 +결제 - 자기부담. 전체 합은 0이어야 함
        XCTAssertEqual(net.values.reduce(0, +), 0)
        XCTAssertLessThan(owed, 0)
    }

    // MARK: 부분 참여 — 택시는 일부만 나눠 냄
    func testPartialParticipants() {
        let expenses = [
            Expense(payerId: a, amount: 20000, label: "택시", participantIds: [a, b]) // a,b만
        ]
        let net = Settlement.netBalances(expenses: expenses)
        XCTAssertEqual(net[a], 10000)   // 20000 낸 뒤 10000 부담
        XCTAssertEqual(net[b], -10000)
        XCTAssertNil(net[c])            // 참여 안 함
        XCTAssertEqual(net.values.reduce(0, +), 0)
    }

    // MARK: 지출 없음 — 송금 없음
    func testEmptyExpenses() {
        XCTAssertTrue(Settlement.minimalTransfers(expenses: []).isEmpty)
        XCTAssertTrue(Settlement.isBalanced(expenses: []))
    }
}

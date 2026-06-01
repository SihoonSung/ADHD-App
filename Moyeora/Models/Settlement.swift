import Foundation

// 정산 결과 한 건: from → to 에게 amount 원 보내기
struct Transfer: Identifiable, Hashable {
    let id = UUID()
    let fromId: UUID
    let toId: UUID
    let amount: Int
}

enum Settlement {

    /// 멤버별 순잔액(net) 계산: 낸 돈 - 써야 할 돈.
    /// 양수 = 받을 사람, 음수 = 보낼 사람.
    static func netBalances(expenses: [Expense]) -> [UUID: Int] {
        var net: [UUID: Int] = [:]
        for e in expenses {
            // 낸 사람: +금액
            net[e.payerId, default: 0] += e.amount
            // 나눠 낼 사람들: 1/N (반올림 오차는 첫 사람에게 몰아줌)
            let n = e.participantIds.count
            guard n > 0 else { continue }
            let share = e.amount / n
            let remainder = e.amount % n
            for (idx, pid) in e.participantIds.sorted(by: { $0.uuidString < $1.uuidString }).enumerated() {
                net[pid, default: 0] -= share + (idx < remainder ? 1 : 0)
            }
        }
        return net
    }

    /// 최소 송금 횟수 매칭 (greedy).
    /// 가장 많이 받을 사람과 가장 많이 보낼 사람을 반복적으로 매칭.
    static func minimalTransfers(expenses: [Expense]) -> [Transfer] {
        let net = netBalances(expenses: expenses)

        var creditors = net.filter { $0.value > 0 }
            .map { (id: $0.key, amount: $0.value) }
            .sorted { $0.amount > $1.amount }
        var debtors = net.filter { $0.value < 0 }
            .map { (id: $0.key, amount: -$0.value) }   // 양수로 변환
            .sorted { $0.amount > $1.amount }

        var transfers: [Transfer] = []
        var ci = 0, di = 0
        while ci < creditors.count && di < debtors.count {
            let pay = min(creditors[ci].amount, debtors[di].amount)
            if pay > 0 {
                transfers.append(Transfer(fromId: debtors[di].id,
                                          toId: creditors[ci].id,
                                          amount: pay))
            }
            creditors[ci].amount -= pay
            debtors[di].amount -= pay
            if creditors[ci].amount == 0 { ci += 1 }
            if debtors[di].amount == 0 { di += 1 }
        }
        return transfers
    }

    /// 검증: net 합이 0인지 (반올림 오차 제외).
    static func isBalanced(expenses: [Expense]) -> Bool {
        netBalances(expenses: expenses).values.reduce(0, +) == 0
    }
}

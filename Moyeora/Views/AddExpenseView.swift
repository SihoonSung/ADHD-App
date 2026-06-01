import SwiftUI

struct AddExpenseView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    let meetingId: UUID
    let candidates: [Member]   // 참석자 (나눠 낼 후보)

    @State private var label = ""
    @State private var amountText = ""
    @State private var payerId: UUID?
    @State private var participantIds: Set<UUID> = []

    var body: some View {
        NavigationStack {
            Form {
                Section("무엇에 썼나") {
                    TextField("예: 🥩 고기값", text: $label)
                    TextField("금액 (원)", text: $amountText)
                        .keyboardType(.numberPad)
                }
                Section("누가 냈나") {
                    Picker("결제한 사람", selection: $payerId) {
                        ForEach(candidates) { m in
                            Text("\(m.emoji) \(m.name)").tag(Optional(m.id))
                        }
                    }
                }
                Section("나눠 낼 사람") {
                    ForEach(candidates) { m in
                        Button {
                            if participantIds.contains(m.id) { participantIds.remove(m.id) }
                            else { participantIds.insert(m.id) }
                        } label: {
                            HStack {
                                Text("\(m.emoji) \(m.name)")
                                Spacer()
                                if participantIds.contains(m.id) {
                                    Image(systemName: "checkmark").foregroundStyle(Theme.accent)
                                }
                            }
                        }
                        .tint(Theme.ink)
                    }
                }
            }
            .navigationTitle("지출 추가")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("추가") { save() }.disabled(!canSave)
                }
            }
            .onAppear {
                payerId = candidates.first?.id
                participantIds = Set(candidates.map { $0.id })   // 기본: 전원
            }
        }
    }

    private var amount: Int { Int(amountText.filter { $0.isNumber }) ?? 0 }
    private var canSave: Bool {
        !label.trimmingCharacters(in: .whitespaces).isEmpty
        && amount > 0 && payerId != nil && !participantIds.isEmpty
    }

    private func save() {
        guard let payer = payerId, canSave else { return }
        store.addExpense(meetingId: meetingId,
                         Expense(payerId: payer, amount: amount,
                                 label: label, participantIds: participantIds))
        dismiss()
    }
}

#Preview {
    let store = AppStore()
    return AddExpenseView(meetingId: store.meetings[0].id,
                          candidates: store.group.members)
        .environmentObject(store)
}

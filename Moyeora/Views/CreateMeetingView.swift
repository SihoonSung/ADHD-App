import SwiftUI

struct CreateMeetingView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss

    @State private var title = ""
    @State private var emoji = "📌"
    @State private var memo = ""
    @State private var dateCandidates: [Date] = [
        Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    ]
    @State private var placeLabels: [String] = [""]

    private let emojiChoices = ["📌","🍖","🎬","🎂","⛰️","🍺","☕️","🎮"]

    var body: some View {
        NavigationStack {
            Form {
                Section("모임 제목") {
                    HStack {
                        Menu { ForEach(emojiChoices, id: \.self) { e in
                            Button(e) { emoji = e } } } label: { Text(emoji).font(.title2) }
                        TextField("예: 4월 한강 고기파티", text: $title)
                    }
                }
                Section("날짜 후보") {
                    ForEach(dateCandidates.indices, id: \.self) { i in
                        DatePicker("후보 \(i + 1)", selection: $dateCandidates[i],
                                   displayedComponents: .date)
                    }
                    Button("＋ 날짜 추가") {
                        let next = Calendar.current.date(
                            byAdding: .day, value: 1,
                            to: dateCandidates.last ?? Date()) ?? Date()
                        dateCandidates.append(next)
                    }
                    .foregroundStyle(Theme.accent)
                }
                Section("장소 후보") {
                    ForEach(placeLabels.indices, id: \.self) { i in
                        TextField("예: 망원한강공원", text: $placeLabels[i])
                    }
                    Button("＋ 장소 추가") { placeLabels.append("") }
                        .foregroundStyle(Theme.accent)
                }
                Section("메모 (선택)") {
                    TextField("준비물, 공지 등", text: $memo, axis: .vertical)
                }
            }
            .navigationTitle("새 모임")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("만들기") { create() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func create() {
        let dates = dateCandidates.map { DateOption(label: DateHelper.label($0), date: $0) }
        let places = placeLabels.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .map { PlaceOption(label: $0) }
        let m = Meeting(title: title, emoji: emoji, memo: memo,
                        status: .voting, dateOptions: dates, placeOptions: places)
        store.addMeeting(m)
        dismiss()
    }
}

#Preview {
    CreateMeetingView().environmentObject(AppStore())
}

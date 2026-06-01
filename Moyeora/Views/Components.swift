import SwiftUI

// 멤버 아바타
struct AvatarView: View {
    let member: Member
    var size: CGFloat = 32
    var body: some View {
        ZStack {
            Circle().fill(member.color)
            Text(member.emoji).font(.system(size: size * 0.5))
        }
        .frame(width: size, height: size)
    }
}

// 겹친 아바타 줄
struct AvatarStack: View {
    let members: [Member]
    var size: CGFloat = 28
    var body: some View {
        HStack(spacing: -8) {
            ForEach(members) { m in
                AvatarView(member: m, size: size)
                    .overlay(Circle().stroke(.white, lineWidth: 2))
            }
        }
    }
}

// 카드 컨테이너
struct Card<Content: View>: View {
    var highlighted: Bool = false
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(highlighted ? Theme.accentSoft : Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(highlighted ? Theme.accent : Theme.line, lineWidth: 1)
            )
    }
}

// 기본 버튼
struct PrimaryButton: View {
    let title: String
    var ghost: Bool = false
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .foregroundStyle(ghost ? Theme.accent : .white)
                .background(ghost ? Color.white : Theme.accent)
                .clipShape(RoundedRectangle(cornerRadius: 13))
                .overlay(
                    RoundedRectangle(cornerRadius: 13)
                        .stroke(Theme.accent, lineWidth: ghost ? 1 : 0)
                )
        }
    }
}

// 투표 칩
struct VoteChip: View {
    let label: String
    let count: Int
    var isBest: Bool = false
    var body: some View {
        HStack(spacing: 4) {
            Text(label)
            if count > 0 { Text("✓\(count)").fontWeight(.bold) }
        }
        .font(.caption)
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(isBest ? Theme.ok.opacity(0.15) : Color(hex: "F1F3F8"))
        .foregroundStyle(isBest ? Theme.ok : Theme.ink)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(isBest ? Theme.ok.opacity(0.4) : Theme.line, lineWidth: 1))
    }
}

extension Int {
    var won: String {
        let f = NumberFormatter(); f.numberStyle = .decimal
        return (f.string(from: NSNumber(value: self)) ?? "\(self)") + "원"
    }
}

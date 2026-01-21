import SwiftUI

struct StatusBadge: View {
    let status: EquipmentStatus

    var body: some View {
        Text(status.rawValue)
            .font(.captionMedium)
            .foregroundStyle(Color.textInverse)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(status.color)
            .clipShape(.rect(cornerRadius: Theme.Radius.sm))
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.md) {
        StatusBadge(status: .ok)
        StatusBadge(status: .dueSoon)
        StatusBadge(status: .overdue)
    }
    .padding()
}

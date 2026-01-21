import SwiftUI

struct ChecklistItemRow: View {
    @Bindable var item: ChecklistInstanceItem

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Button("Toggle completion", systemImage: item.isCompleted ? "checkmark.circle.fill" : "circle") {
                withAnimation(Theme.Animation.quick) {
                    item.isCompleted.toggle()
                    item.completedAt = item.isCompleted ? Date() : nil
                }
            }
            .font(.system(size: 24))
            .foregroundStyle(item.isCompleted ? Color.brassAccent : Color.textSecondary)
            .labelStyle(.iconOnly)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(item.text)
                    .font(.bodyRegular)
                    .foregroundStyle(item.isCompleted ? Color.textSecondary : Color.textPrimary)
                    .strikethrough(item.isCompleted)

                if item.skipped, let reason = item.skipReason {
                    Text("Skipped: \(reason)")
                        .font(.captionRegular)
                        .foregroundStyle(Color.statusDueSoon)
                }
            }

            Spacer()
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}

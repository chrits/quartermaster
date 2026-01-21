import SwiftUI

struct SecondaryButton: View {
    let title: String
    let action: () -> Void
    var isDisabled: Bool = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.bodyMedium)
                .foregroundStyle(isDisabled ? Color.textSecondary : Color.navyPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Color.backgroundCard)
                .clipShape(.rect(cornerRadius: Theme.Radius.md))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.md)
                        .stroke(isDisabled ? Color.textSecondary : Color.navyPrimary, lineWidth: 1.5)
                }
        }
        .disabled(isDisabled)
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.md) {
        SecondaryButton(title: "Cancel") {
            print("Tapped")
        }
        SecondaryButton(title: "Disabled", action: {}, isDisabled: true)
    }
    .padding()
}

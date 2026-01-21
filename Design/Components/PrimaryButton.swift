import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var isDisabled: Bool = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.bodyMedium)
                .foregroundStyle(Color.textInverse)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.sm)
                .background(isDisabled ? Color.navyLight : Color.navyPrimary)
                .clipShape(.rect(cornerRadius: Theme.Radius.md))
        }
        .disabled(isDisabled)
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.md) {
        PrimaryButton(title: "Continue") {
            print("Tapped")
        }
        PrimaryButton(title: "Disabled", action: {}, isDisabled: true)
    }
    .padding()
}

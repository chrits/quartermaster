import SwiftUI

struct CardView<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(Theme.Spacing.md)
            .background(Color.backgroundCard)
            .clipShape(.rect(cornerRadius: Theme.Radius.md))
            .cardShadow()
    }
}

#Preview {
    CardView {
        VStack(alignment: .leading) {
            Text("Card Title")
                .font(.heading2)
            Text("Card content goes here")
                .font(.bodyRegular)
        }
    }
    .padding()
}

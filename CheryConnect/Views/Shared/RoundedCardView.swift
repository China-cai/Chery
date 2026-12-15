import SwiftUI

// MARK: - RoundedCardView (ViewModifier)

/// Standard card style used across home screen. Applies padding, white background,
/// large corner radius and a soft drop shadow.
struct RoundedCardView: ViewModifier {

    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func roundedCard() -> some View {
        modifier(RoundedCardView())
    }
}

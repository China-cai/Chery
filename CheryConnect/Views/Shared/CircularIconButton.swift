import SwiftUI

// MARK: - CircularIconButton

/// Round 72x72 gradient button with an SF Symbol in the centre and a caption below.
struct CircularIconButton: View {

    let iconName: String
    let title: String
    let action: () -> Void

    private let size: CGFloat = 72

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.85, green: 0.95, blue: 0.88),
                                    Color.white
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: size, height: size)
                        .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)

                    Image(systemName: iconName)
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(Color(red: 0.15, green: 0.55, blue: 0.28))
                }

                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary.opacity(0.85))
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CircularIconButton(iconName: "lock.fill", title: "车锁", action: {})
}

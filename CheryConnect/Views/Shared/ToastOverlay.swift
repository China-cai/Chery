import SwiftUI

// MARK: - ToastOverlay

/// Transient status overlay (success / error / warning) that disappears automatically.
struct ToastOverlay: View {

    enum ToastType {
        case success
        case error
        case warning
        case info

        var symbolName: String {
            switch self {
            case .success:  return "checkmark.circle.fill"
            case .error:    return "xmark.circle.fill"
            case .warning:  return "exclamationmark.circle.fill"
            case .info:     return "info.circle.fill"
            }
        }

        var tint: Color {
            switch self {
            case .success:  return Color.green
            case .error:    return Color.red
            case .warning:  return Color.orange
            case .info:     return Color.blue
            }
        }
    }

    let message: String
    let type: ToastType

    /// Duration before the toast auto-dismisses.
    var duration: TimeInterval = 2.5

    /// Fires once the toast has been dismissed (manually or by timer).
    var onDismiss: (() -> Void)? = nil

    @State private var isVisible = false

    var body: some View {
        VStack {
            Spacer()

            HStack(spacing: 10) {
                Image(systemName: type.symbolName)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(type.tint)

                Text(message)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.black.opacity(0.72))
            .cornerRadius(14)
            .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 4)
            .padding(.horizontal, 32)
            .padding(.bottom, 60)
            .opacity(isVisible ? 1 : 0)
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .animation(.easeInOut(duration: 0.25), value: isVisible)
            .onTapGesture { dismiss() }
        }
        .onAppear {
            isVisible = true
            Task {
                try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
                dismiss()
            }
        }
    }

    private func dismiss() {
        guard isVisible else { return }
        isVisible = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            onDismiss?()
        }
    }
}

// MARK: - Convenience Modifier

extension View {
    func toast(
        isPresented: Binding<Bool>,
        message: String,
        type: ToastOverlay.ToastType = .info
    ) -> some View {
        ZStack {
            self
            if isPresented.wrappedValue {
                ToastOverlay(message: message, type: type) {
                    isPresented.wrappedValue = false
                }
                .transition(.opacity)
                .zIndex(999)
            }
        }
        .animation(.easeInOut, value: isPresented.wrappedValue)
    }
}

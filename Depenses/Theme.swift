import SwiftUI

extension View {
    func cardSurface() -> some View {
        self
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.gray.opacity(0.11))
            )
    }
}

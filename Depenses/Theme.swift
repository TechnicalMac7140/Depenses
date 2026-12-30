import SwiftUI

extension View {
    func cardSurface() -> some View {
        self
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(CardSurfaceBackground())
    }

    /// Effet de survol natif sur Apple Vision Pro ; sans effet sur les autres appareils.
    @ViewBuilder
    func spatialHoverEffect() -> some View {
        #if os(visionOS)
        self.hoverEffect(.highlight)
        #else
        self
        #endif
    }
}

private struct CardSurfaceBackground: View {
    var body: some View {
        #if os(visionOS)
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .fill(.regularMaterial)
        #else
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(Color.gray.opacity(0.11))
        #endif
    }
}

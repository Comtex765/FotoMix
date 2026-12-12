import SwiftUI

/// Álbum y fecha sobre la parte de abajo de la foto. Lo usan el widget y la vista previa.
struct PhotoCaption: View {
    let item: PhotoItem
    var compact = false

    var body: some View {
        let caption = item.caption
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .center, endPoint: .bottom)

            VStack(alignment: .leading, spacing: 1) {
                Text(caption.title)
                    .font(.system(size: compact ? 12 : 14, weight: .semibold))
                if let subtitle = caption.subtitle {
                    Text(subtitle)
                        .font(.system(size: compact ? 10 : 11, weight: .medium))
                        .opacity(0.85)
                }
            }
            .lineLimit(1)
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.4), radius: 3, y: 1)
            .padding(compact ? 10 : 14)
        }
        .allowsHitTesting(false)
    }
}

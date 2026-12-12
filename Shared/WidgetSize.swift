import CoreGraphics

/// Los cuatro tamaños de widget del escritorio de macOS.
enum WidgetSize: String, CaseIterable, Codable, Identifiable {
    case small, medium, large, extraLarge

    var id: String { rawValue }

    var label: String {
        switch self {
        case .small: "Pequeño"
        case .medium: "Mediano"
        case .large: "Grande"
        case .extraLarge: "Extragrande"
        }
    }

    /// Medida aproximada en puntos, hasta que un widget de este tamaño diga la suya.
    var defaultSize: CGSize {
        switch self {
        case .small: CGSize(width: 170, height: 170)
        case .medium: CGSize(width: 364, height: 170)
        case .large: CGSize(width: 364, height: 382)
        case .extraLarge: CGSize(width: 768, height: 382)
        }
    }

    /// En el pequeño, el texto y los botones van más pequeños.
    var isCompact: Bool { self == .small }
}

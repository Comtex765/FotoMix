import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Prepara la imagen que se ve en el widget: reducida al tamaño justo y recortada con `SmartCrop`.
enum PhotoRenderer {
    /// Fotos por tanda del timeline. macOS descarta en silencio los timelines que pesan
    /// demasiado (con unos 17 MB ya falla), así que van pocas y en JPEG.
    static let maxTimelineEntries = 6

    static func image(for item: PhotoItem, size: CGSize, scale: CGFloat = 2) -> CGImage? {
        let options = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithURL(item.fileURL as CFURL, options) else { return nil }

        // Se decodifica ya reducida: lo justo para llenar el widget, no la foto entera.
        let targetW = max(1, size.width * scale)
        let targetH = max(1, size.height * scale)
        let photoW = Double(max(1, item.width))
        let photoH = Double(max(1, item.height))
        let fill = max(targetW / photoW, targetH / photoH)
        let longSide = max(photoW, photoH)
        let maxPixels = min(longSide, ceil(longSide * fill) + 2)

        let thumbnailOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: Int(maxPixels),
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions as CFDictionary)
        else { return nil }

        let crop = SmartCrop.rect(imageWidth: Double(image.width), imageHeight: Double(image.height),
                                  targetAspect: targetW / targetH, item: item)
        return image.cropping(to: crop) ?? image
    }

    /// La foto del widget ya recortada y comprimida, para guardarla en el timeline.
    static func jpegData(for item: PhotoItem, size: CGSize, quality: Double = 0.8) -> Data? {
        guard let image = image(for: item, size: size) else { return nil }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, UTType.jpeg.identifier as CFString, 1, nil)
        else { return nil }
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
        return CGImageDestinationFinalize(destination) ? data as Data : nil
    }

    static func decode(_ data: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }
}

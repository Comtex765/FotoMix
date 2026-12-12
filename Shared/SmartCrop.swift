import CoreGraphics

/// Elige qué parte de la foto se ve en el widget: la llena sin cortar caras ni lo importante.
enum SmartCrop {
    static func rect(imageWidth w: Double, imageHeight h: Double, targetAspect: Double, item: PhotoItem) -> CGRect {
        // El recorte más grande con la proporción del widget.
        var cw = w, ch = h
        if w / h > targetAspect { cw = h * targetAspect } else { ch = w / targetAspect }

        let faces = item.faces?.scaled(width: w, height: h)
        let subject = item.subject?.scaled(width: w, height: h)

        // Punto que queremos en el centro.
        var cx = item.focusX * w
        var cy = item.focusY * h
        if let faces {
            cx = faces.midX
            // Un poco de aire sobre las cabezas: las caras quedan a un 40 % desde arriba.
            cy = faces.midY + ch * 0.10
        } else if let subject {
            cx = subject.midX
            cy = subject.midY
        }
        var x = cx - cw / 2
        var y = cy - ch / 2

        // Si lo importante cabe, que entre entero. Las caras mandan sobre todo lo demás.
        if let subject {
            x = shift(x, length: cw, toContain: subject.minX...subject.maxX)
            y = shift(y, length: ch, toContain: subject.minY...subject.maxY)
        }
        if let faces {
            x = shift(x, length: cw, toContain: faces.minX...faces.maxX)
            y = shift(y, length: ch, toContain: faces.minY...faces.maxY)
        }

        x = min(max(0, x), w - cw)
        y = min(max(0, y), h - ch)
        return CGRect(x: x, y: y, width: cw, height: ch).integral
    }

    /// Mueve lo mínimo el tramo [start, start + length] para que contenga `range`, si cabe.
    private static func shift(_ start: Double, length: Double, toContain range: ClosedRange<Double>) -> Double {
        let earliest = range.upperBound - length
        let latest = range.lowerBound
        guard earliest <= latest else { return start }
        return min(max(start, earliest), latest)
    }
}

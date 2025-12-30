import SpriteKit

// MARK: - Pixel Art Generator
// Generates retro-style pixel art sprites programmatically
class PixelArtGenerator {

    static let shared = PixelArtGenerator()
    private var textureCache: [String: SKTexture] = [:]

    private init() {}

    // MARK: - Player Ship
    func createPlayerShip(size: CGSize = CGSize(width: 48, height: 48)) -> SKTexture {
        let cacheKey = "playerShip_\(size.width)x\(size.height)"
        if let cached = textureCache[cacheKey] { return cached }

        let pixelSize: CGFloat = 4
        let renderer = UIGraphicsImageRenderer(size: size)

        let image = renderer.image { context in
            let ctx = context.cgContext

            // Ship body colors
            let mainColor = SKColor(red: 0.2, green: 0.7, blue: 0.9, alpha: 1.0)
            let darkColor = SKColor(red: 0.1, green: 0.4, blue: 0.6, alpha: 1.0)
            let lightColor = SKColor(red: 0.4, green: 0.9, blue: 1.0, alpha: 1.0)
            let cockpitColor = SKColor(red: 0.9, green: 0.95, blue: 1.0, alpha: 1.0)
            let engineColor = SKColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0)

            // Ship pixel pattern (12x12 grid)
            let pattern: [[Int]] = [
                [0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0],
                [0, 0, 0, 0, 1, 2, 2, 1, 0, 0, 0, 0],
                [0, 0, 0, 1, 2, 3, 3, 2, 1, 0, 0, 0],
                [0, 0, 1, 2, 2, 2, 2, 2, 2, 1, 0, 0],
                [0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0],
                [1, 2, 2, 2, 1, 1, 1, 1, 2, 2, 2, 1],
                [1, 2, 2, 1, 0, 0, 0, 0, 1, 2, 2, 1],
                [1, 4, 2, 2, 1, 1, 1, 1, 2, 2, 4, 1],
                [0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0],
                [0, 0, 1, 2, 2, 2, 2, 2, 2, 1, 0, 0],
                [0, 0, 0, 1, 5, 1, 1, 5, 1, 0, 0, 0],
                [0, 0, 0, 0, 5, 0, 0, 5, 0, 0, 0, 0],
            ]

            let colors: [Int: SKColor] = [
                0: .clear,
                1: darkColor,
                2: mainColor,
                3: cockpitColor,
                4: lightColor,
                5: engineColor
            ]

            for (row, rowData) in pattern.enumerated() {
                for (col, colorIndex) in rowData.enumerated() {
                    if let color = colors[colorIndex], colorIndex != 0 {
                        ctx.setFillColor(color.cgColor)
                        let rect = CGRect(
                            x: CGFloat(col) * pixelSize,
                            y: CGFloat(row) * pixelSize,
                            width: pixelSize,
                            height: pixelSize
                        )
                        ctx.fill(rect)
                    }
                }
            }
        }

        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        textureCache[cacheKey] = texture
        return texture
    }

    // MARK: - Enemy (Defect Bug)
    func createEnemy(size: CGSize = CGSize(width: 40, height: 40), color: SKColor = .red) -> SKTexture {
        let cacheKey = "enemy_\(size.width)x\(size.height)_\(color.description)"
        if let cached = textureCache[cacheKey] { return cached }

        let pixelSize: CGFloat = 4
        let renderer = UIGraphicsImageRenderer(size: size)

        let image = renderer.image { context in
            let ctx = context.cgContext

            let darkColor = color.darker(by: 0.3)
            let lightColor = color.lighter(by: 0.2)

            // Bug/defect pattern (10x10 grid)
            let pattern: [[Int]] = [
                [0, 0, 1, 1, 0, 0, 1, 1, 0, 0],
                [0, 1, 2, 2, 1, 1, 2, 2, 1, 0],
                [1, 2, 3, 2, 2, 2, 2, 3, 2, 1],
                [1, 2, 2, 2, 2, 2, 2, 2, 2, 1],
                [0, 1, 2, 2, 2, 2, 2, 2, 1, 0],
                [0, 1, 2, 2, 2, 2, 2, 2, 1, 0],
                [1, 2, 2, 2, 2, 2, 2, 2, 2, 1],
                [1, 2, 2, 1, 2, 2, 1, 2, 2, 1],
                [0, 1, 1, 0, 1, 1, 0, 1, 1, 0],
                [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
            ]

            let colors: [Int: SKColor] = [
                0: .clear,
                1: darkColor,
                2: color,
                3: lightColor
            ]

            for (row, rowData) in pattern.enumerated() {
                for (col, colorIndex) in rowData.enumerated() {
                    if let pixelColor = colors[colorIndex], colorIndex != 0 {
                        ctx.setFillColor(pixelColor.cgColor)
                        let rect = CGRect(
                            x: CGFloat(col) * pixelSize,
                            y: CGFloat(row) * pixelSize,
                            width: pixelSize,
                            height: pixelSize
                        )
                        ctx.fill(rect)
                    }
                }
            }
        }

        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        textureCache[cacheKey] = texture
        return texture
    }

    // MARK: - Laser Projectile
    func createLaser(size: CGSize = CGSize(width: 8, height: 24), color: SKColor = GameColors.playerLaser) -> SKTexture {
        let cacheKey = "laser_\(size.width)x\(size.height)"
        if let cached = textureCache[cacheKey] { return cached }

        let renderer = UIGraphicsImageRenderer(size: size)

        let image = renderer.image { context in
            let ctx = context.cgContext

            // Gradient laser
            let coreColor = SKColor.white
            let outerColor = color

            // Outer glow
            ctx.setFillColor(outerColor.withAlphaComponent(0.5).cgColor)
            ctx.fill(CGRect(x: 0, y: 0, width: size.width, height: size.height))

            // Core
            ctx.setFillColor(coreColor.cgColor)
            ctx.fill(CGRect(x: size.width * 0.25, y: 2, width: size.width * 0.5, height: size.height - 4))

            // Tip
            ctx.setFillColor(outerColor.cgColor)
            ctx.fill(CGRect(x: size.width * 0.25, y: 0, width: size.width * 0.5, height: 2))
        }

        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        textureCache[cacheKey] = texture
        return texture
    }

    // MARK: - Star
    func createStar(size: CGFloat = 4, brightness: CGFloat = 1.0) -> SKTexture {
        let cacheKey = "star_\(size)_\(brightness)"
        if let cached = textureCache[cacheKey] { return cached }

        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))

        let image = renderer.image { context in
            let ctx = context.cgContext
            ctx.setFillColor(SKColor.white.withAlphaComponent(brightness).cgColor)
            ctx.fillEllipse(in: CGRect(x: 0, y: 0, width: size, height: size))
        }

        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        textureCache[cacheKey] = texture
        return texture
    }

    // MARK: - Explosion Frame
    func createExplosionFrame(size: CGSize, frameIndex: Int, totalFrames: Int) -> SKTexture {
        let cacheKey = "explosion_\(size.width)_\(frameIndex)"
        if let cached = textureCache[cacheKey] { return cached }

        let renderer = UIGraphicsImageRenderer(size: size)
        let progress = CGFloat(frameIndex) / CGFloat(totalFrames)

        let image = renderer.image { context in
            let ctx = context.cgContext

            let maxRadius = min(size.width, size.height) / 2
            let currentRadius = maxRadius * (0.3 + progress * 0.7)
            let alpha = 1.0 - progress

            // Outer ring
            let outerColor = SKColor(red: 1.0, green: 0.5, blue: 0.0, alpha: alpha * 0.5)
            ctx.setFillColor(outerColor.cgColor)
            ctx.fillEllipse(in: CGRect(
                x: size.width / 2 - currentRadius,
                y: size.height / 2 - currentRadius,
                width: currentRadius * 2,
                height: currentRadius * 2
            ))

            // Inner core
            let innerRadius = currentRadius * 0.6
            let innerColor = SKColor(red: 1.0, green: 0.9, blue: 0.3, alpha: alpha)
            ctx.setFillColor(innerColor.cgColor)
            ctx.fillEllipse(in: CGRect(
                x: size.width / 2 - innerRadius,
                y: size.height / 2 - innerRadius,
                width: innerRadius * 2,
                height: innerRadius * 2
            ))
        }

        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        textureCache[cacheKey] = texture
        return texture
    }

    // MARK: - Heart (Life Icon)
    func createHeart(size: CGSize = CGSize(width: 20, height: 20), filled: Bool = true) -> SKTexture {
        let cacheKey = "heart_\(size.width)_\(filled)"
        if let cached = textureCache[cacheKey] { return cached }

        let pixelSize: CGFloat = 4
        let renderer = UIGraphicsImageRenderer(size: size)

        let image = renderer.image { context in
            let ctx = context.cgContext

            let mainColor = filled ? SKColor.red : SKColor.gray
            let darkColor = mainColor.darker()

            // Heart pattern (5x5 grid)
            let pattern: [[Int]] = [
                [0, 1, 0, 1, 0],
                [1, 2, 1, 2, 1],
                [1, 2, 2, 2, 1],
                [0, 1, 2, 1, 0],
                [0, 0, 1, 0, 0],
            ]

            let colors: [Int: SKColor] = [
                0: .clear,
                1: darkColor,
                2: mainColor
            ]

            for (row, rowData) in pattern.enumerated() {
                for (col, colorIndex) in rowData.enumerated() {
                    if let color = colors[colorIndex], colorIndex != 0 {
                        ctx.setFillColor(color.cgColor)
                        let rect = CGRect(
                            x: CGFloat(col) * pixelSize,
                            y: CGFloat(row) * pixelSize,
                            width: pixelSize,
                            height: pixelSize
                        )
                        ctx.fill(rect)
                    }
                }
            }
        }

        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        textureCache[cacheKey] = texture
        return texture
    }

    // MARK: - Button Background
    func createButtonTexture(size: CGSize, color: SKColor, pressed: Bool = false) -> SKTexture {
        let cacheKey = "button_\(size.width)x\(size.height)_\(color.description)_\(pressed)"
        if let cached = textureCache[cacheKey] { return cached }

        let renderer = UIGraphicsImageRenderer(size: size)
        let borderWidth: CGFloat = 4

        let image = renderer.image { context in
            let ctx = context.cgContext

            let topColor = pressed ? color.darker() : color.lighter()
            let bottomColor = pressed ? color.lighter() : color.darker()

            // Border
            ctx.setFillColor(bottomColor.cgColor)
            ctx.fill(CGRect(x: 0, y: 0, width: size.width, height: size.height))

            // Top highlight
            ctx.setFillColor(topColor.cgColor)
            ctx.fill(CGRect(x: 0, y: 0, width: size.width - borderWidth, height: size.height - borderWidth))

            // Main body
            ctx.setFillColor(color.cgColor)
            ctx.fill(CGRect(
                x: borderWidth,
                y: borderWidth,
                width: size.width - borderWidth * 2,
                height: size.height - borderWidth * 2
            ))
        }

        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        textureCache[cacheKey] = texture
        return texture
    }

    // MARK: - Clear Cache
    func clearCache() {
        textureCache.removeAll()
    }
}

// MARK: - Platform-specific image renderer
#if os(iOS)
import UIKit
typealias ImageRenderer = UIGraphicsImageRenderer
#else
import AppKit

class UIGraphicsImageRenderer {
    let size: CGSize

    init(size: CGSize) {
        self.size = size
    }

    func image(actions: (UIGraphicsImageRendererContext) -> Void) -> NSImage {
        let image = NSImage(size: size)
        image.lockFocus()

        if let context = NSGraphicsContext.current?.cgContext {
            let rendererContext = UIGraphicsImageRendererContext(cgContext: context)
            actions(rendererContext)
        }

        image.unlockFocus()
        return image
    }
}

class UIGraphicsImageRendererContext {
    let cgContext: CGContext

    init(cgContext: CGContext) {
        self.cgContext = cgContext
    }
}
#endif

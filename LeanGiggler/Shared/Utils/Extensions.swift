import SpriteKit

// MARK: - CGPoint Extensions
extension CGPoint {
    func distance(to point: CGPoint) -> CGFloat {
        return sqrt(pow(x - point.x, 2) + pow(y - point.y, 2))
    }

    static func + (lhs: CGPoint, rhs: CGPoint) -> CGPoint {
        return CGPoint(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }

    static func - (lhs: CGPoint, rhs: CGPoint) -> CGPoint {
        return CGPoint(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }

    static func * (point: CGPoint, scalar: CGFloat) -> CGPoint {
        return CGPoint(x: point.x * scalar, y: point.y * scalar)
    }
}

// MARK: - CGSize Extensions
extension CGSize {
    static func * (size: CGSize, scalar: CGFloat) -> CGSize {
        return CGSize(width: size.width * scalar, height: size.height * scalar)
    }
}

// MARK: - SKNode Extensions
extension SKNode {
    func shake(duration: TimeInterval = 0.3, intensity: CGFloat = 5) {
        let shake = SKAction.sequence([
            SKAction.moveBy(x: intensity, y: 0, duration: 0.02),
            SKAction.moveBy(x: -intensity * 2, y: 0, duration: 0.02),
            SKAction.moveBy(x: intensity * 2, y: 0, duration: 0.02),
            SKAction.moveBy(x: -intensity, y: 0, duration: 0.02)
        ])
        let repeatShake = SKAction.repeat(shake, count: Int(duration / 0.08))
        run(repeatShake)
    }

    func pulse(scale: CGFloat = 1.2, duration: TimeInterval = 0.3) {
        let scaleUp = SKAction.scale(to: scale, duration: duration / 2)
        let scaleDown = SKAction.scale(to: 1.0, duration: duration / 2)
        scaleUp.timingMode = .easeOut
        scaleDown.timingMode = .easeIn
        run(SKAction.sequence([scaleUp, scaleDown]))
    }

    func fadeInOut(duration: TimeInterval = 1.0) {
        let fadeIn = SKAction.fadeIn(withDuration: duration / 2)
        let fadeOut = SKAction.fadeOut(withDuration: duration / 2)
        run(SKAction.sequence([fadeIn, fadeOut]))
    }
}

// MARK: - SKScene Extensions
extension SKScene {
    var sceneWidth: CGFloat { size.width }
    var sceneHeight: CGFloat { size.height }
    var sceneMidX: CGFloat { size.width / 2 }
    var sceneMidY: CGFloat { size.height / 2 }
}

// MARK: - Array Extensions
extension Array {
    func randomElement() -> Element? {
        guard !isEmpty else { return nil }
        return self[Int.random(in: 0..<count)]
    }

    mutating func shuffle() {
        for i in stride(from: count - 1, through: 1, by: -1) {
            let j = Int.random(in: 0...i)
            swapAt(i, j)
        }
    }

    func shuffled() -> [Element] {
        var copy = self
        copy.shuffle()
        return copy
    }
}

// MARK: - Int Extensions
extension Int {
    var formattedWithCommas: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}

// MARK: - TimeInterval Extensions
extension TimeInterval {
    var formattedTime: String {
        let minutes = Int(self) / 60
        let seconds = Int(self) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - SKColor Extensions
extension SKColor {
    static func interpolate(from: SKColor, to: SKColor, progress: CGFloat) -> SKColor {
        var fromRed: CGFloat = 0, fromGreen: CGFloat = 0, fromBlue: CGFloat = 0, fromAlpha: CGFloat = 0
        var toRed: CGFloat = 0, toGreen: CGFloat = 0, toBlue: CGFloat = 0, toAlpha: CGFloat = 0

        from.getRed(&fromRed, green: &fromGreen, blue: &fromBlue, alpha: &fromAlpha)
        to.getRed(&toRed, green: &toGreen, blue: &toBlue, alpha: &toAlpha)

        let red = fromRed + (toRed - fromRed) * progress
        let green = fromGreen + (toGreen - fromGreen) * progress
        let blue = fromBlue + (toBlue - fromBlue) * progress
        let alpha = fromAlpha + (toAlpha - fromAlpha) * progress

        return SKColor(red: red, green: green, blue: blue, alpha: alpha)
    }

    func darker(by percentage: CGFloat = 0.2) -> SKColor {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return SKColor(
            red: max(red - percentage, 0),
            green: max(green - percentage, 0),
            blue: max(blue - percentage, 0),
            alpha: alpha
        )
    }

    func lighter(by percentage: CGFloat = 0.2) -> SKColor {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return SKColor(
            red: min(red + percentage, 1),
            green: min(green + percentage, 1),
            blue: min(blue + percentage, 1),
            alpha: alpha
        )
    }
}

// MARK: - CGFloat Extensions
extension CGFloat {
    static func random(min: CGFloat, max: CGFloat) -> CGFloat {
        return CGFloat.random(in: min...max)
    }

    func clamped(to range: ClosedRange<CGFloat>) -> CGFloat {
        return Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}

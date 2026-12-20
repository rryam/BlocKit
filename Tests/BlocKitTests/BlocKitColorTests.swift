import SwiftUI
import Testing
@testable import BlocKit

#if os(macOS)
import AppKit
#elseif os(iOS) || os(visionOS)
import UIKit
#endif

@Suite("BlocKit Color")
struct BlocKitColorTests {
    struct RGBA {
        let r: Double
        let g: Double
        let b: Double
        let a: Double
    }

    private func rgba(of color: Color) throws -> RGBA {
        #if os(macOS)
        let converted = try #require(NSColor(color).usingColorSpace(.extendedSRGB))
        return RGBA(
            r: Double(converted.redComponent),
            g: Double(converted.greenComponent),
            b: Double(converted.blueComponent),
            a: Double(converted.alphaComponent)
        )
        #elseif os(iOS) || os(visionOS)
        return try rgba(of: UIColor(color))
        #endif
    }

    #if os(iOS) || os(visionOS)
    private func rgba(of color: UIColor) throws -> RGBA {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        let ok = color.getRed(&r, green: &g, blue: &b, alpha: &a)
        #expect(ok)
        return RGBA(r: Double(r), g: Double(g), b: Double(b), a: Double(a))
    }
    #endif

    #if os(macOS)
    private func rgba(of color: NSColor, appearance: NSAppearance? = nil) throws -> RGBA {
        var resolved: NSColor?
        if let appearance {
            appearance.performAsCurrentDrawingAppearance {
                resolved = color.usingColorSpace(.extendedSRGB)
            }
        } else {
            resolved = color.usingColorSpace(.extendedSRGB)
        }
        let converted = try #require(resolved)
        return RGBA(
            r: Double(converted.redComponent),
            g: Double(converted.greenComponent),
            b: Double(converted.blueComponent),
            a: Double(converted.alphaComponent)
        )
    }
    #endif

    private func expectClose(_ actual: Double, _ expected: Double, accuracy: Double = 1e-3) {
        #expect(abs(actual - expected) <= accuracy, "Expected \(expected) ± \(accuracy), got \(actual)")
    }

    struct RGBCase: Sendable {
        let red: Int
        let green: Int
        let blue: Int
    }

    struct HexCase: Sendable {
        let hex: Int
        let r: Int
        let g: Int
        let b: Int
    }

    @Test(
        "Color(red:green:blue:) converts 0–255 integers with alpha 1.0",
        arguments: [
            RGBCase(red: 0, green: 0, blue: 0),
            RGBCase(red: 255, green: 255, blue: 255),
            RGBCase(red: 128, green: 64, blue: 32),
        ]
    )
    func colorFromRGBIntegers(_ c: RGBCase) throws {
        let components = try rgba(of: Color(red: c.red, green: c.green, blue: c.blue))
        expectClose(components.r, Double(c.red) / 255.0)
        expectClose(components.g, Double(c.green) / 255.0)
        expectClose(components.b, Double(c.blue) / 255.0)
        expectClose(components.a, 1.0)
    }

    @Test(
        "Color(hex:) extracts RGB bytes and masks high bits",
        arguments: [
            HexCase(hex: 0x000000, r: 0x00, g: 0x00, b: 0x00),
            HexCase(hex: 0xFFFFFF, r: 0xFF, g: 0xFF, b: 0xFF),
            HexCase(hex: 0xFF0000, r: 0xFF, g: 0x00, b: 0x00),
            HexCase(hex: 0x00FF00, r: 0x00, g: 0xFF, b: 0x00),
            HexCase(hex: 0x0000FF, r: 0x00, g: 0x00, b: 0xFF),
            HexCase(hex: 0x123456, r: 0x12, g: 0x34, b: 0x56),
            HexCase(hex: 0xAB123456, r: 0x12, g: 0x34, b: 0x56),
        ]
    )
    func colorFromHex(_ c: HexCase) throws {
        let components = try rgba(of: Color(hex: c.hex))
        expectClose(components.r, Double(c.r) / 255.0)
        expectClose(components.g, Double(c.g) / 255.0)
        expectClose(components.b, Double(c.b) / 255.0)
        expectClose(components.a, 1.0)
    }

    #if os(iOS) || os(visionOS)
    @Test(
        "UIColor(red:green:blue:) converts 0–255 integers with alpha 1.0",
        arguments: [
            RGBCase(red: 0, green: 0, blue: 0),
            RGBCase(red: 255, green: 255, blue: 255),
            RGBCase(red: 128, green: 64, blue: 32),
        ]
    )
    func uiColorFromRGBIntegers(_ c: RGBCase) throws {
        let components = try rgba(of: UIColor(red: c.red, green: c.green, blue: c.blue))
        expectClose(components.r, Double(c.red) / 255.0)
        expectClose(components.g, Double(c.green) / 255.0)
        expectClose(components.b, Double(c.blue) / 255.0)
        expectClose(components.a, 1.0)
    }
    #endif

    #if os(macOS)
    @Test(
        "NSColor(red:green:blue:) converts 0–255 integers with alpha 1.0",
        arguments: [
            RGBCase(red: 0, green: 0, blue: 0),
            RGBCase(red: 255, green: 255, blue: 255),
            RGBCase(red: 128, green: 64, blue: 32),
        ]
    )
    func nsColorFromRGBIntegers(_ c: RGBCase) throws {
        let components = try rgba(of: NSColor(red: c.red, green: c.green, blue: c.blue))
        expectClose(components.r, Double(c.red) / 255.0)
        expectClose(components.g, Double(c.green) / 255.0)
        expectClose(components.b, Double(c.blue) / 255.0)
        expectClose(components.a, 1.0)
    }

    @Test("NSColor.dynamicColor resolves aqua vs darkAqua and vibrantDark")
    func nsColorDynamicAppearanceResolution() throws {
        let light = NSColor(red: 20, green: 100, blue: 220)
        let dark = NSColor(red: 210, green: 40, blue: 80)
        let dynamic = NSColor.dynamicColor(light: light, dark: dark)

        let aqua = try #require(NSAppearance(named: .aqua))
        let darkAqua = try #require(NSAppearance(named: .darkAqua))
        let vibrantDark = try #require(NSAppearance(named: .vibrantDark))

        let aquaRGBA = try rgba(of: dynamic, appearance: aqua)
        expectClose(aquaRGBA.r, 20.0 / 255.0)
        expectClose(aquaRGBA.g, 100.0 / 255.0)
        expectClose(aquaRGBA.b, 220.0 / 255.0)

        for darkAppearance in [darkAqua, vibrantDark] {
            let darkRGBA = try rgba(of: dynamic, appearance: darkAppearance)
            expectClose(darkRGBA.r, 210.0 / 255.0)
            expectClose(darkRGBA.g, 40.0 / 255.0)
            expectClose(darkRGBA.b, 80.0 / 255.0)
        }
    }
    #endif

    @Test("Color.prominence default 0.15 darkens in light mode and brightens in dark mode equally across RGB")
    func prominenceDefaultAdjustment() throws {
        let base = Color(red: 0.5, green: 0.4, blue: 0.6)

        let light = try rgba(of: base.prominence(scheme: .light))
        expectClose(light.r, 0.35)
        expectClose(light.g, 0.25)
        expectClose(light.b, 0.45)

        let dark = try rgba(of: base.prominence(scheme: .dark))
        expectClose(dark.r, 0.65)
        expectClose(dark.g, 0.55)
        expectClose(dark.b, 0.75)
    }

    @Test(
        "Color.prominence with value 0 is identity",
        arguments: [
            (ColorScheme.light, false),
            (ColorScheme.light, true),
            (ColorScheme.dark, false),
            (ColorScheme.dark, true),
        ]
    )
    func prominenceZeroIsIdentity(scheme: ColorScheme, reverse: Bool) throws {
        let base = Color(red: 0.3, green: 0.6, blue: 0.8)
        let result = try rgba(of: base.prominence(value: 0, scheme: scheme, reverse: reverse))
        expectClose(result.r, 0.3)
        expectClose(result.g, 0.6)
        expectClose(result.b, 0.8)
    }

    @Test("Color.prominence reverse: true is the exact opposite of reverse: false")
    func prominenceReverseIsExactOpposite() throws {
        let base = Color(red: 0.4, green: 0.5, blue: 0.6)
        let delta = 0.2

        for scheme in [ColorScheme.light, ColorScheme.dark] {
            let normal = try rgba(of: base.prominence(value: delta, scheme: scheme, reverse: false))
            let reversed = try rgba(of: base.prominence(value: delta, scheme: scheme, reverse: true))

            expectClose(normal.r + reversed.r, 0.8)
            expectClose(normal.g + reversed.g, 1.0)
            expectClose(normal.b + reversed.b, 1.2)
        }

        let lightReversed = try rgba(of: base.prominence(value: delta, scheme: .light, reverse: true))
        let darkNormal = try rgba(of: base.prominence(value: delta, scheme: .dark, reverse: false))
        expectClose(lightReversed.r, darkNormal.r)
        expectClose(lightReversed.g, darkNormal.g)
        expectClose(lightReversed.b, darkNormal.b)
    }

    @Test("Color.traitsBackground resolves to white in light mode and black in dark mode")
    func traitsBackgroundResolvesByAppearance() throws {
        #if os(macOS)
        let nsColor = NSColor(Color.traitsBackground)
        let light = try rgba(of: nsColor, appearance: try #require(NSAppearance(named: .aqua)))
        let dark = try rgba(of: nsColor, appearance: try #require(NSAppearance(named: .darkAqua)))
        #elseif os(iOS) || os(visionOS)
        let uiColor = UIColor(Color.traitsBackground)
        let light = try rgba(of: uiColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light)))
        let dark = try rgba(of: uiColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark)))
        #endif

        expectClose(light.r, 1.0)
        expectClose(light.g, 1.0)
        expectClose(light.b, 1.0)
        expectClose(light.a, 1.0)

        expectClose(dark.r, 0.0)
        expectClose(dark.g, 0.0)
        expectClose(dark.b, 0.0)
        expectClose(dark.a, 1.0)
    }

    @Test("Color.prominence handles grayscale colors without crashing and clamps RGB to 0...1")
    func prominenceGrayscaleAndClamping() throws {
        let whiteLight = try rgba(of: Color.white.prominence(scheme: .light))
        expectClose(whiteLight.r, 0.85)
        expectClose(whiteLight.g, 0.85)
        expectClose(whiteLight.b, 0.85)

        let whiteDark = try rgba(of: Color.white.prominence(scheme: .dark))
        expectClose(whiteDark.r, 1.0)
        expectClose(whiteDark.g, 1.0)
        expectClose(whiteDark.b, 1.0)

        let blackLight = try rgba(of: Color.black.prominence(scheme: .light))
        expectClose(blackLight.r, 0.0)
        expectClose(blackLight.g, 0.0)
        expectClose(blackLight.b, 0.0)

        let blackDark = try rgba(of: Color.black.prominence(scheme: .dark))
        expectClose(blackDark.r, 0.15)
        expectClose(blackDark.g, 0.15)
        expectClose(blackDark.b, 0.15)

        for scheme in [ColorScheme.light, ColorScheme.dark] {
            let gray = try rgba(of: Color.gray.prominence(scheme: scheme))
            #expect(gray.r >= 0.0 && gray.r <= 1.0)
            #expect(gray.g >= 0.0 && gray.g <= 1.0)
            #expect(gray.b >= 0.0 && gray.b <= 1.0)
        }
    }

    @Test("Color.ringBackground resolves to neutral light gray in light mode and dark slate in dark mode")
    func ringBackgroundResolvesByAppearance() throws {
        #if os(macOS)
        let nsColor = NSColor(Color.ringBackground)
        let light = try rgba(of: nsColor, appearance: try #require(NSAppearance(named: .aqua)))
        let dark = try rgba(of: nsColor, appearance: try #require(NSAppearance(named: .darkAqua)))
        #elseif os(iOS) || os(visionOS)
        let uiColor = UIColor(Color.ringBackground)
        let light = try rgba(of: uiColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light)))
        let dark = try rgba(of: uiColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark)))
        #endif

        expectClose(light.r, 200.0 / 255.0)
        expectClose(light.g, 200.0 / 255.0)
        expectClose(light.b, 200.0 / 255.0)
        expectClose(light.a, 1.0)

        expectClose(dark.r, 27.0 / 255.0)
        expectClose(dark.g, 27.0 / 255.0)
        expectClose(dark.b, 32.0 / 255.0)
        expectClose(dark.a, 1.0)
    }
}

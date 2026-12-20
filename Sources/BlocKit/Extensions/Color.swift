//
//  Color.swift
//  BlocKit
//
//  Created by Rudrank Riyam on 29/03/21.
//

import SwiftUI

public extension Color {
    init(red: Int, green: Int, blue: Int) {
        let red = Double(red) / 255
        let green = Double(green) / 255
        let blue = Double(blue) / 255
        
        self.init(red: red, green: green, blue: blue, opacity: 1.0)
    }
    
    init(hex: Int) {
        self.init(red: (hex >> 16) & 0xFF, green: (hex >> 8) & 0xFF, blue: hex & 0xFF)
    }
}

#if os(iOS) || os(visionOS)
public extension UIColor {
    convenience init(red: Int, green: Int, blue: Int) {
        let red = CGFloat(red) / 255
        let green = CGFloat(green) / 255
        let blue = CGFloat(blue) / 255
        
        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}
#endif

#if os(macOS)
public extension NSColor {
    convenience init(red: Int, green: Int, blue: Int) {
        let red = CGFloat(red) / 255
        let green = CGFloat(green) / 255
        let blue = CGFloat(blue) / 255
        
        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}

extension NSColor {
   public class func dynamicColor(light: NSColor, dark: NSColor) -> NSColor {
      if #available(OSX 10.15, *) {
         return NSColor(name: nil) {
            switch $0.name {
            case .darkAqua, .vibrantDark, .accessibilityHighContrastDarkAqua, .accessibilityHighContrastVibrantDark:
               return dark
            default:
               return light
            }
         }
      } else {
        return light
      }
   }
}
#endif

public extension Color {
    static var gradientGray: Color {
#if os(macOS)
        return Color(NSColor.black)
#else
        return Color(UIColor.systemGray5)
#endif
    }
    
    static var secondaryBackground: Color {
#if os(macOS)
        return Color(NSColor(red: 28/255, green: 28/255, blue: 30/255, alpha: 1.0))
#else
        return Color(UIColor.systemGray6)
#endif
    }
    
    /// If the app is in dark mode, returns black, otherwise white. Opposite of .primary Color.
    static var traitsBackground: Color {
#if os(macOS)
        Color(NSColor.dynamicColor(light: .white, dark: .black))
#else
        Color(UIColor { (traits) -> UIColor in
            return traits.userInterfaceStyle == .dark ? UIColor.black : UIColor.white
        })
#endif
    }
    
    static var ringBackground: Color {
#if os(macOS)
        let darkRingBackgroundColor = NSColor(red: 27, green: 27, blue: 32)
        let lightRingBackgroundColor = NSColor(red: 200, green: 200, blue: 200)
        
        return Color(NSColor.dynamicColor(light: lightRingBackgroundColor, dark: darkRingBackgroundColor))
#else
        let darkRingBackgroundColor = UIColor(red: 27, green: 27, blue: 32)
        let lightRingBackgroundColor = UIColor(red: 200, green: 200, blue: 200)
        
        return Color(UIColor { (traits) -> UIColor in
            return traits.userInterfaceStyle == .dark ? darkRingBackgroundColor : lightRingBackgroundColor
        })
#endif

    }
    
    static let stroke = Color.primary.opacity(0.1)
}

// Returns a darker shade of the given color in light mode, and light share in dark mode
public extension Color {
    func prominence(value: Double = 0.15, scheme: ColorScheme, reverse: Bool = false) -> Color {
        var prominenceValue = scheme == .light ? value : -value

        if reverse {
            prominenceValue = -prominenceValue
        }

        var red: CGFloat = 0.0
        var green: CGFloat = 0.0
        var blue: CGFloat = 0.0

        #if os(macOS)
        if let srgb = NSColor(self).usingColorSpace(.sRGB) {
            red = srgb.redComponent
            green = srgb.greenComponent
            blue = srgb.blueComponent
        } else if let components = NSColor(self).cgColor.components, !components.isEmpty {
            red = components[0]
            green = components.count >= 3 ? components[1] : components[0]
            blue = components.count >= 3 ? components[2] : components[0]
        }
        #else
        var alpha: CGFloat = 0.0
        let uiColor = UIColor(self)
        if !uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
            if let srgbSpace = CGColorSpace(name: CGColorSpace.sRGB),
               let converted = uiColor.cgColor.converted(to: srgbSpace, intent: .defaultIntent, options: nil),
               let components = converted.components, components.count >= 3 {
                red = components[0]
                green = components[1]
                blue = components[2]
            } else if let components = uiColor.cgColor.components, !components.isEmpty {
                red = components[0]
                green = components.count >= 3 ? components[1] : components[0]
                blue = components.count >= 3 ? components[2] : components[0]
            }
        }
        #endif

        let clampedRed = min(max(Double(red) - prominenceValue, 0.0), 1.0)
        let clampedGreen = min(max(Double(green) - prominenceValue, 0.0), 1.0)
        let clampedBlue = min(max(Double(blue) - prominenceValue, 0.0), 1.0)

        return Color(red: clampedRed, green: clampedGreen, blue: clampedBlue)
    }
}

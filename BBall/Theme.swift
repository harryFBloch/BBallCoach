//
//  Theme.swift
//  BBall
//
//  Created by harry bloch on 9/5/24.
//

import SwiftUI

struct Theme {
//    static let primary = Color(red: 1.0, green: 0.44, blue: 0.0) // Orange (#FF6F00)
//    static let secondary = Color(red: 0.05, green: 0.28, blue: 0.63) // Dark Blue (#0D47A1)
//    static let accent = Color(red: 0.80, green: 0.86, blue: 0.22) // Lime Green (#CDDC39)
//    static let background = Color(red: 1.0, green: 1.0, blue: 1.0) // White (#FFFFFF)
//    static let text = Color(red: 0.20, green: 0.20, blue: 0.20) // Dark Gray (#333333)

    
//    static let primary = Color(red: 0.0, green: 0.12, blue: 0.25) // Navy (#001F3F)
//    static let secondary = Color(red: 0.0, green: 0.66, blue: 0.95) // Light Blue (#00A8F3)
//    static let accent = Color(red: 1.0, green: 0.25, blue: 0.21) // Bright Red (#FF4136)
//    static let background = Color(red: 0.94, green: 0.94, blue: 0.94) // Light Gray (#F0F0F0)
//    static let text = Color(red: 0.05, green: 0.11, blue: 0.16) // Dark Blue (#0D1B2A)

  // Helper to convert hex to Color
    static func hex(_ hex: String) -> Color {
        var hexString = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Remove # if present
        if hexString.hasPrefix("#") {
            hexString.removeFirst()
        }
        
        let scanner = Scanner(string: hexString)
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)
        
        let r = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = Double(rgbValue & 0x0000FF) / 255.0
        
        return Color(red: r, green: g, blue: b)
    }
    
    // Helper to convert Color to hex string
    static func hexString(from color: Color) -> String {
        #if canImport(UIKit)
        let uiColor = UIColor(color)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        let r = Int(red * 255)
        let g = Int(green * 255)
        let b = Int(blue * 255)
        
        return String(format: "#%02X%02X%02X", r, g, b)
        #else
        return "#00FF00"  // Default to green if not UIKit
        #endif
    }

    // Helper to convert color string (hex or name) to Color object
    static func colorFromString(_ colorString: String) -> Color {
        // Check if it's a hex color
        if colorString.hasPrefix("#") {
            return hex(colorString)
        }
        
        // Otherwise treat as color name
        switch colorString.lowercased() {
        case "green": return .green
        case "yellow": return .yellow
        case "red": return .red
        case "blue": return .blue
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "cyan": return .cyan
        case "mint": return .mint
        case "teal": return .teal
        case "indigo": return .indigo
        case "brown": return .brown
        default: 
            // If it looks like hex without #, try adding it
            if colorString.count == 6 {
                return hex("#" + colorString)
            }
            return .green  // Default fallback
        }
    }
    
    // Deprecated: Use colorFromString instead
    static func colorFromName(_ name: String) -> Color {
        return colorFromString(name)
    }
    
    // Helper to get all available color options
    static func availableColors() -> [(name: String, color: Color)] {
        return [
            ("green", .green),
            ("yellow", .yellow),
            ("red", .red),
            ("blue", .blue),
            ("orange", .orange),
            ("purple", .purple),
            ("pink", .pink),
            ("cyan", .cyan),
            ("mint", .mint),
            ("teal", .teal),
            ("indigo", .indigo),
            ("brown", .brown)
        ]
    }
    
    static let primary = hex("DDEEDD")
    static let secondary = hex("7BC678") 
    static let accent = hex("FE7648")
    static let text = hex("292D34") 
    
    
    // static let primary = Color(red: 1.0, green: 0.92, blue: 0.23) // Bright Yellow (#FFEB3B)
    // static let secondary = Color(red: 0.13, green: 0.59, blue: 0.95) // Bright Blue (#2196F3)
    // static let accent = Color(red: 0.0, green: 0.90, blue: 0.46) // Neon Green (#00E676)
    // static let background = Color(red: 0.98, green: 0.98, blue: 0.98) // Off-White (#FAFAFA)
    // static let text = Color(red: 0.0, green: 0.0, blue: 0.0) // Black (#000000)


    
    static let gradient = LinearGradient(
        gradient: Gradient(colors: [primary, secondary]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static func applyTheme() {
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor(text)]
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor(text)]
        UITabBar.appearance().unselectedItemTintColor = UIColor(text.opacity(0.7))
    }
    
    struct VerticallyAlignedLabelStyle: LabelStyle {
        func makeBody(configuration: Configuration) -> some View {
            HStack(spacing: 8) {
                configuration.icon
                configuration.title
            }
        }
    }
}

extension View {
    func gradientThemedBackground() -> some View {
        self.background(Theme.gradient)
    }
    
    func themedBackground() -> some View {
        self.background(Theme.primary)
    }
    
    func themedForeground() -> some View {
        self.foregroundColor(Theme.text)
    }
    
    func themedButton() -> some View {
        self
            .padding()
            .background(Theme.accent)
            .foregroundColor(Theme.text)
            .fontWeight(.bold)
            .cornerRadius(10)
            .labelStyle(Theme.VerticallyAlignedLabelStyle())
    }
}

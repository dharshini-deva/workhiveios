//
//  color.swift
//  WorkHive
//
//  Created by SAIL on 24/01/26.
//
import SwiftUI

extension Color {
    // MARK: - WorkHive Theme Colors (White + Golden Yellow + Dark Black)
    static let whWhite = Color(hex: "#FFFFFF")
    static let whYellow = Color(hex: "#FDB913")
    static let whYellowHover = Color(hex: "#E0A30D")
    static let whYellowSoft = Color(hex: "#FDB913").opacity(0.14)
    static let whYellowBorder = Color(hex: "#FDB913").opacity(0.55)
    static let whText = Color(hex: "#222222")
    static let whTextMuted = Color(hex: "#4A4A4A")
    static let whBorder = Color(hex: "#E5E5E5")

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255

        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Reusable WorkHive Card & Surface Styles
extension View {
    func whCardStyle(cornerRadius: CGFloat = 14, highlighted: Bool = false) -> some View {
        self
            .background(Color.whWhite)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(highlighted ? Color.whYellow : Color.whYellowBorder, lineWidth: highlighted ? 1.5 : 1)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }

    func whInputStyle(cornerRadius: CGFloat = 12) -> some View {
        self
            .background(Color.whWhite)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.whYellowBorder, lineWidth: 1.2)
            )
    }

    func whHeaderStyle() -> some View {
        self
            .background(Color.whYellowSoft)
            .overlay(
                Rectangle()
                    .fill(Color.whYellow)
                    .frame(height: 1.5),
                alignment: .bottom
            )
    }

    func whHeadingAccentBar() -> some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(Color.whYellow)
            .frame(width: 4, height: 22)
    }
}

// MARK: - Reusable Button Styles
struct WHPrimaryButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 12

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .fontWeight(.bold)
            .foregroundColor(Color.whText)
            .background(configuration.isPressed ? Color.whYellowHover : Color.whYellow)
            .cornerRadius(cornerRadius)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct WHSecondaryButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 12

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .fontWeight(.semibold)
            .foregroundColor(Color.whText)
            .background(configuration.isPressed ? Color.whYellowSoft : Color.whWhite)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.whYellow, lineWidth: 1.5)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

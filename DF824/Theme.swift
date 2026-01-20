//
//  Theme.swift
//  DF824
//

import SwiftUI

// MARK: - Theme Colors
extension Color {
    static let primaryBackground = Color("PrimaryBackground")
    static let accentButton = Color("AccentButton")
    static let secondaryElements = Color("SecondaryElements")
    static let darkText = Color("DarkText")
}

// MARK: - Theme Styles
struct PrimaryButtonStyle: ButtonStyle {
    var backgroundColor: Color = .accentButton
    var foregroundColor: Color = .white
    var width: CGFloat? = nil
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundColor(foregroundColor)
            .frame(width: width, height: 56)
            .frame(maxWidth: width == nil ? .infinity : nil)
            .background(backgroundColor)
            .cornerRadius(16)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundColor(.darkText)
            .frame(height: 50)
            .frame(maxWidth: .infinity)
            .background(Color.secondaryElements.opacity(0.3))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.secondaryElements, lineWidth: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct GameCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

extension View {
    func gameCardStyle() -> some View {
        modifier(GameCardStyle())
    }
}


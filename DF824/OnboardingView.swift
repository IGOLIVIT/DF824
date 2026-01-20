//
//  OnboardingView.swift
//  DF824
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var gameManager: GameManager
    @State private var currentPage = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "shield.checkmark.fill",
            title: "Navigate Safely",
            description: "Master the art of decision-making as you navigate through challenging obstacles and hazards.",
            gradient: [Color.accentButton, Color.secondaryElements]
        ),
        OnboardingPage(
            icon: "brain.head.profile",
            title: "Think Fast",
            description: "Train your reflexes and timing with games designed to sharpen your response skills.",
            gradient: [Color.secondaryElements, Color.primaryBackground]
        ),
        OnboardingPage(
            icon: "map.fill",
            title: "Plan Your Path",
            description: "Strategize the safest routes and make smart choices to overcome every challenge.",
            gradient: [Color.primaryBackground, Color.accentButton]
        ),
        OnboardingPage(
            icon: "trophy.fill",
            title: "Earn Rewards",
            description: "Collect badges, trophies, and cards as you progress through exciting levels.",
            gradient: [Color.accentButton, Color.primaryBackground]
        )
    ]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Animated background
                AnimatedGradientBackground(colors: pages[currentPage].gradient)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Page content
                    TabView(selection: $currentPage) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            OnboardingPageView(
                                page: pages[index],
                                isActive: currentPage == index
                            )
                            .tag(index)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .frame(height: geometry.size.height * 0.7)
                    
                    // Page indicators
                    HStack(spacing: 12) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Circle()
                                .fill(currentPage == index ? Color.white : Color.white.opacity(0.4))
                                .frame(width: currentPage == index ? 12 : 8, height: currentPage == index ? 12 : 8)
                                .animation(.spring(response: 0.3), value: currentPage)
                        }
                    }
                    .padding(.bottom, 40)
                    
                    // Navigation buttons
                    VStack(spacing: 16) {
                        if currentPage == pages.count - 1 {
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    gameManager.completeOnboarding()
                                }
                            }) {
                                Text("Get Started")
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                                    .foregroundColor(.darkText)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color.white)
                                    .cornerRadius(16)
                            }
                            .transition(.scale.combined(with: .opacity))
                        } else {
                            Button(action: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    currentPage += 1
                                }
                            }) {
                                Text("Continue")
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                                    .foregroundColor(.darkText)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color.white)
                                    .cornerRadius(16)
                            }
                        }
                        
                        if currentPage < pages.count - 1 {
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    gameManager.completeOnboarding()
                                }
                            }) {
                                Text("Skip")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 50)
                }
            }
        }
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
    let gradient: [Color]
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let isActive: Bool
    @State private var iconScale: CGFloat = 0.5
    @State private var textOpacity: Double = 0
    @State private var iconRotation: Double = -30
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Animated icon container
            ZStack {
                // Decorative circles
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 200, height: 200)
                    .scaleEffect(isActive ? 1.0 : 0.8)
                
                Circle()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 150, height: 150)
                    .scaleEffect(isActive ? 1.0 : 0.8)
                
                Image(systemName: page.icon)
                    .font(.system(size: 80, weight: .medium))
                    .foregroundColor(.white)
                    .scaleEffect(iconScale)
                    .rotationEffect(.degrees(iconRotation))
            }
            .frame(height: 220)
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .opacity(textOpacity)
                
                Text(page.description)
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
                    .opacity(textOpacity)
            }
            
            Spacer()
        }
        .onChange(of: isActive) { newValue in
            if newValue {
                animateIn()
            } else {
                resetAnimation()
            }
        }
        .onAppear {
            if isActive {
                animateIn()
            }
        }
    }
    
    private func animateIn() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
            iconScale = 1.0
            iconRotation = 0
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
            textOpacity = 1.0
        }
    }
    
    private func resetAnimation() {
        iconScale = 0.5
        textOpacity = 0
        iconRotation = -30
    }
}

struct AnimatedGradientBackground: View {
    let colors: [Color]
    @State private var animate = false
    
    // Pre-calculated positions for decorative circles
    private let circleData: [(size: CGFloat, xOffset: CGFloat, yOffset: CGFloat)] = [
        (200, 0.1, 0.1),
        (150, 0.8, 0.2),
        (180, 0.2, 0.5),
        (120, 0.9, 0.6),
        (160, 0.5, 0.85)
    ]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: colors,
                    startPoint: animate ? .topLeading : .bottomLeading,
                    endPoint: animate ? .bottomTrailing : .topTrailing
                )
                
                // Decorative shapes with fixed positions
                ForEach(0..<circleData.count, id: \.self) { index in
                    let data = circleData[index]
                    Circle()
                        .fill(Color.white.opacity(0.05))
                        .frame(width: data.size)
                        .offset(
                            x: geometry.size.width * data.xOffset - geometry.size.width / 2,
                            y: geometry.size.height * data.yOffset - geometry.size.height / 2 + (animate ? 20 : -20)
                        )
                        .animation(
                            .easeInOut(duration: 3 + Double(index) * 0.5)
                            .repeatForever(autoreverses: true),
                            value: animate
                        )
                }
            }
        }
        .onAppear {
            animate = true
        }
    }
}

#Preview {
    OnboardingView(gameManager: GameManager.shared)
}

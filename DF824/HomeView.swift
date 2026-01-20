//
//  HomeView.swift
//  DF824
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var gameManager: GameManager
    @State private var showGamesHub = false
    @State private var showRewards = false
    @State private var showSettings = false
    @State private var animateBackground = false
    @State private var buttonsAppeared = false
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Main content
                        VStack(spacing: 32) {
                            Spacer()
                                .frame(height: max(geometry.size.height * 0.08, 40))
                            
                            // Hero illustration area
                            ZStack {
                                // Background decorative elements
                                IllustratedBackground()
                                    .frame(height: 280)
                                
                                // Central icon/mascot area
                                VStack(spacing: 16) {
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [Color.accentButton, Color.secondaryElements],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 120, height: 120)
                                            .shadow(color: Color.accentButton.opacity(0.4), radius: 20, x: 0, y: 10)
                                        
                                        Image(systemName: "gamecontroller.fill")
                                            .font(.system(size: 50, weight: .medium))
                                            .foregroundColor(.white)
                                    }
                                    .scaleEffect(animateBackground ? 1.0 : 0.9)
                                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animateBackground)
                                    
                                    Text("Ready to Play?")
                                        .font(.system(size: 28, weight: .bold, design: .rounded))
                                        .foregroundColor(.darkText)
                                    
                                    Text("Challenge yourself with exciting games")
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                        .foregroundColor(.darkText.opacity(0.7))
                                        .multilineTextAlignment(.center)
                                }
                            }
                            
                            // Stats preview
                            HStack(spacing: 16) {
                                StatCard(
                                    icon: "checkmark.circle.fill",
                                    value: "\(gameManager.totalLevelsCompleted())",
                                    label: "Completed",
                                    color: .green
                                )
                                
                                StatCard(
                                    icon: "star.fill",
                                    value: "\(gameManager.unlockedBadgesCount())",
                                    label: "Badges",
                                    color: .secondaryElements
                                )
                                
                                StatCard(
                                    icon: "trophy.fill",
                                    value: "\(gameManager.unlockedTrophiesCount())",
                                    label: "Trophies",
                                    color: .accentButton
                                )
                            }
                            .padding(.horizontal, 24)
                            .opacity(buttonsAppeared ? 1 : 0)
                            .offset(y: buttonsAppeared ? 0 : 20)
                            
                            Spacer()
                                .frame(height: 20)
                            
                            // Main action buttons
                            VStack(spacing: 16) {
                                // Play button (primary)
                                Button(action: {
                                    showGamesHub = true
                                }) {
                                    HStack(spacing: 12) {
                                        Image(systemName: "play.fill")
                                            .font(.system(size: 22, weight: .bold))
                                        Text("Play")
                                            .font(.system(size: 20, weight: .bold, design: .rounded))
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 64)
                                    .background(
                                        LinearGradient(
                                            colors: [Color.accentButton, Color.accentButton.opacity(0.8)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(20)
                                    .shadow(color: Color.accentButton.opacity(0.4), radius: 12, x: 0, y: 6)
                                }
                                .buttonStyle(ScaleButtonStyle())
                                .opacity(buttonsAppeared ? 1 : 0)
                                .offset(y: buttonsAppeared ? 0 : 30)
                                
                                HStack(spacing: 16) {
                                    // Rewards button
                                    Button(action: {
                                        showRewards = true
                                    }) {
                                        VStack(spacing: 8) {
                                            Image(systemName: "gift.fill")
                                                .font(.system(size: 24, weight: .medium))
                                            Text("Rewards")
                                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        }
                                        .foregroundColor(.darkText)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 80)
                                        .background(Color.secondaryElements.opacity(0.2))
                                        .cornerRadius(16)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color.secondaryElements, lineWidth: 2)
                                        )
                                    }
                                    .buttonStyle(ScaleButtonStyle())
                                    
                                    // Settings button
                                    Button(action: {
                                        showSettings = true
                                    }) {
                                        VStack(spacing: 8) {
                                            Image(systemName: "gearshape.fill")
                                                .font(.system(size: 24, weight: .medium))
                                            Text("Settings")
                                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        }
                                        .foregroundColor(.darkText)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 80)
                                        .background(Color.white.opacity(0.6))
                                        .cornerRadius(16)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color.darkText.opacity(0.2), lineWidth: 2)
                                        )
                                    }
                                    .buttonStyle(ScaleButtonStyle())
                                }
                                .opacity(buttonsAppeared ? 1 : 0)
                                .offset(y: buttonsAppeared ? 0 : 30)
                            }
                            .padding(.horizontal, 24)
                            
                            Spacer()
                                .frame(height: max(geometry.size.height * 0.05, 30))
                        }
                        .frame(minHeight: geometry.size.height)
                    }
                }
                .background(
                    ZStack {
                        Color.primaryBackground
                        
                        // Decorative background pattern
                        GeometryReader { geo in
                            ZStack {
                                ForEach(0..<8, id: \.self) { index in
                                    Circle()
                                        .fill(Color.secondaryElements.opacity(0.08))
                                        .frame(width: CGFloat(60 + index * 30))
                                        .offset(
                                            x: index % 2 == 0 ? -geo.size.width * 0.3 : geo.size.width * 0.4,
                                            y: CGFloat(index * 120) - 100
                                        )
                                }
                            }
                        }
                    }
                    .ignoresSafeArea()
                )
            }
            .navigationDestination(isPresented: $showGamesHub) {
                GamesHubView(gameManager: gameManager)
            }
            .navigationDestination(isPresented: $showRewards) {
                RewardsView(gameManager: gameManager)
            }
            .navigationDestination(isPresented: $showSettings) {
                SettingsView(gameManager: gameManager)
            }
        }
        .onAppear {
            animateBackground = true
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.3)) {
                buttonsAppeared = true
            }
        }
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.darkText)
            
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.darkText.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.7))
        .cornerRadius(16)
    }
}

struct IllustratedBackground: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            // Road/path illustration elements
            ForEach(0..<6, id: \.self) { index in
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.darkText.opacity(0.05))
                    .frame(width: 60, height: 8)
                    .offset(
                        x: CGFloat(index % 2 == 0 ? -80 : 80),
                        y: CGFloat(index * 30) - 60
                    )
                    .rotationEffect(.degrees(index % 2 == 0 ? -15 : 15))
            }
            
            // Floating decorative elements
            ForEach(0..<4, id: \.self) { index in
                Image(systemName: ["star.fill", "bolt.fill", "flag.fill", "mappin.circle.fill"][index])
                    .font(.system(size: 20))
                    .foregroundColor([Color.secondaryElements, .accentButton, .green, .blue][index].opacity(0.3))
                    .offset(
                        x: CGFloat([-120, 130, -100, 110][index]),
                        y: CGFloat([-80, -40, 60, 90][index]) + (animate ? 10 : -10)
                    )
                    .animation(
                        .easeInOut(duration: 2 + Double(index) * 0.3)
                        .repeatForever(autoreverses: true)
                        .delay(Double(index) * 0.2),
                        value: animate
                    )
            }
        }
        .onAppear {
            animate = true
        }
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    HomeView(gameManager: GameManager.shared)
}


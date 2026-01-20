//
//  ContentView.swift
//  DF824
//

import SwiftUI

struct ContentView: View {
    @StateObject private var gameManager = GameManager.shared
    @State private var isLoading = true
    @State private var loadingProgress: CGFloat = 0
    @State private var loadingTimer: Timer?
    
    var body: some View {
        ZStack {
            if isLoading {
                LoadingView(progress: loadingProgress)
            } else if !gameManager.hasSeenOnboarding {
                OnboardingView(gameManager: gameManager)
                    .transition(.opacity)
            } else {
                HomeView(gameManager: gameManager)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: isLoading)
        .animation(.easeInOut(duration: 0.3), value: gameManager.hasSeenOnboarding)
        .onAppear {
            startLoading()
        }
        .onDisappear {
            loadingTimer?.invalidate()
        }
    }
    
    private func startLoading() {
        loadingProgress = 0
        isLoading = true
        
        // Simulate loading with smooth progress
        loadingTimer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { timer in
            withAnimation(.easeOut(duration: 0.1)) {
                loadingProgress += 0.02
            }
            
            if loadingProgress >= 1.0 {
                timer.invalidate()
                loadingTimer = nil
                withAnimation(.easeInOut(duration: 0.5)) {
                    isLoading = false
                }
            }
        }
    }
}

struct LoadingView: View {
    let progress: CGFloat
    @State private var pulseAnimation = false
    @State private var rotationAnimation = false
    
    // Pre-calculated circle positions
    private let circlePositions: [(x: CGFloat, y: CGFloat, size: Int)] = [
        (-50, 100, 100),
        (200, 300, 150),
        (-80, 500, 200),
        (180, 150, 250),
        (50, 600, 300)
    ]
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color.primaryBackground, Color.secondaryElements.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Decorative circles
            GeometryReader { geometry in
                ForEach(0..<circlePositions.count, id: \.self) { index in
                    let pos = circlePositions[index]
                    Circle()
                        .fill(Color.accentButton.opacity(0.08))
                        .frame(width: CGFloat(pos.size))
                        .offset(x: pos.x, y: pos.y)
                }
            }
            
            VStack(spacing: 40) {
                Spacer()
                
                // Animated logo
                ZStack {
                    // Outer ring
                    Circle()
                        .stroke(Color.accentButton.opacity(0.2), lineWidth: 8)
                        .frame(width: 140, height: 140)
                    
                    // Progress ring
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            LinearGradient(
                                colors: [Color.accentButton, Color.secondaryElements],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(-90))
                    
                    // Inner circle
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.accentButton, Color.secondaryElements],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 100, height: 100)
                        .scaleEffect(pulseAnimation ? 1.05 : 0.95)
                        .shadow(color: Color.accentButton.opacity(0.4), radius: 20, x: 0, y: 10)
                    
                    // Icon
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: 40, weight: .medium))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(rotationAnimation ? 5 : -5))
                }
                
                // Loading text
                VStack(spacing: 12) {
                    Text("Loading")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.darkText)
                    
                    // Progress bar
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.darkText.opacity(0.1))
                            .frame(width: 200, height: 8)
                        
                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: [Color.accentButton, Color.secondaryElements],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: 200 * min(progress, 1.0), height: 8)
                    }
                    
                    Text("\(Int(min(progress, 1.0) * 100))%")
                        .font(.system(size: 14, weight: .medium, design: .monospaced))
                        .foregroundColor(.darkText.opacity(0.6))
                }
                
                Spacer()
                Spacer()
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                pulseAnimation = true
            }
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                rotationAnimation = true
            }
        }
    }
}

#Preview {
    ContentView()
}

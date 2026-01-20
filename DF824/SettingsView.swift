//
//  SettingsView.swift
//  DF824
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var gameManager: GameManager
    @Environment(\.dismiss) private var dismiss
    @State private var showResetConfirmation = false
    @State private var appeared = false
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    Text("Statistics")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.darkText)
                        .padding(.top, 20)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : -20)
                    
                    // Main stats cards
                    VStack(spacing: 16) {
                        // Levels completed
                        StatisticsCard(
                            icon: "checkmark.circle.fill",
                            iconColor: .green,
                            title: "Levels Completed",
                            value: "\(gameManager.totalLevelsCompleted())",
                            subtitle: "across all games"
                        )
                        
                        // Badges earned
                        StatisticsCard(
                            icon: "star.circle.fill",
                            iconColor: .secondaryElements,
                            title: "Badges Earned",
                            value: "\(gameManager.unlockedBadgesCount())/\(Badge.allBadges.count)",
                            subtitle: "collectible achievements"
                        )
                        
                        // Trophies earned
                        StatisticsCard(
                            icon: "trophy.fill",
                            iconColor: .orange,
                            title: "Trophies Earned",
                            value: "\(gameManager.unlockedTrophiesCount())/\(Trophy.allTrophies.count)",
                            subtitle: "mastery awards"
                        )
                        
                        // Cards collected
                        StatisticsCard(
                            icon: "rectangle.on.rectangle.fill",
                            iconColor: .purple,
                            title: "Cards Collected",
                            value: "\(gameManager.unlockedCardsCount())/\(CollectibleCard.allCards.count)",
                            subtitle: "unique cards"
                        )
                        
                        // Total play time
                        StatisticsCard(
                            icon: "clock.fill",
                            iconColor: .blue,
                            title: "Total Play Time",
                            value: gameManager.formattedPlayTime(),
                            subtitle: "time invested"
                        )
                    }
                    .padding(.horizontal, 20)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    
                    // Game-specific stats
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Progress by Game")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.darkText)
                            .padding(.horizontal, 20)
                        
                        ForEach(GameType.allCases, id: \.self) { game in
                            GameProgressCard(game: game, gameManager: gameManager)
                        }
                        .padding(.horizontal, 20)
                    }
                    .opacity(appeared ? 1 : 0)
                    
                    Spacer()
                        .frame(height: 20)
                    
                    // Reset button
                    Button(action: {
                        showResetConfirmation = true
                    }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Reset Progress")
                        }
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.accentButton)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color.accentButton.opacity(0.1))
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.accentButton.opacity(0.3), lineWidth: 2)
                        )
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding(.horizontal, 20)
                    .opacity(appeared ? 1 : 0)
                    
                    Spacer()
                        .frame(height: 30)
                }
                .frame(minHeight: geometry.size.height)
            }
            .background(
                ZStack {
                    Color.primaryBackground
                    
                    // Decorative elements
                    GeometryReader { geo in
                        VStack {
                            Spacer()
                            HStack {
                                Circle()
                                    .fill(Color.blue.opacity(0.08))
                                    .frame(width: 180, height: 180)
                                    .offset(x: -60, y: 60)
                                Spacer()
                            }
                        }
                        
                        VStack {
                            HStack {
                                Spacer()
                                Circle()
                                    .fill(Color.green.opacity(0.08))
                                    .frame(width: 150, height: 150)
                                    .offset(x: 50, y: -20)
                            }
                            Spacer()
                        }
                    }
                }
                .ignoresSafeArea()
            )
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Back")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .foregroundColor(.darkText)
                }
            }
        }
        .alert("Reset Progress", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                withAnimation {
                    gameManager.resetProgress()
                }
            }
        } message: {
            Text("Are you sure you want to reset all progress? This will delete all completed levels, badges, trophies, and cards. This action cannot be undone.")
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                appeared = true
            }
        }
    }
}

struct StatisticsCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 56, height: 56)
                
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(iconColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.darkText.opacity(0.6))
                
                Text(value)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.darkText)
            }
            
            Spacer()
            
            Text(subtitle)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.darkText.opacity(0.4))
                .multilineTextAlignment(.trailing)
        }
        .padding(16)
        .background(Color.white.opacity(0.8))
        .cornerRadius(18)
    }
}

struct GameProgressCard: View {
    let game: GameType
    @ObservedObject var gameManager: GameManager
    
    var totalCompleted: Int {
        Difficulty.allCases.reduce(0) { $0 + gameManager.levelsCompleted(for: game, difficulty: $1) }
    }
    
    var totalLevels: Int {
        Difficulty.allCases.reduce(0) { $0 + $1.levelCount }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(
                                colors: [Color.accentButton, Color.secondaryElements],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: game.icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(game.rawValue)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.darkText)
                    
                    Text("\(totalCompleted)/\(totalLevels) levels")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.darkText.opacity(0.6))
                }
                
                Spacer()
                
                // Progress ring
                ZStack {
                    Circle()
                        .stroke(Color.darkText.opacity(0.1), lineWidth: 4)
                        .frame(width: 44, height: 44)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(totalCompleted) / CGFloat(totalLevels))
                        .stroke(
                            LinearGradient(
                                colors: [Color.green, Color.green.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 4, lineCap: .round)
                        )
                        .frame(width: 44, height: 44)
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(Int((Double(totalCompleted) / Double(totalLevels)) * 100))%")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(.darkText)
                }
            }
            
            // Difficulty breakdown
            HStack(spacing: 8) {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    let completed = gameManager.levelsCompleted(for: game, difficulty: difficulty)
                    let total = difficulty.levelCount
                    
                    VStack(spacing: 4) {
                        Text(difficulty.rawValue)
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundColor(difficulty.color)
                        
                        Text("\(completed)/\(total)")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.darkText.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(difficulty.color.opacity(0.1))
                    .cornerRadius(10)
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.8))
        .cornerRadius(20)
    }
}

#Preview {
    NavigationStack {
        SettingsView(gameManager: GameManager.shared)
    }
}


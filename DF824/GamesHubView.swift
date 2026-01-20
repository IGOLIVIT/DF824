//
//  GamesHubView.swift
//  DF824
//

import SwiftUI

struct GamesHubView: View {
    @ObservedObject var gameManager: GameManager
    @Environment(\.dismiss) private var dismiss
    @State private var cardsAppeared = false
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header area with spacing
                    Spacer()
                        .frame(height: 20)
                    
                    Text("Choose Your Challenge")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.darkText)
                        .opacity(cardsAppeared ? 1 : 0)
                        .offset(y: cardsAppeared ? 0 : -20)
                    
                    Text("Select a game and test your skills")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.darkText.opacity(0.7))
                        .opacity(cardsAppeared ? 1 : 0)
                    
                    // Game cards
                    VStack(spacing: 20) {
                        ForEach(Array(GameType.allCases.enumerated()), id: \.element) { index, game in
                            GameCard(game: game, gameManager: gameManager)
                                .opacity(cardsAppeared ? 1 : 0)
                                .offset(y: cardsAppeared ? 0 : 30)
                                .animation(
                                    .spring(response: 0.6, dampingFraction: 0.8)
                                    .delay(Double(index) * 0.15),
                                    value: cardsAppeared
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                        .frame(height: 30)
                }
                .frame(minHeight: geometry.size.height)
            }
            .background(
                ZStack {
                    Color.primaryBackground
                    
                    // Decorative elements
                    VStack {
                        Spacer()
                        HStack {
                            Circle()
                                .fill(Color.secondaryElements.opacity(0.1))
                                .frame(width: 200, height: 200)
                                .offset(x: -100, y: 50)
                            Spacer()
                        }
                    }
                    
                    VStack {
                        HStack {
                            Spacer()
                            Circle()
                                .fill(Color.accentButton.opacity(0.08))
                                .frame(width: 150, height: 150)
                                .offset(x: 50, y: -30)
                        }
                        Spacer()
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
        .onAppear {
            withAnimation {
                cardsAppeared = true
            }
        }
    }
}

struct GameCard: View {
    let game: GameType
    @ObservedObject var gameManager: GameManager
    @State private var selectedDifficulty: Difficulty = .easy
    @State private var showLevelSelect = false
    @State private var isExpanded = false
    
    var completedCount: Int {
        gameManager.levelsCompleted(for: game, difficulty: selectedDifficulty)
    }
    
    var totalCount: Int {
        selectedDifficulty.levelCount
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Card header
            HStack(spacing: 16) {
                // Game icon
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [Color.accentButton, Color.secondaryElements],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: game.icon)
                        .font(.system(size: 26, weight: .medium))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(game.rawValue)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.darkText)
                    
                    Text(game.description)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.darkText.opacity(0.6))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
                
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isExpanded.toggle()
                    }
                }) {
                    Image(systemName: isExpanded ? "chevron.up.circle.fill" : "chevron.down.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.secondaryElements)
                }
            }
            .padding(20)
            
            if isExpanded {
                VStack(spacing: 16) {
                    // Difficulty selector
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Select Difficulty")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.darkText.opacity(0.6))
                        
                        HStack(spacing: 12) {
                            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                                DifficultyButton(
                                    difficulty: difficulty,
                                    isSelected: selectedDifficulty == difficulty,
                                    action: {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            selectedDifficulty = difficulty
                                        }
                                    }
                                )
                            }
                        }
                    }
                    
                    // Progress indicator
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Progress")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(.darkText.opacity(0.6))
                            
                            Spacer()
                            
                            Text("\(completedCount)/\(totalCount) Levels")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(.darkText)
                        }
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.darkText.opacity(0.1))
                                    .frame(height: 10)
                                
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(selectedDifficulty.color)
                                    .frame(width: geometry.size.width * CGFloat(completedCount) / CGFloat(totalCount), height: 10)
                            }
                        }
                        .frame(height: 10)
                    }
                    
                    // Play button
                    Button(action: {
                        showLevelSelect = true
                    }) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("Select Level")
                        }
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(selectedDifficulty.color)
                        .cornerRadius(14)
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.08), radius: 15, x: 0, y: 8)
        .navigationDestination(isPresented: $showLevelSelect) {
            LevelSelectView(game: game, difficulty: selectedDifficulty, gameManager: gameManager)
        }
    }
}

struct DifficultyButton: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(difficulty.rawValue)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(isSelected ? .white : difficulty.color)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(isSelected ? difficulty.color : difficulty.color.opacity(0.15))
                .cornerRadius(12)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct LevelSelectView: View {
    let game: GameType
    let difficulty: Difficulty
    @ObservedObject var gameManager: GameManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedLevel: Int? = nil
    @State private var showGame = false
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    Spacer()
                        .frame(height: 20)
                    
                    // Game info header
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(difficulty.color.opacity(0.2))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: game.icon)
                                .font(.system(size: 36, weight: .medium))
                                .foregroundColor(difficulty.color)
                        }
                        
                        Text(game.rawValue)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.darkText)
                        
                        Text(difficulty.rawValue)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 8)
                            .background(difficulty.color)
                            .cornerRadius(20)
                    }
                    
                    // Level grid
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(1...difficulty.levelCount, id: \.self) { level in
                            LevelButton(
                                level: level,
                                isCompleted: gameManager.isLevelCompleted(game: game, difficulty: difficulty, level: level),
                                color: difficulty.color,
                                action: {
                                    selectedLevel = level
                                    showGame = true
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer()
                        .frame(height: 30)
                }
                .frame(minHeight: geometry.size.height)
            }
            .background(
                ZStack {
                    Color.primaryBackground
                    
                    // Pattern
                    GeometryReader { geo in
                        ForEach(0..<6, id: \.self) { index in
                            RoundedRectangle(cornerRadius: 4)
                                .fill(difficulty.color.opacity(0.05))
                                .frame(width: 40, height: 6)
                                .rotationEffect(.degrees(index % 2 == 0 ? 45 : -45))
                                .offset(
                                    x: CGFloat(index % 3) * (geo.size.width / 3) + 20,
                                    y: CGFloat(index / 3) * 200 + 100
                                )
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
        .navigationDestination(isPresented: $showGame) {
            GameContainerView(game: game, difficulty: difficulty, level: selectedLevel ?? 1, gameManager: gameManager)
        }
    }
}

struct LevelButton: View {
    let level: Int
    let isCompleted: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(isCompleted ? color : Color.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
                
                if isCompleted {
                    VStack(spacing: 2) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.white)
                        Text("\(level)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                } else {
                    Text("\(level)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(color)
                }
            }
            .frame(height: 70)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct GameContainerView: View {
    let game: GameType
    let difficulty: Difficulty
    let level: Int
    @ObservedObject var gameManager: GameManager
    
    var body: some View {
        Group {
            switch game {
            case .safeDash:
                SafeDashGameView(difficulty: difficulty, level: level, gameManager: gameManager)
            case .routePlanner:
                RoutePlannerGameView(difficulty: difficulty, level: level, gameManager: gameManager)
            case .reactionTrial:
                ReactionTrialGameView(difficulty: difficulty, level: level, gameManager: gameManager)
            }
        }
    }
}

#Preview {
    NavigationStack {
        GamesHubView(gameManager: GameManager.shared)
    }
}


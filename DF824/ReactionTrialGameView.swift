//
//  ReactionTrialGameView.swift
//  DF824
//

import SwiftUI

struct ReactionTrialGameView: View {
    let difficulty: Difficulty
    let level: Int
    @ObservedObject var gameManager: GameManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var targets: [ReactionTarget] = []
    @State private var score: Int = 0
    @State private var misses: Int = 0
    @State private var isPlaying = false
    @State private var gameOver = false
    @State private var levelComplete = false
    @State private var countdown: Int = 3
    @State private var showCountdown = true
    @State private var startTime: Date?
    @State private var elapsedTime: TimeInterval = 0
    @State private var timeRemaining: TimeInterval = 0
    @State private var gameTimer: Timer?
    @State private var targetTimer: Timer?
    @State private var countdownTimer: Timer?
    @State private var showTapFeedback: CGPoint? = nil
    @State private var gameAreaSize: CGSize = .zero
    
    let targetScore: Int
    let maxMisses: Int
    let gameDuration: TimeInterval
    let targetLifetime: TimeInterval
    let spawnInterval: TimeInterval
    let maxTargets: Int
    
    init(difficulty: Difficulty, level: Int, gameManager: GameManager) {
        self.difficulty = difficulty
        self.level = level
        self.gameManager = gameManager
        
        switch difficulty {
        case .easy:
            targetScore = 10 + level * 2
            maxMisses = 5
            gameDuration = 30
            targetLifetime = max(1.0, 2.0 - Double(level - 1) * 0.1)
            spawnInterval = max(0.5, 1.0 - Double(level - 1) * 0.05)
            maxTargets = 2
        case .normal:
            targetScore = 15 + level * 2
            maxMisses = 4
            gameDuration = 25
            targetLifetime = max(0.8, 1.5 - Double(level - 1) * 0.08)
            spawnInterval = max(0.4, 0.8 - Double(level - 1) * 0.04)
            maxTargets = 3
        case .hard:
            targetScore = 20 + level * 3
            maxMisses = 3
            gameDuration = 20
            targetLifetime = max(0.6, 1.2 - Double(level - 1) * 0.06)
            spawnInterval = max(0.3, 0.6 - Double(level - 1) * 0.03)
            maxTargets = 4
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.primaryBackground, Color.secondaryElements.opacity(0.3)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                // Decorative pattern
                ReactionPatternBackground()
                    .opacity(0.2)
                
                VStack(spacing: 0) {
                    // Header
                    ReactionHeader(
                        score: score,
                        targetScore: targetScore,
                        misses: misses,
                        maxMisses: maxMisses,
                        timeRemaining: timeRemaining,
                        difficulty: difficulty,
                        level: level,
                        onQuit: quitGame
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // Game area
                    GeometryReader { gameGeometry in
                        ZStack {
                            // Tap area background
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color.white.opacity(0.3))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 20)
                            
                            // Targets
                            ForEach(targets) { target in
                                TargetView(
                                    target: target,
                                    color: difficulty.color,
                                    onTap: {
                                        tapTarget(target)
                                    }
                                )
                                .position(target.position)
                            }
                            
                            // Tap feedback
                            if let feedbackPosition = showTapFeedback {
                                TapFeedbackView()
                                    .position(feedbackPosition)
                            }
                        }
                        .onAppear {
                            gameAreaSize = gameGeometry.size
                        }
                        .onChange(of: gameGeometry.size) { newSize in
                            gameAreaSize = newSize
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                
                // Countdown overlay
                if showCountdown {
                    CountdownOverlay(count: countdown)
                }
                
                // Game over overlay
                if gameOver {
                    GameOverOverlay(
                        title: misses >= maxMisses ? "Too Many Misses!" : "Time's Up!",
                        subtitle: "Score: \(score)/\(targetScore)",
                        primaryAction: restartGame,
                        primaryLabel: "Try Again",
                        secondaryAction: quitGame,
                        secondaryLabel: "Quit",
                        color: .accentButton
                    )
                }
                
                // Level complete overlay
                if levelComplete {
                    GameOverOverlay(
                        title: "Great Reflexes!",
                        subtitle: "Score: \(score) • Misses: \(misses)",
                        primaryAction: quitGame,
                        primaryLabel: "Continue",
                        secondaryAction: restartGame,
                        secondaryLabel: "Play Again",
                        color: .green
                    )
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            startCountdown()
        }
        .onDisappear {
            stopAllTimers()
        }
    }
    
    private func startCountdown() {
        showCountdown = true
        countdown = 3
        gameOver = false
        levelComplete = false
        
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { t in
            if countdown > 1 {
                countdown -= 1
            } else {
                t.invalidate()
                countdownTimer = nil
                showCountdown = false
                startGame()
            }
        }
    }
    
    private func startGame() {
        isPlaying = true
        startTime = Date()
        timeRemaining = gameDuration
        targets = []
        score = 0
        misses = 0
        elapsedTime = 0
        
        // Main game timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            updateGame()
        }
        
        // Target spawner - spawn first target after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if isPlaying {
                spawnTarget()
            }
        }
        
        targetTimer = Timer.scheduledTimer(withTimeInterval: max(0.3, spawnInterval), repeats: true) { _ in
            spawnTarget()
        }
    }
    
    private func updateGame() {
        guard isPlaying else { return }
        
        elapsedTime = Date().timeIntervalSince(startTime ?? Date())
        timeRemaining = max(0, gameDuration - elapsedTime)
        
        // Remove expired targets and count misses
        var expiredCount = 0
        targets.removeAll { target in
            if Date().timeIntervalSince(target.spawnTime) > targetLifetime {
                expiredCount += 1
                return true
            }
            return false
        }
        
        misses += expiredCount
        
        // Check lose condition
        if misses >= maxMisses {
            loseGame()
            return
        }
        
        // Check time
        if timeRemaining <= 0 {
            if score >= targetScore {
                winGame()
            } else {
                loseGame()
            }
        }
    }
    
    private func spawnTarget() {
        guard isPlaying && targets.count < maxTargets else { return }
        
        // Calculate safe spawn area using game area size
        let padding: CGFloat = 60
        let minX = padding
        let maxX = max(minX + 100, gameAreaSize.width - padding)
        let minY: CGFloat = padding
        let maxY = max(minY + 100, gameAreaSize.height - padding)
        
        guard maxX > minX && maxY > minY else { return }
        
        let position = CGPoint(
            x: CGFloat.random(in: minX...maxX),
            y: CGFloat.random(in: minY...maxY)
        )
        
        let target = ReactionTarget(
            position: position,
            spawnTime: Date(),
            type: TargetType.allCases.randomElement() ?? .circle
        )
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            targets.append(target)
        }
    }
    
    private func tapTarget(_ target: ReactionTarget) {
        guard isPlaying else { return }
        
        if let index = targets.firstIndex(where: { $0.id == target.id }) {
            // Show feedback
            showTapFeedback = target.position
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showTapFeedback = nil
            }
            
            // Remove target and score
            _ = withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                targets.remove(at: index)
            }
            
            score += 1
            
            // Check win condition
            if score >= targetScore {
                winGame()
            }
        }
    }
    
    private func winGame() {
        isPlaying = false
        stopAllTimers()
        levelComplete = true
        gameManager.completeLevel(game: .reactionTrial, difficulty: difficulty, level: level, time: elapsedTime)
        gameManager.addPlayTime(elapsedTime)
    }
    
    private func loseGame() {
        isPlaying = false
        stopAllTimers()
        gameOver = true
        gameManager.incrementAttempts(game: .reactionTrial, difficulty: difficulty, level: level)
        gameManager.addPlayTime(elapsedTime)
    }
    
    private func restartGame() {
        stopAllTimers()
        gameOver = false
        levelComplete = false
        elapsedTime = 0
        timeRemaining = gameDuration
        targets = []
        score = 0
        misses = 0
        startCountdown()
    }
    
    private func quitGame() {
        stopAllTimers()
        dismiss()
    }
    
    private func stopAllTimers() {
        isPlaying = false
        gameTimer?.invalidate()
        gameTimer = nil
        targetTimer?.invalidate()
        targetTimer = nil
        countdownTimer?.invalidate()
        countdownTimer = nil
    }
}

struct ReactionTarget: Identifiable {
    let id = UUID()
    let position: CGPoint
    let spawnTime: Date
    let type: TargetType
}

enum TargetType: CaseIterable {
    case circle
    case star
    case diamond
    
    var icon: String {
        switch self {
        case .circle: return "circle.fill"
        case .star: return "star.fill"
        case .diamond: return "diamond.fill"
        }
    }
}

struct TargetView: View {
    let target: ReactionTarget
    let color: Color
    let onTap: () -> Void
    
    @State private var scale: CGFloat = 0.3
    @State private var pulse = false
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Outer glow
                Circle()
                    .fill(color.opacity(0.3))
                    .frame(width: 80, height: 80)
                    .scaleEffect(pulse ? 1.2 : 1.0)
                
                // Main target
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.5), lineWidth: 3)
                    )
                    .shadow(color: color.opacity(0.6), radius: 10, x: 0, y: 5)
                
                // Icon
                Image(systemName: target.type.icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
            .scaleEffect(scale)
        }
        .buttonStyle(PlainButtonStyle())
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                scale = 1.0
            }
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

struct TapFeedbackView: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 1
    
    var body: some View {
        Circle()
            .stroke(Color.green, lineWidth: 4)
            .frame(width: 80, height: 80)
            .scaleEffect(scale)
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeOut(duration: 0.3)) {
                    scale = 1.5
                    opacity = 0
                }
            }
    }
}

struct ReactionHeader: View {
    let score: Int
    let targetScore: Int
    let misses: Int
    let maxMisses: Int
    let timeRemaining: TimeInterval
    let difficulty: Difficulty
    let level: Int
    let onQuit: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onQuit) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.darkText.opacity(0.5))
            }
            
            Spacer()
            
            // Score
            VStack(spacing: 4) {
                Text("Level \(level)")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(.darkText.opacity(0.6))
                
                HStack(spacing: 8) {
                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 16))
                        .foregroundColor(difficulty.color)
                    
                    Text("\(score)")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(difficulty.color)
                    
                    Text("/\(targetScore)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.darkText.opacity(0.5))
                }
            }
            
            Spacer()
            
            // Lives and timer
            VStack(alignment: .trailing, spacing: 6) {
                // Timer
                HStack(spacing: 4) {
                    Image(systemName: "clock.fill")
                        .font(.system(size: 14))
                        .foregroundColor(timeRemaining < 5 ? .accentButton : .darkText.opacity(0.6))
                    
                    Text(String(format: "%.1f", timeRemaining))
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(timeRemaining < 5 ? .accentButton : .darkText)
                }
                
                // Misses (hearts)
                HStack(spacing: 3) {
                    ForEach(0..<maxMisses, id: \.self) { index in
                        Image(systemName: index < (maxMisses - misses) ? "heart.fill" : "heart")
                            .font(.system(size: 14))
                            .foregroundColor(index < (maxMisses - misses) ? .accentButton : .darkText.opacity(0.3))
                    }
                }
            }
        }
    }
}

struct ReactionPatternBackground: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(0..<12, id: \.self) { index in
                    Circle()
                        .stroke(Color.secondaryElements.opacity(0.1), lineWidth: 2)
                        .frame(width: CGFloat(50 + index * 40))
                        .offset(
                            x: CGFloat(index % 2 == 0 ? -50 : 50),
                            y: CGFloat(index * 80) - 200
                        )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

#Preview {
    ReactionTrialGameView(difficulty: .easy, level: 1, gameManager: GameManager.shared)
}

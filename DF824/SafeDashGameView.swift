//
//  SafeDashGameView.swift
//  DF824
//

import SwiftUI

struct SafeDashGameView: View {
    let difficulty: Difficulty
    let level: Int
    @ObservedObject var gameManager: GameManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var playerLane: Int = 1
    @State private var obstacles: [Obstacle] = []
    @State private var score: Int = 0
    @State private var isPlaying = false
    @State private var gameOver = false
    @State private var levelComplete = false
    @State private var countdown: Int = 3
    @State private var showCountdown = true
    @State private var startTime: Date?
    @State private var elapsedTime: TimeInterval = 0
    @State private var gameTimer: Timer?
    @State private var obstacleTimer: Timer?
    @State private var countdownTimer: Timer?
    
    let laneCount = 3
    let targetScore: Int
    let obstacleSpeed: Double
    let spawnInterval: Double
    
    init(difficulty: Difficulty, level: Int, gameManager: GameManager) {
        self.difficulty = difficulty
        self.level = level
        self.gameManager = gameManager
        
        // Configure difficulty and level parameters
        let baseScore: Int
        let baseSpeed: Double
        let baseInterval: Double
        
        switch difficulty {
        case .easy:
            baseScore = 8
            baseSpeed = 2.5
            baseInterval = 1.2
        case .normal:
            baseScore = 12
            baseSpeed = 2.0
            baseInterval = 0.9
        case .hard:
            baseScore = 16
            baseSpeed = 1.5
            baseInterval = 0.7
        }
        
        self.targetScore = baseScore + (level - 1) * 2
        self.obstacleSpeed = max(0.8, baseSpeed - Double(level - 1) * 0.08)
        self.spawnInterval = max(0.4, baseInterval - Double(level - 1) * 0.05)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.primaryBackground, Color.primaryBackground.opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                // Road pattern background
                RoadPatternView()
                    .opacity(0.3)
                
                VStack(spacing: 0) {
                    // Header
                    GameHeader(
                        score: score,
                        targetScore: targetScore,
                        elapsedTime: elapsedTime,
                        difficulty: difficulty,
                        level: level,
                        onQuit: quitGame
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    Spacer()
                    
                    // Game area
                    ZStack {
                        // Lane dividers
                        HStack(spacing: 0) {
                            ForEach(0..<laneCount, id: \.self) { lane in
                                Rectangle()
                                    .fill(lane == playerLane ? difficulty.color.opacity(0.15) : Color.clear)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .frame(height: geometry.size.height * 0.55)
                        .background(Color.darkText.opacity(0.05))
                        .cornerRadius(20)
                        .padding(.horizontal, 20)
                        
                        // Obstacles
                        ForEach(obstacles) { obstacle in
                            ObstacleView(obstacle: obstacle, laneWidth: (geometry.size.width - 40) / CGFloat(laneCount))
                                .position(
                                    x: 20 + ((geometry.size.width - 40) / CGFloat(laneCount)) * (CGFloat(obstacle.lane) + 0.5),
                                    y: geometry.size.height * 0.15 + obstacle.position * (geometry.size.height * 0.55)
                                )
                        }
                        
                        // Player
                        PlayerView(color: difficulty.color)
                            .position(
                                x: 20 + ((geometry.size.width - 40) / CGFloat(laneCount)) * (CGFloat(playerLane) + 0.5),
                                y: geometry.size.height * 0.6
                            )
                    }
                    
                    Spacer()
                    
                    // Controls
                    HStack(spacing: 20) {
                        ControlButton(direction: .left, color: difficulty.color) {
                            movePlayer(direction: -1)
                        }
                        .disabled(!isPlaying)
                        .opacity(isPlaying ? 1.0 : 0.5)
                        
                        ControlButton(direction: .right, color: difficulty.color) {
                            movePlayer(direction: 1)
                        }
                        .disabled(!isPlaying)
                        .opacity(isPlaying ? 1.0 : 0.5)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)
                }
                
                // Countdown overlay
                if showCountdown {
                    CountdownOverlay(count: countdown)
                }
                
                // Game over overlay
                if gameOver {
                    GameOverOverlay(
                        title: "Game Over",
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
                        title: "Level Complete!",
                        subtitle: "Time: \(String(format: "%.1f", elapsedTime))s",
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
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdown > 1 {
                countdown -= 1
            } else {
                timer.invalidate()
                countdownTimer = nil
                showCountdown = false
                startGame()
            }
        }
    }
    
    private func startGame() {
        isPlaying = true
        startTime = Date()
        obstacles = []
        score = 0
        playerLane = 1
        elapsedTime = 0
        
        // Game timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            updateGame()
        }
        
        // Obstacle spawner
        obstacleTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { _ in
            spawnObstacle()
        }
    }
    
    private func updateGame() {
        guard isPlaying else { return }
        
        elapsedTime = Date().timeIntervalSince(startTime ?? Date())
        
        // Move obstacles
        var indicesToRemove: [Int] = []
        var scoredThisFrame = 0
        
        for i in obstacles.indices {
            obstacles[i].position += 0.008 / obstacleSpeed
            
            // Check for passed obstacles (scoring)
            if obstacles[i].position > 0.85 && !obstacles[i].passed {
                obstacles[i].passed = true
                scoredThisFrame += 1
            }
            
            // Mark for removal
            if obstacles[i].position > 1.1 {
                indicesToRemove.append(i)
            }
            
            // Check collisions
            if obstacles[i].lane == playerLane && obstacles[i].position > 0.7 && obstacles[i].position < 0.9 {
                loseGame()
                return
            }
        }
        
        // Update score
        score += scoredThisFrame
        
        // Check win condition
        if score >= targetScore {
            winGame()
            return
        }
        
        // Remove off-screen obstacles (in reverse order)
        for index in indicesToRemove.reversed() {
            if index < obstacles.count {
                obstacles.remove(at: index)
            }
        }
    }
    
    private func spawnObstacle() {
        guard isPlaying else { return }
        
        let lane = Int.random(in: 0..<laneCount)
        let obstacle = Obstacle(lane: lane, position: -0.1, passed: false)
        obstacles.append(obstacle)
    }
    
    private func movePlayer(direction: Int) {
        guard isPlaying else { return }
        
        let newLane = playerLane + direction
        if newLane >= 0 && newLane < laneCount {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                playerLane = newLane
            }
        }
    }
    
    private func winGame() {
        isPlaying = false
        stopAllTimers()
        levelComplete = true
        gameManager.completeLevel(game: .safeDash, difficulty: difficulty, level: level, time: elapsedTime)
        gameManager.addPlayTime(elapsedTime)
    }
    
    private func loseGame() {
        isPlaying = false
        stopAllTimers()
        gameOver = true
        gameManager.incrementAttempts(game: .safeDash, difficulty: difficulty, level: level)
        gameManager.addPlayTime(elapsedTime)
    }
    
    private func restartGame() {
        stopAllTimers()
        gameOver = false
        levelComplete = false
        obstacles = []
        score = 0
        elapsedTime = 0
        playerLane = 1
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
        obstacleTimer?.invalidate()
        obstacleTimer = nil
        countdownTimer?.invalidate()
        countdownTimer = nil
    }
}

struct Obstacle: Identifiable {
    let id = UUID()
    var lane: Int
    var position: CGFloat
    var passed: Bool
}

struct ObstacleView: View {
    let obstacle: Obstacle
    let laneWidth: CGFloat
    
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(
                LinearGradient(
                    colors: [Color.accentButton, Color.accentButton.opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: laneWidth * 0.6, height: 50)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
            )
            .shadow(color: Color.accentButton.opacity(0.5), radius: 8, x: 0, y: 4)
    }
}

struct PlayerView: View {
    let color: Color
    @State private var pulse = false
    
    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.3))
                .frame(width: 70, height: 70)
                .scaleEffect(pulse ? 1.1 : 1.0)
            
            Circle()
                .fill(
                    LinearGradient(
                        colors: [color, color.opacity(0.8)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 50, height: 50)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 3)
                )
                .shadow(color: color.opacity(0.6), radius: 10, x: 0, y: 5)
            
            Image(systemName: "figure.run")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

enum ControlDirection {
    case left, right
}

struct ControlButton: View {
    let direction: ControlDirection
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: direction == .left ? "chevron.left" : "chevron.right")
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 80, height: 80)
                .background(
                    LinearGradient(
                        colors: [color, color.opacity(0.7)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(20)
                .shadow(color: color.opacity(0.5), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct RoadPatternView: View {
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 30) {
                ForEach(0..<15, id: \.self) { _ in
                    HStack(spacing: 20) {
                        ForEach(0..<5, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.darkText.opacity(0.1))
                                .frame(width: 40, height: 6)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct GameHeader: View {
    let score: Int
    let targetScore: Int
    let elapsedTime: TimeInterval
    let difficulty: Difficulty
    let level: Int
    let onQuit: () -> Void
    
    var body: some View {
        HStack {
            // Quit button
            Button(action: onQuit) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.darkText.opacity(0.5))
            }
            
            Spacer()
            
            // Score and level info
            VStack(spacing: 4) {
                Text("Level \(level)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.darkText.opacity(0.6))
                
                HStack(spacing: 8) {
                    Text("\(score)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(difficulty.color)
                    
                    Text("/")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.darkText.opacity(0.4))
                    
                    Text("\(targetScore)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.darkText.opacity(0.6))
                }
            }
            
            Spacer()
            
            // Timer
            VStack(alignment: .trailing, spacing: 2) {
                Text(String(format: "%.1fs", elapsedTime))
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundColor(.darkText)
                
                Text(difficulty.rawValue)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(difficulty.color)
            }
        }
    }
}

struct CountdownOverlay: View {
    let count: Int
    @State private var scale: CGFloat = 0.5
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            Text("\(count)")
                .font(.system(size: 120, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .scaleEffect(scale)
                .onChange(of: count) { _ in
                    scale = 0.5
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                        scale = 1.0
                    }
                }
                .onAppear {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                        scale = 1.0
                    }
                }
        }
    }
}

struct GameOverOverlay: View {
    let title: String
    let subtitle: String
    let primaryAction: () -> Void
    let primaryLabel: String
    let secondaryAction: () -> Void
    let secondaryLabel: String
    let color: Color
    
    @State private var appeared = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    Text(title)
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.system(size: 20, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                }
                
                VStack(spacing: 12) {
                    Button(action: primaryAction) {
                        Text(primaryLabel)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(width: 200, height: 56)
                            .background(color)
                            .cornerRadius(16)
                    }
                    .buttonStyle(ScaleButtonStyle())
                    
                    Button(action: secondaryAction) {
                        Text(secondaryLabel)
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
            }
            .scaleEffect(appeared ? 1 : 0.8)
            .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                appeared = true
            }
        }
    }
}

#Preview {
    SafeDashGameView(difficulty: .easy, level: 1, gameManager: GameManager.shared)
}

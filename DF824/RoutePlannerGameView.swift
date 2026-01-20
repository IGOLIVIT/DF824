//
//  RoutePlannerGameView.swift
//  DF824
//

import SwiftUI

struct RoutePlannerGameView: View {
    let difficulty: Difficulty
    let level: Int
    @ObservedObject var gameManager: GameManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var gridInitialized: Bool = false
    @State private var grid: [[CellType]] = []
    @State private var playerPosition: GridPosition = GridPosition(row: 0, col: 0)
    @State private var path: [GridPosition] = []
    @State private var movesLeft: Int = 0
    @State private var isPlaying = false
    @State private var gameOver = false
    @State private var levelComplete = false
    @State private var countdown: Int = 3
    @State private var showCountdown = true
    @State private var startTime: Date?
    @State private var elapsedTime: TimeInterval = 0
    @State private var gameTimer: Timer?
    @State private var countdownTimer: Timer?
    @State private var showError = false
    
    let gridSize: Int
    let totalMoves: Int
    let hazardCount: Int
    
    init(difficulty: Difficulty, level: Int, gameManager: GameManager) {
        self.difficulty = difficulty
        self.level = level
        self.gameManager = gameManager
        
        switch difficulty {
        case .easy:
            gridSize = 4
            totalMoves = 10 + level
            hazardCount = 2 + level / 3
        case .normal:
            gridSize = 5
            totalMoves = 12 + level
            hazardCount = 4 + level / 2
        case .hard:
            gridSize = 6
            totalMoves = 14 + level
            hazardCount = 5 + level / 2
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.primaryBackground, Color.primaryBackground.opacity(0.85)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                // Decorative pattern
                GridPatternBackground()
                    .opacity(0.2)
                
                VStack(spacing: 20) {
                    // Header
                    RoutePlannerHeader(
                        movesLeft: movesLeft,
                        totalMoves: totalMoves,
                        elapsedTime: elapsedTime,
                        difficulty: difficulty,
                        level: level,
                        onQuit: quitGame
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    Spacer()
                    
                    // Grid
                    if gridInitialized {
                        VStack(spacing: 4) {
                            ForEach(0..<gridSize, id: \.self) { row in
                                HStack(spacing: 4) {
                                    ForEach(0..<gridSize, id: \.self) { col in
                                        let position = GridPosition(row: row, col: col)
                                        GridCellView(
                                            cellType: getCellType(at: position),
                                            isPlayer: playerPosition == position,
                                            isPath: path.contains(position),
                                            isStart: position == GridPosition(row: 0, col: 0),
                                            isGoal: position == GridPosition(row: gridSize - 1, col: gridSize - 1),
                                            isAdjacent: isAdjacent(position) && isPlaying,
                                            color: difficulty.color,
                                            size: min((geometry.size.width - 60) / CGFloat(gridSize), 70)
                                        ) {
                                            moveToCell(position)
                                        }
                                        .disabled(!isPlaying || !isAdjacent(position))
                                    }
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.5))
                        .cornerRadius(24)
                        .padding(.horizontal, 20)
                    }
                    
                    // Instructions
                    VStack(spacing: 8) {
                        Text("Navigate to the goal")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.darkText)
                        
                        Text("Avoid hazards • Reach the flag")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.darkText.opacity(0.6))
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 24)
                    .background(Color.white.opacity(0.7))
                    .cornerRadius(16)
                    
                    Spacer()
                    
                    // Restart button
                    Button(action: restartGame) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Restart Level")
                        }
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.darkText)
                        .frame(height: 50)
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.6))
                        .cornerRadius(14)
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding(.horizontal, 40)
                    .padding(.bottom, 30)
                }
                
                // Countdown overlay
                if showCountdown {
                    CountdownOverlay(count: countdown)
                }
                
                // Error feedback
                if showError {
                    ErrorFlashOverlay()
                }
                
                // Game over overlay
                if gameOver {
                    GameOverOverlay(
                        title: "Out of Moves",
                        subtitle: "Try planning a better route",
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
                        title: "Path Found!",
                        subtitle: "Moves left: \(movesLeft)",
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
            generateLevel()
            startCountdown()
        }
        .onDisappear {
            stopAllTimers()
        }
    }
    
    private func generateLevel() {
        // Initialize empty grid
        grid = Array(repeating: Array(repeating: .empty, count: gridSize), count: gridSize)
        
        // Set start and goal
        grid[0][0] = .start
        grid[gridSize - 1][gridSize - 1] = .goal
        
        // Add hazards avoiding start and goal areas
        var hazardsPlaced = 0
        var attempts = 0
        let maxAttempts = 100
        
        // Use seeded random for level consistency
        var rng = SeededRandomNumberGenerator(seed: UInt64(level * 1000 + difficulty.hashValue))
        
        while hazardsPlaced < hazardCount && attempts < maxAttempts {
            let row = Int.random(in: 0..<gridSize, using: &rng)
            let col = Int.random(in: 0..<gridSize, using: &rng)
            
            // Don't place hazards on start, goal, or adjacent to start
            let isStartArea = (row == 0 && col == 0) || (row == 0 && col == 1) || (row == 1 && col == 0)
            let isGoalArea = (row == gridSize - 1 && col == gridSize - 1) || 
                             (row == gridSize - 1 && col == gridSize - 2) || 
                             (row == gridSize - 2 && col == gridSize - 1)
            
            if !isStartArea && !isGoalArea && grid[row][col] == .empty {
                grid[row][col] = .hazard
                hazardsPlaced += 1
            }
            attempts += 1
        }
        
        // Reset player
        playerPosition = GridPosition(row: 0, col: 0)
        path = [playerPosition]
        movesLeft = totalMoves
        gridInitialized = true
    }
    
    private func getCellType(at position: GridPosition) -> CellType {
        guard position.row >= 0 && position.row < gridSize &&
              position.col >= 0 && position.col < gridSize &&
              grid.count > position.row &&
              grid[position.row].count > position.col else {
            return .empty
        }
        return grid[position.row][position.col]
    }
    
    private func isAdjacent(_ position: GridPosition) -> Bool {
        let rowDiff = abs(position.row - playerPosition.row)
        let colDiff = abs(position.col - playerPosition.col)
        return (rowDiff == 1 && colDiff == 0) || (rowDiff == 0 && colDiff == 1)
    }
    
    private func moveToCell(_ position: GridPosition) {
        guard isPlaying && isAdjacent(position) && movesLeft > 0 else { return }
        
        let cellType = getCellType(at: position)
        
        if cellType == .hazard {
            // Show error and lose game
            showError = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showError = false
                loseGame()
            }
            return
        }
        
        // Move player
        withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
            playerPosition = position
            path.append(position)
            movesLeft -= 1
        }
        
        // Check win
        if position.row == gridSize - 1 && position.col == gridSize - 1 {
            winGame()
            return
        }
        
        // Check if out of moves
        if movesLeft <= 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                loseGame()
            }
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
        elapsedTime = 0
        
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            elapsedTime = Date().timeIntervalSince(startTime ?? Date())
        }
    }
    
    private func winGame() {
        isPlaying = false
        stopAllTimers()
        levelComplete = true
        gameManager.completeLevel(game: .routePlanner, difficulty: difficulty, level: level, time: elapsedTime)
        gameManager.addPlayTime(elapsedTime)
    }
    
    private func loseGame() {
        isPlaying = false
        stopAllTimers()
        gameOver = true
        gameManager.incrementAttempts(game: .routePlanner, difficulty: difficulty, level: level)
        gameManager.addPlayTime(elapsedTime)
    }
    
    private func restartGame() {
        stopAllTimers()
        gameOver = false
        levelComplete = false
        elapsedTime = 0
        gridInitialized = false
        generateLevel()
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
        countdownTimer?.invalidate()
        countdownTimer = nil
    }
}

struct GridPosition: Equatable, Hashable {
    let row: Int
    let col: Int
}

enum CellType {
    case empty
    case start
    case goal
    case hazard
}

struct GridCellView: View {
    let cellType: CellType
    let isPlayer: Bool
    let isPath: Bool
    let isStart: Bool
    let isGoal: Bool
    let isAdjacent: Bool
    let color: Color
    let size: CGFloat
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                // Base cell
                RoundedRectangle(cornerRadius: 10)
                    .fill(cellBackground)
                    .frame(width: size, height: size)
                
                // Path indicator
                if isPath && !isPlayer {
                    Circle()
                        .fill(color.opacity(0.4))
                        .frame(width: size * 0.3, height: size * 0.3)
                }
                
                // Cell content
                if isGoal && !isPlayer {
                    Image(systemName: "flag.fill")
                        .font(.system(size: size * 0.4, weight: .medium))
                        .foregroundColor(.green)
                } else if cellType == .hazard {
                    Image(systemName: "xmark.octagon.fill")
                        .font(.system(size: size * 0.45, weight: .medium))
                        .foregroundColor(.accentButton)
                }
                
                // Player
                if isPlayer {
                    ZStack {
                        Circle()
                            .fill(color)
                            .frame(width: size * 0.6, height: size * 0.6)
                        
                        Image(systemName: "person.fill")
                            .font(.system(size: size * 0.3, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                // Adjacent highlight
                if isAdjacent && !isPlayer && cellType != .hazard {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(color, lineWidth: 3)
                        .frame(width: size, height: size)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    var cellBackground: Color {
        if isStart {
            return Color.green.opacity(0.2)
        } else if isGoal {
            return Color.green.opacity(0.15)
        } else if cellType == .hazard {
            return Color.accentButton.opacity(0.15)
        } else if isPath {
            return color.opacity(0.1)
        } else {
            return Color.white
        }
    }
}

struct RoutePlannerHeader: View {
    let movesLeft: Int
    let totalMoves: Int
    let elapsedTime: TimeInterval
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
            
            VStack(spacing: 4) {
                Text("Level \(level)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.darkText.opacity(0.6))
                
                HStack(spacing: 8) {
                    Image(systemName: "figure.walk")
                        .font(.system(size: 16))
                        .foregroundColor(difficulty.color)
                    
                    Text("\(movesLeft)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(movesLeft <= 3 ? .accentButton : difficulty.color)
                    
                    Text("moves")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.darkText.opacity(0.5))
                }
            }
            
            Spacer()
            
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

struct GridPatternBackground: View {
    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                let gridSpacing: CGFloat = 30
                
                for x in stride(from: 0, to: size.width, by: gridSpacing) {
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                    context.stroke(path, with: .color(.darkText.opacity(0.1)), lineWidth: 1)
                }
                
                for y in stride(from: 0, to: size.height, by: gridSpacing) {
                    var path = Path()
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                    context.stroke(path, with: .color(.darkText.opacity(0.1)), lineWidth: 1)
                }
            }
        }
    }
}

struct ErrorFlashOverlay: View {
    @State private var opacity: Double = 0.5
    
    var body: some View {
        Color.red
            .opacity(opacity)
            .ignoresSafeArea()
            .onAppear {
                withAnimation(.easeOut(duration: 0.3)) {
                    opacity = 0
                }
            }
    }
}

struct SeededRandomNumberGenerator: RandomNumberGenerator {
    var state: UInt64
    
    init(seed: UInt64) {
        state = seed == 0 ? 1 : seed
    }
    
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

#Preview {
    RoutePlannerGameView(difficulty: .easy, level: 1, gameManager: GameManager.shared)
}

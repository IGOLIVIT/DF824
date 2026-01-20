//
//  GameManager.swift
//  DF824
//

import SwiftUI
import Combine

// MARK: - Enums
enum Difficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var color: Color {
        switch self {
        case .easy: return .green
        case .normal: return .secondaryElements
        case .hard: return .accentButton
        }
    }
    
    var levelCount: Int { 8 }
}

enum GameType: String, CaseIterable, Codable {
    case safeDash = "Safe Dash"
    case routePlanner = "Route Planner"
    case reactionTrial = "Reaction Trial"
    
    var icon: String {
        switch self {
        case .safeDash: return "figure.run"
        case .routePlanner: return "map"
        case .reactionTrial: return "bolt.fill"
        }
    }
    
    var description: String {
        switch self {
        case .safeDash: return "Navigate through dynamic lanes while avoiding obstacles. Time your moves perfectly!"
        case .routePlanner: return "Plan the safest route through hazards with limited moves. Think before you act!"
        case .reactionTrial: return "Test your reflexes by tapping targets under time pressure. Stay sharp!"
        }
    }
}

// MARK: - Models
struct Badge: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let game: GameType?
    let difficulty: Difficulty?
    var isUnlocked: Bool
    
    static let allBadges: [Badge] = [
        // Safe Dash Badges
        Badge(id: "sd_easy_complete", name: "Road Runner", description: "Complete all Easy levels in Safe Dash", icon: "figure.run.circle.fill", game: .safeDash, difficulty: .easy, isUnlocked: false),
        Badge(id: "sd_normal_complete", name: "Sprint Master", description: "Complete all Normal levels in Safe Dash", icon: "figure.run.circle.fill", game: .safeDash, difficulty: .normal, isUnlocked: false),
        Badge(id: "sd_hard_complete", name: "Speed Demon", description: "Complete all Hard levels in Safe Dash", icon: "flame.circle.fill", game: .safeDash, difficulty: .hard, isUnlocked: false),
        
        // Route Planner Badges
        Badge(id: "rp_easy_complete", name: "Pathfinder", description: "Complete all Easy levels in Route Planner", icon: "map.circle.fill", game: .routePlanner, difficulty: .easy, isUnlocked: false),
        Badge(id: "rp_normal_complete", name: "Navigator", description: "Complete all Normal levels in Route Planner", icon: "location.circle.fill", game: .routePlanner, difficulty: .normal, isUnlocked: false),
        Badge(id: "rp_hard_complete", name: "Master Strategist", description: "Complete all Hard levels in Route Planner", icon: "star.circle.fill", game: .routePlanner, difficulty: .hard, isUnlocked: false),
        
        // Reaction Trial Badges
        Badge(id: "rt_easy_complete", name: "Quick Tapper", description: "Complete all Easy levels in Reaction Trial", icon: "hand.tap.fill", game: .reactionTrial, difficulty: .easy, isUnlocked: false),
        Badge(id: "rt_normal_complete", name: "Lightning Reflexes", description: "Complete all Normal levels in Reaction Trial", icon: "bolt.circle.fill", game: .reactionTrial, difficulty: .normal, isUnlocked: false),
        Badge(id: "rt_hard_complete", name: "Reflex Legend", description: "Complete all Hard levels in Reaction Trial", icon: "bolt.shield.fill", game: .reactionTrial, difficulty: .hard, isUnlocked: false),
        
        // General Badges
        Badge(id: "first_win", name: "First Victory", description: "Complete your first level", icon: "trophy.fill", game: nil, difficulty: nil, isUnlocked: false),
        Badge(id: "ten_levels", name: "Getting Started", description: "Complete 10 levels total", icon: "10.circle.fill", game: nil, difficulty: nil, isUnlocked: false),
        Badge(id: "fifty_levels", name: "Dedicated Player", description: "Complete 50 levels total", icon: "50.circle.fill", game: nil, difficulty: nil, isUnlocked: false),
        Badge(id: "all_easy", name: "Easy Street", description: "Complete all Easy levels", icon: "checkmark.seal.fill", game: nil, difficulty: .easy, isUnlocked: false),
        Badge(id: "all_normal", name: "Normal Hero", description: "Complete all Normal levels", icon: "medal.fill", game: nil, difficulty: .normal, isUnlocked: false),
        Badge(id: "all_hard", name: "Ultimate Champion", description: "Complete all Hard levels", icon: "crown.fill", game: nil, difficulty: .hard, isUnlocked: false),
    ]
}

struct Trophy: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let description: String
    var isUnlocked: Bool
    
    static let allTrophies: [Trophy] = [
        Trophy(id: "safe_dash_master", name: "Safe Dash Master", description: "Complete all Safe Dash levels on all difficulties", isUnlocked: false),
        Trophy(id: "route_planner_master", name: "Route Planner Master", description: "Complete all Route Planner levels on all difficulties", isUnlocked: false),
        Trophy(id: "reaction_trial_master", name: "Reaction Trial Master", description: "Complete all Reaction Trial levels on all difficulties", isUnlocked: false),
        Trophy(id: "grand_master", name: "Grand Master", description: "Complete every level in every game", isUnlocked: false),
    ]
}

struct CollectibleCard: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let description: String
    let rarity: String
    let colors: [String]
    var isUnlocked: Bool
    
    static let allCards: [CollectibleCard] = [
        CollectibleCard(id: "card_swift", name: "Swift Runner", description: "Speed is your ally", rarity: "Common", colors: ["#F4C430", "#F77F00"], isUnlocked: false),
        CollectibleCard(id: "card_planner", name: "The Strategist", description: "Think three steps ahead", rarity: "Common", colors: ["#2196F3", "#00BCD4"], isUnlocked: false),
        CollectibleCard(id: "card_reflex", name: "Lightning Hand", description: "React before you think", rarity: "Common", colors: ["#9C27B0", "#E91E63"], isUnlocked: false),
        CollectibleCard(id: "card_survivor", name: "The Survivor", description: "Adapt and overcome", rarity: "Rare", colors: ["#4CAF50", "#8BC34A"], isUnlocked: false),
        CollectibleCard(id: "card_path", name: "Pathmaker", description: "Every journey starts with a step", rarity: "Rare", colors: ["#FF5722", "#FF9800"], isUnlocked: false),
        CollectibleCard(id: "card_focus", name: "Focused Mind", description: "Concentration is power", rarity: "Rare", colors: ["#607D8B", "#455A64"], isUnlocked: false),
        CollectibleCard(id: "card_master", name: "The Master", description: "Excellence in all things", rarity: "Epic", colors: ["#D62828", "#F4C430"], isUnlocked: false),
        CollectibleCard(id: "card_legend", name: "Living Legend", description: "Stories are told of your skill", rarity: "Legendary", colors: ["#FFD700", "#FFA500"], isUnlocked: false),
    ]
}

struct LevelProgress: Codable, Equatable {
    var isCompleted: Bool
    var bestTime: TimeInterval?
    var attempts: Int
}

struct GameProgress: Codable {
    var levels: [String: LevelProgress] // Key: "gameType_difficulty_level"
    var badges: [String: Bool] // Key: badge id
    var trophies: [String: Bool] // Key: trophy id
    var cards: [String: Bool] // Key: card id
    var totalPlayTime: TimeInterval
    var lastPlayedDate: Date?
    
    static var empty: GameProgress {
        GameProgress(levels: [:], badges: [:], trophies: [:], cards: [:], totalPlayTime: 0, lastPlayedDate: nil)
    }
}

// MARK: - Game Manager
@MainActor
class GameManager: ObservableObject {
    static let shared = GameManager()
    
    @Published var progress: GameProgress
    @Published var hasSeenOnboarding: Bool
    
    private let progressKey = "gameProgress"
    private let onboardingKey = "hasSeenOnboarding"
    
    private init() {
        if let data = UserDefaults.standard.data(forKey: progressKey),
           let decoded = try? JSONDecoder().decode(GameProgress.self, from: data) {
            self.progress = decoded
        } else {
            self.progress = .empty
        }
        self.hasSeenOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
    }
    
    func saveProgress() {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: progressKey)
            UserDefaults.standard.synchronize()
        }
    }
    
    func completeOnboarding() {
        hasSeenOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
        UserDefaults.standard.synchronize()
    }
    
    func levelKey(game: GameType, difficulty: Difficulty, level: Int) -> String {
        "\(game.rawValue)_\(difficulty.rawValue)_\(level)"
    }
    
    func isLevelCompleted(game: GameType, difficulty: Difficulty, level: Int) -> Bool {
        let key = levelKey(game: game, difficulty: difficulty, level: level)
        return progress.levels[key]?.isCompleted ?? false
    }
    
    func completeLevel(game: GameType, difficulty: Difficulty, level: Int, time: TimeInterval) {
        let key = levelKey(game: game, difficulty: difficulty, level: level)
        var levelProgress = progress.levels[key] ?? LevelProgress(isCompleted: false, bestTime: nil, attempts: 0)
        levelProgress.isCompleted = true
        levelProgress.attempts += 1
        if let best = levelProgress.bestTime {
            levelProgress.bestTime = min(best, time)
        } else {
            levelProgress.bestTime = time
        }
        progress.levels[key] = levelProgress
        progress.lastPlayedDate = Date()
        
        checkAndUnlockRewards()
        saveProgress()
    }
    
    func incrementAttempts(game: GameType, difficulty: Difficulty, level: Int) {
        let key = levelKey(game: game, difficulty: difficulty, level: level)
        var levelProgress = progress.levels[key] ?? LevelProgress(isCompleted: false, bestTime: nil, attempts: 0)
        levelProgress.attempts += 1
        progress.levels[key] = levelProgress
        saveProgress()
    }
    
    func addPlayTime(_ time: TimeInterval) {
        progress.totalPlayTime += time
        saveProgress()
    }
    
    func totalLevelsCompleted() -> Int {
        progress.levels.values.filter { $0.isCompleted }.count
    }
    
    func levelsCompleted(for game: GameType, difficulty: Difficulty) -> Int {
        var count = 0
        for level in 1...difficulty.levelCount {
            if isLevelCompleted(game: game, difficulty: difficulty, level: level) {
                count += 1
            }
        }
        return count
    }
    
    func allLevelsCompleted(for game: GameType, difficulty: Difficulty) -> Bool {
        levelsCompleted(for: game, difficulty: difficulty) == difficulty.levelCount
    }
    
    func checkAndUnlockRewards() {
        let totalCompleted = totalLevelsCompleted()
        
        // First victory
        if totalCompleted >= 1 {
            progress.badges["first_win"] = true
        }
        
        // Ten levels
        if totalCompleted >= 10 {
            progress.badges["ten_levels"] = true
        }
        
        // Fifty levels
        if totalCompleted >= 50 {
            progress.badges["fifty_levels"] = true
        }
        
        // Game-specific badges
        for game in GameType.allCases {
            for difficulty in Difficulty.allCases {
                if allLevelsCompleted(for: game, difficulty: difficulty) {
                    let badgeId: String
                    switch (game, difficulty) {
                    case (.safeDash, .easy): badgeId = "sd_easy_complete"
                    case (.safeDash, .normal): badgeId = "sd_normal_complete"
                    case (.safeDash, .hard): badgeId = "sd_hard_complete"
                    case (.routePlanner, .easy): badgeId = "rp_easy_complete"
                    case (.routePlanner, .normal): badgeId = "rp_normal_complete"
                    case (.routePlanner, .hard): badgeId = "rp_hard_complete"
                    case (.reactionTrial, .easy): badgeId = "rt_easy_complete"
                    case (.reactionTrial, .normal): badgeId = "rt_normal_complete"
                    case (.reactionTrial, .hard): badgeId = "rt_hard_complete"
                    }
                    progress.badges[badgeId] = true
                }
            }
        }
        
        // All easy/normal/hard badges
        for difficulty in Difficulty.allCases {
            let allComplete = GameType.allCases.allSatisfy { allLevelsCompleted(for: $0, difficulty: difficulty) }
            if allComplete {
                switch difficulty {
                case .easy: progress.badges["all_easy"] = true
                case .normal: progress.badges["all_normal"] = true
                case .hard: progress.badges["all_hard"] = true
                }
            }
        }
        
        // Trophies
        for game in GameType.allCases {
            let allComplete = Difficulty.allCases.allSatisfy { allLevelsCompleted(for: game, difficulty: $0) }
            if allComplete {
                switch game {
                case .safeDash: progress.trophies["safe_dash_master"] = true
                case .routePlanner: progress.trophies["route_planner_master"] = true
                case .reactionTrial: progress.trophies["reaction_trial_master"] = true
                }
            }
        }
        
        // Grand master trophy
        let allGamesComplete = GameType.allCases.allSatisfy { game in
            Difficulty.allCases.allSatisfy { allLevelsCompleted(for: game, difficulty: $0) }
        }
        if allGamesComplete {
            progress.trophies["grand_master"] = true
        }
        
        // Unlock cards based on progress
        if totalCompleted >= 1 { progress.cards["card_swift"] = true }
        if totalCompleted >= 5 { progress.cards["card_planner"] = true }
        if totalCompleted >= 10 { progress.cards["card_reflex"] = true }
        if totalCompleted >= 20 { progress.cards["card_survivor"] = true }
        if totalCompleted >= 30 { progress.cards["card_path"] = true }
        if totalCompleted >= 40 { progress.cards["card_focus"] = true }
        if totalCompleted >= 60 { progress.cards["card_master"] = true }
        if allGamesComplete { progress.cards["card_legend"] = true }
        
        saveProgress()
    }
    
    func getBadges() -> [Badge] {
        Badge.allBadges.map { badge in
            var b = badge
            b.isUnlocked = progress.badges[badge.id] ?? false
            return b
        }
    }
    
    func getTrophies() -> [Trophy] {
        Trophy.allTrophies.map { trophy in
            var t = trophy
            t.isUnlocked = progress.trophies[trophy.id] ?? false
            return t
        }
    }
    
    func getCards() -> [CollectibleCard] {
        CollectibleCard.allCards.map { card in
            var c = card
            c.isUnlocked = progress.cards[card.id] ?? false
            return c
        }
    }
    
    func resetProgress() {
        progress = .empty
        UserDefaults.standard.removeObject(forKey: progressKey)
        UserDefaults.standard.synchronize()
    }
    
    func formattedPlayTime() -> String {
        let hours = Int(progress.totalPlayTime) / 3600
        let minutes = (Int(progress.totalPlayTime) % 3600) / 60
        let seconds = Int(progress.totalPlayTime) % 60
        
        if hours > 0 {
            return String(format: "%dh %dm %ds", hours, minutes, seconds)
        } else if minutes > 0 {
            return String(format: "%dm %ds", minutes, seconds)
        } else {
            return String(format: "%ds", seconds)
        }
    }
    
    func unlockedBadgesCount() -> Int {
        getBadges().filter { $0.isUnlocked }.count
    }
    
    func unlockedTrophiesCount() -> Int {
        getTrophies().filter { $0.isUnlocked }.count
    }
    
    func unlockedCardsCount() -> Int {
        getCards().filter { $0.isUnlocked }.count
    }
}


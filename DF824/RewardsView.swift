//
//  RewardsView.swift
//  DF824
//

import SwiftUI

struct RewardsView: View {
    @ObservedObject var gameManager: GameManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: RewardTab = .badges
    @State private var appeared = false
    
    enum RewardTab: String, CaseIterable {
        case badges = "Badges"
        case trophies = "Trophies"
        case cards = "Cards"
        
        var icon: String {
            switch self {
            case .badges: return "star.circle.fill"
            case .trophies: return "trophy.fill"
            case .cards: return "rectangle.on.rectangle.fill"
            }
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Summary header
                    VStack(spacing: 16) {
                        Text("Your Collection")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.darkText)
                        
                        HStack(spacing: 24) {
                            RewardSummaryItem(
                                icon: "star.circle.fill",
                                count: gameManager.unlockedBadgesCount(),
                                total: Badge.allBadges.count,
                                label: "Badges",
                                color: .secondaryElements
                            )
                            
                            RewardSummaryItem(
                                icon: "trophy.fill",
                                count: gameManager.unlockedTrophiesCount(),
                                total: Trophy.allTrophies.count,
                                label: "Trophies",
                                color: .accentButton
                            )
                            
                            RewardSummaryItem(
                                icon: "rectangle.on.rectangle.fill",
                                count: gameManager.unlockedCardsCount(),
                                total: CollectibleCard.allCards.count,
                                label: "Cards",
                                color: .green
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 20)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : -20)
                    
                    // Tab selector
                    HStack(spacing: 8) {
                        ForEach(RewardTab.allCases, id: \.self) { tab in
                            RewardTabButton(
                                tab: tab,
                                isSelected: selectedTab == tab,
                                action: {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedTab = tab
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .opacity(appeared ? 1 : 0)
                    
                    // Content
                    switch selectedTab {
                    case .badges:
                        BadgesGrid(badges: gameManager.getBadges())
                    case .trophies:
                        TrophiesGrid(trophies: gameManager.getTrophies())
                    case .cards:
                        CardsGrid(cards: gameManager.getCards())
                    }
                    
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
                            HStack {
                                Spacer()
                                Circle()
                                    .fill(Color.secondaryElements.opacity(0.1))
                                    .frame(width: 200, height: 200)
                                    .offset(x: 80, y: -50)
                            }
                            Spacer()
                            HStack {
                                Circle()
                                    .fill(Color.accentButton.opacity(0.08))
                                    .frame(width: 180, height: 180)
                                    .offset(x: -60, y: 40)
                                Spacer()
                            }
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
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                appeared = true
            }
        }
    }
}

struct RewardSummaryItem: View {
    let icon: String
    let count: Int
    let total: Int
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
            }
            
            Text("\(count)/\(total)")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.darkText)
            
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.darkText.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
    }
}

struct RewardTabButton: View {
    let tab: RewardsView.RewardTab
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: tab.icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(tab.rawValue)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
            }
            .foregroundColor(isSelected ? .white : .darkText)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(isSelected ? Color.accentButton : Color.white.opacity(0.6))
            .cornerRadius(12)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct BadgesGrid: View {
    let badges: [Badge]
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(badges) { badge in
                BadgeCard(badge: badge)
            }
        }
        .padding(.horizontal, 20)
    }
}

struct BadgeCard: View {
    let badge: Badge
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(badge.isUnlocked ? Color.secondaryElements.opacity(0.2) : Color.darkText.opacity(0.1))
                    .frame(width: 60, height: 60)
                
                Image(systemName: badge.icon)
                    .font(.system(size: 26, weight: .medium))
                    .foregroundColor(badge.isUnlocked ? .secondaryElements : .darkText.opacity(0.3))
            }
            
            Text(badge.name)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(badge.isUnlocked ? .darkText : .darkText.opacity(0.4))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            
            if !badge.isUnlocked {
                Image(systemName: "lock.fill")
                    .font(.system(size: 10))
                    .foregroundColor(.darkText.opacity(0.3))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .background(Color.white.opacity(badge.isUnlocked ? 0.8 : 0.4))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(badge.isUnlocked ? Color.secondaryElements.opacity(0.3) : Color.clear, lineWidth: 2)
        )
    }
}

struct TrophiesGrid: View {
    let trophies: [Trophy]
    
    var body: some View {
        VStack(spacing: 16) {
            ForEach(trophies) { trophy in
                TrophyCard(trophy: trophy)
            }
        }
        .padding(.horizontal, 20)
    }
}

struct TrophyCard: View {
    let trophy: Trophy
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(trophy.isUnlocked ? 
                          LinearGradient(colors: [.yellow, .orange], startPoint: .topLeading, endPoint: .bottomTrailing) :
                          LinearGradient(colors: [Color.darkText.opacity(0.1), Color.darkText.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 70, height: 70)
                
                Image(systemName: "trophy.fill")
                    .font(.system(size: 30, weight: .medium))
                    .foregroundColor(trophy.isUnlocked ? .white : .darkText.opacity(0.3))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(trophy.name)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(trophy.isUnlocked ? .darkText : .darkText.opacity(0.5))
                
                Text(trophy.description)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.darkText.opacity(0.6))
                    .lineLimit(2)
            }
            
            Spacer()
            
            if trophy.isUnlocked {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.green)
            } else {
                Image(systemName: "lock.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.darkText.opacity(0.3))
            }
        }
        .padding(16)
        .background(Color.white.opacity(trophy.isUnlocked ? 0.9 : 0.5))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(trophy.isUnlocked ? Color.orange.opacity(0.3) : Color.clear, lineWidth: 2)
        )
    }
}

struct CardsGrid: View {
    let cards: [CollectibleCard]
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(cards) { card in
                CollectibleCardView(card: card)
            }
        }
        .padding(.horizontal, 20)
    }
}

struct CollectibleCardView: View {
    let card: CollectibleCard
    
    var gradientColors: [Color] {
        if card.isUnlocked {
            return card.colors.map { Color(hex: $0) ?? .gray }
        } else {
            return [Color.darkText.opacity(0.15), Color.darkText.opacity(0.1)]
        }
    }
    
    var rarityColor: Color {
        switch card.rarity {
        case "Common": return .gray
        case "Rare": return .blue
        case "Epic": return .purple
        case "Legendary": return .orange
        default: return .gray
        }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Card face
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 120)
                
                if card.isUnlocked {
                    VStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 30, weight: .medium))
                            .foregroundColor(.white)
                        
                        Text(card.name)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                    }
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.darkText.opacity(0.3))
                        
                        Text("Locked")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.darkText.opacity(0.4))
                    }
                }
            }
            
            // Card info
            VStack(spacing: 4) {
                if card.isUnlocked {
                    Text(card.description)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.darkText.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
                
                Text(card.rarity)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(card.isUnlocked ? rarityColor : .darkText.opacity(0.4))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(card.isUnlocked ? rarityColor.opacity(0.15) : Color.darkText.opacity(0.05))
                    .cornerRadius(8)
            }
        }
        .padding(12)
        .background(Color.white.opacity(card.isUnlocked ? 0.9 : 0.5))
        .cornerRadius(20)
        .shadow(color: card.isUnlocked ? gradientColors.first?.opacity(0.3) ?? Color.clear : Color.clear, radius: 10, x: 0, y: 5)
    }
}

// Color extension for hex support
extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        
        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0
        
        self.init(red: r, green: g, blue: b)
    }
}

#Preview {
    NavigationStack {
        RewardsView(gameManager: GameManager.shared)
    }
}


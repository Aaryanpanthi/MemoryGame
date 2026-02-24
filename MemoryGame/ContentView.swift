//
//  ContentView.swift
//  MemoryGame
//
//  Created by Aaryan Panthi on 2/23/26.
//

import SwiftUI

// MARK: - Card Model
struct Card: Identifiable {
    let id: Int
    let emoji: String
    var isFaceUp: Bool = false
    var isMatched: Bool = false
}

// MARK: - ContentView
struct ContentView: View {
    
    // All available emojis for the game
    private let allEmojis = ["🎃", "👻", "🦇", "🧙‍♀️", "🌙", "⭐️", "🍭", "🔮", "🐱", "🕷️", "💀", "🧛"]
    
    // MARK: State
    @State private var cards: [Card] = []
    @State private var firstSelectedIndex: Int? = nil
    @State private var numberOfPairs: Int = 10
    @State private var disableGrid: Bool = false
    @State private var moveCount: Int = 0
    @State private var hasWon: Bool = false
    
    // Grid columns — 3 flexible columns to match screenshot layout
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            
            // MARK: Top Bar — Choose Size + Reset Game
            HStack {
                // Choose Size menu picker (orange)
                Menu {
                    Button {
                        numberOfPairs = 3
                        setupGame()
                    } label: {
                        Label("3 Pairs", systemImage: numberOfPairs == 3 ? "checkmark" : "")
                    }
                    
                    Button {
                        numberOfPairs = 6
                        setupGame()
                    } label: {
                        Label("6 Pairs", systemImage: numberOfPairs == 6 ? "checkmark" : "")
                    }
                    
                    Button {
                        numberOfPairs = 10
                        setupGame()
                    } label: {
                        Label("10 Pairs", systemImage: numberOfPairs == 10 ? "checkmark" : "")
                    }
                } label: {
                    Text("Choose Size")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.orange)
                        .clipShape(Capsule())
                }
                
                Spacer()
                
                // Reset Game button (green)
                Button {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        setupGame()
                    }
                } label: {
                    Text("Reset Game")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.green)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)
            
            // MARK: Card Grid
            ScrollView {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(cards.indices, id: \.self) { index in
                        CardView(card: cards[index])
                            .aspectRatio(2/3, contentMode: .fit)
                            .onTapGesture {
                                cardTapped(at: index)
                            }
                            .opacity(cards[index].isMatched ? 0 : 1)
                            .animation(.easeInOut(duration: 0.4), value: cards[index].isMatched)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.top, 4)
            }
        }
        .background(Color.white)
        .alert("🎉 You Won!", isPresented: $hasWon) {
            Button("Play Again") { setupGame() }
        } message: {
            Text("You matched all pairs in \(moveCount) moves!")
        }
        .onAppear { setupGame() }
    }
    
    // MARK: - Game Logic
    
    /// Set up a new game with the selected number of pairs
    private func setupGame() {
        let emojis = Array(allEmojis.prefix(numberOfPairs))
        let paired = (emojis + emojis) // create pairs
        
        cards = paired.enumerated().map { index, emoji in
            Card(id: index, emoji: emoji)
        }.shuffled()
        
        // Re-assign IDs after shuffle so they are stable indices
        cards = cards.enumerated().map { index, card in
            var c = card
            c.isFaceUp = false
            c.isMatched = false
            return Card(id: index, emoji: c.emoji)
        }
        
        firstSelectedIndex = nil
        disableGrid = false
        moveCount = 0
        hasWon = false
    }
    
    /// Handle a card tap
    private func cardTapped(at index: Int) {
        // Guard: ignore taps when grid is disabled, card already face-up, or matched
        guard !disableGrid,
              !cards[index].isFaceUp,
              !cards[index].isMatched else { return }
        
        withAnimation(.easeInOut(duration: 0.35)) {
            cards[index].isFaceUp = true
        }
        
        if let firstIndex = firstSelectedIndex {
            // Second card tapped
            moveCount += 1
            
            if cards[firstIndex].emoji == cards[index].emoji {
                // ✅ Match found
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        cards[firstIndex].isMatched = true
                        cards[index].isMatched = true
                    }
                    // Check for win
                    if cards.allSatisfy({ $0.isMatched }) {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            hasWon = true
                        }
                    }
                }
            } else {
                // ❌ No match — flip back after delay
                disableGrid = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        cards[firstIndex].isFaceUp = false
                        cards[index].isFaceUp = false
                    }
                    disableGrid = false
                }
            }
            firstSelectedIndex = nil
        } else {
            // First card tapped
            firstSelectedIndex = index
        }
    }
}

// MARK: - CardView
struct CardView: View {
    let card: Card
    
    var body: some View {
        ZStack {
            if card.isFaceUp {
                // Front face — white card with emoji
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.blue, lineWidth: 2)
                    )
                
                Text(card.emoji)
                    .font(.system(size: 40))
                
            } else {
                // Back face — solid blue card
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.blue)
            }
        }
        .rotation3DEffect(
            .degrees(card.isFaceUp ? 0 : 180),
            axis: (x: 0, y: 1, z: 0)
        )
        .animation(.easeInOut(duration: 0.35), value: card.isFaceUp)
        .shadow(color: .black.opacity(0.1), radius: 3, y: 2)
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}

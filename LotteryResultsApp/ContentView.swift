//
//  ContentView.swift
//  LotteryResultsApp
//
//  Created by Jason on 8/1/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedGame: LotteryGameType?
    @State private var latestResults: [LotteryResult] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showAllGames = false
    @State private var showingGameDetail = false
    
    var body: some View {
        NavigationSplitView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color(UIColor.systemBackground), Color(UIColor.systemBackground).opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: Theme.spacing) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Lottery Results")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Select a game to view latest results")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top)
                    
                    // Loading state
                    if isLoading {
                        ProgressView()
                            .frame(maxHeight: .infinity)
                    } else if let error = errorMessage {
                        ContentUnavailableView {
                            Label("Connection Error", systemImage: "wifi.exclamationmark")
                        } description: {
                            Text(error)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        ScrollView {
                            VStack(spacing: Theme.spacing) {
                                // Games Grid
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: Theme.spacing)], spacing: Theme.spacing) {
                                    ForEach(showAllGames ? LotteryGameType.allCases : Array(LotteryGameType.allCases.prefix(6)), id: \.self) { gameType in
                                        GameCard(
                                            gameType: gameType,
                                            latestResult: latestResults.first(where: { $0.gameType == gameType }),
                                            isSelected: selectedGame == gameType
                                        )
                                        .onTapGesture {
                                            withAnimation(.spring(response: 0.3)) {
                                                selectedGame = gameType
                                                showingGameDetail = true
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal)
                                
                                if !showAllGames && LotteryGameType.allCases.count > 6 {
                                    Button(action: {
                                        withAnimation(.spring()) {
                                            showAllGames = true
                                        }
                                    }) {
                                        Label("Show All Games", systemImage: "chevron.down")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                    }
                                    .buttonStyle(.bordered)
                                    .padding(.top, 8)
                                }
                            }
                            .padding(.bottom)
                        }
                    }
                }
            }
            .navigationSplitViewColumnWidth(min: 350, ideal: 400)
            .task {
                await loadLatestResults()
            }
            .refreshable {
                await loadLatestResults()
            }
            .sheet(isPresented: $showingGameDetail) {
                if let selectedGame = selectedGame {
                    FullScreenGameDetailView(gameType: selectedGame)
                }
            }
        } detail: {
            ContentUnavailableView {
                Label("Lottery Results", systemImage: "ticket.fill")
                    .foregroundStyle(Theme.primaryGradient)
            } description: {
                Text("Tap a game to view detailed results")
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    private func loadLatestResults() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Try to get real data first
            latestResults = try await LotteryAPI.shared.getLatestResultsWithRealData()
        } catch let cacheError as CacheError {
            // Handle rate limiting
            errorMessage = cacheError.localizedDescription
            print("Rate limited: \(cacheError)")
        } catch {
            // If real data fails, show error message
            errorMessage = "Unable to load lottery data. Please check your internet connection."
            print("Failed to load lottery data: \(error)")
        }
    }
}

struct GameCard: View {
    let gameType: LotteryGameType
    let latestResult: LotteryResult?
    let isSelected: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Icon and Title
            HStack {
                Image(systemName: gameType.iconName)
                    .font(.title2)
                    .foregroundStyle(gameType.themeColor)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.white)
                }
            }
            .padding(.top, 8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(gameType.rawValue)
                    .font(.headline)
                    .foregroundStyle(isSelected ? .white : .primary)
                    .lineLimit(1)
                
                if let latestResult = latestResult {
                    Text("Latest Draw")
                        .font(.caption)
                        .foregroundStyle(isSelected ? .white.opacity(0.8) : .secondary)
                    
                    Text(formatCardDate(latestResult.drawDate))
                        .font(.caption)
                        .foregroundStyle(isSelected ? .white.opacity(0.9) : .secondary)
                        .lineLimit(1)
                    
                    Text(LotteryAPI.formatJackpot(latestResult.jackpot))
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(isSelected ? .white : gameType.themeColor)
                }
            }
            
            Spacer()
        }
        .padding()
        .frame(height: 140)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .fill(isSelected ? gameType.themeColor : Theme.cardBackgroundSecondary)
                .shadow(color: Theme.cardShadow, radius: isSelected ? 8 : 4, y: isSelected ? 4 : 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .stroke(isSelected ? gameType.themeColor : Color.clear, lineWidth: 2)
        )
        .scaleEffect(isSelected ? 1.02 : 1.0)
    }
    
    private func formatCardDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}

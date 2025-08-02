import Foundation

enum APIError: Error {
    case invalidGameType
    case noResultsFound
    case invalidState
}

class LotteryAPI {
    static let shared = LotteryAPI()
    private let generator = MockDataGenerator.shared
    
    private init() {}
    
    // MARK: - Public API Methods
    
    /// Get latest results for all lottery games
    func getLatestResults() async throws -> [LotteryResult] {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        return generator.generateLatestResults()
    }
    
    /// Get results for a specific lottery game
    func getResults(for gameType: LotteryGameType, limit: Int = 10) async throws -> [LotteryResult] {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000)
        
        guard LotteryGame.games[gameType] != nil else {
            throw APIError.invalidGameType
        }
        
        let results = generator.generateResults(for: gameType, count: limit)
        
        if results.isEmpty {
            throw APIError.noResultsFound
        }
        
        return results
    }
    
    /// Get latest result for a specific lottery game
    func getLatestResult(for gameType: LotteryGameType) async throws -> LotteryResult {
        let results = try await getResults(for: gameType, limit: 1)
        
        guard let latestResult = results.first else {
            throw APIError.noResultsFound
        }
        
        return latestResult
    }
    
    /// Get results for a specific state
    func getResultsForState(_ state: String) async throws -> [LotteryResult] {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000)
        
        let validStates = ["AL", "AK", "AZ", "AR", "CA", "CO", "CT", "DE", "DC", "FL", "GA", 
                          "HI", "ID", "IL", "IN", "IA", "KS", "KY", "LA", "ME", "MD", "MA", 
                          "MI", "MN", "MS", "MO", "MT", "NE", "NV", "NH", "NJ", "NM", "NY", 
                          "NC", "ND", "OH", "OK", "OR", "PA", "RI", "SC", "SD", "TN", "TX", 
                          "UT", "VT", "VA", "WA", "WV", "WI", "WY"]
        
        guard validStates.contains(state) else {
            throw APIError.invalidState
        }
        
        return generator.generateResultsForState(state)
    }
    
    /// Get available lottery games
    func getAvailableGames() async throws -> [LotteryGame] {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds
        
        return Array(LotteryGame.games.values)
    }
    
    /// Get lottery games available in a specific state
    func getGamesForState(_ state: String) async throws -> [LotteryGame] {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 300_000_000)
        
        let validStates = ["AL", "AK", "AZ", "AR", "CA", "CO", "CT", "DE", "DC", "FL", "GA", 
                          "HI", "ID", "IL", "IN", "IA", "KS", "KY", "LA", "ME", "MD", "MA", 
                          "MI", "MN", "MS", "MO", "MT", "NE", "NV", "NH", "NJ", "NM", "NY", 
                          "NC", "ND", "OH", "OK", "OR", "PA", "RI", "SC", "SD", "TN", "TX", 
                          "UT", "VT", "VA", "WA", "WV", "WI", "WY"]
        
        guard validStates.contains(state) else {
            throw APIError.invalidState
        }
        
        return LotteryGame.games.values.filter { game in
            game.states.contains(state) || game.states.contains("All US States")
        }
    }
    
    /// Get results within a date range
    func getResults(for gameType: LotteryGameType, from startDate: Date, to endDate: Date) async throws -> [LotteryResult] {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 700_000_000) // 0.7 seconds
        
        guard LotteryGame.games[gameType] != nil else {
            throw APIError.invalidGameType
        }
        
        // Generate enough results to cover the date range
        let daysBetween = Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 30
        let results = generator.generateResults(for: gameType, count: max(daysBetween, 10))
        
        // Filter results within date range
        return results.filter { result in
            result.drawDate >= startDate && result.drawDate <= endDate
        }
    }
}

// MARK: - Convenience Methods for SwiftUI

extension LotteryAPI {
    /// Get formatted jackpot string
    static func formatJackpot(_ amount: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        formatter.locale = Locale(identifier: "en_US")
        
        if amount >= 1_000_000_000 {
            let billions = Double(amount) / 1_000_000_000
            return String(format: "$%.1fB", billions)
        } else if amount >= 1_000_000 {
            let millions = amount / 1_000_000
            return "$\(millions)M"
        } else {
            return formatter.string(from: NSNumber(value: amount)) ?? "$\(amount)"
        }
    }
    
    /// Format date for display
    static func formatDrawDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}
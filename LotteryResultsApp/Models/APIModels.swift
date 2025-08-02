import Foundation

// MARK: - NY Lottery API Response Models
struct NYLotteryResponse: Codable {
    let drawDate: String
    let winningNumbers: String
    let multiplier: String?
    
    enum CodingKeys: String, CodingKey {
        case drawDate = "draw_date"
        case winningNumbers = "winning_numbers"
        case multiplier
    }
}

// MARK: - Powerball.com API Models (unofficial)
struct PowerballDrawing: Codable {
    let drawDate: String
    let numbers: [Int]
    let powerball: Int
    let powerPlay: Int?
    let jackpot: Int?
    
    enum CodingKeys: String, CodingKey {
        case drawDate = "draw_date"
        case numbers
        case powerball
        case powerPlay = "power_play"
        case jackpot
    }
}

// MARK: - Generic API Error
enum RealAPIError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case networkError(String)
    case rateLimited
    case unavailable
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .noData:
            return "No data received from API"
        case .decodingError:
            return "Failed to parse API response"
        case .networkError(let message):
            return "Network error: \(message)"
        case .rateLimited:
            return "API rate limit exceeded"
        case .unavailable:
            return "Real-time data unavailable, showing mock data"
        }
    }
}
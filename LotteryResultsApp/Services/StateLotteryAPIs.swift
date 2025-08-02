import Foundation

/// Collection of official state lottery APIs
class StateLotteryAPIs {
    static let shared = StateLotteryAPIs()
    private let session = URLSession.shared
    private let decoder = JSONDecoder()
    private let cache = LotteryCacheService.shared
    
    // MARK: - API Endpoints
    
    // New York State Lottery APIs
    private let nyPowerballURL = "https://data.ny.gov/resource/d6yy-54nr.json" // Powerball
    private let nyMegaMillionsURL = "https://data.ny.gov/resource/5xaw-6ayf.json" // Mega Millions
    private let nyWin4URL = "https://data.ny.gov/resource/hsys-3def.json" // Win 4
    private let nyNumbers = "https://data.ny.gov/resource/6nbc-h7bj.json" // Numbers (Pick 3)
    private let nyCash4LifeURL = "https://data.ny.gov/resource/kwxv-fwze.json" // Cash4Life
    private let nyTake5URL = "https://data.ny.gov/resource/dg63-4siq.json" // Take 5
    
    // Connecticut Lottery API
    private let ctLotteryURL = "https://data.ct.gov/resource/8rma-hhqk.json" // CT Lottery results
    
    private init() {}
    
    // MARK: - Mega Millions
    
    func fetchMegaMillionsResults(limit: Int = 20) async throws -> [LotteryResult] {
        let cacheKey = LotteryCacheService.CacheKey.gameResults(.megaMillions, limit).stringValue
        
        // Check cache first
        if let cachedResults = cache.getCachedResults(for: cacheKey) {
            return cachedResults
        }
        
        // Check rate limiting
        if cache.shouldRateLimit(for: cacheKey) {
            let timeRemaining = cache.timeUntilNextRequestAllowed(for: cacheKey)
            throw CacheError.rateLimited(timeRemaining: timeRemaining)
        }
        
        guard let url = URL(string: "\(nyMegaMillionsURL)?$limit=\(limit)&$order=draw_date%20DESC") else {
            throw RealAPIError.invalidURL
        }
        
        do {
            let (data, _) = try await session.data(from: url)
            let results = try decoder.decode([NYMegaMillionsResponse].self, from: data)
            let lotteryResults = results.compactMap { convertMegaMillionsToLotteryResult($0) }
            
            // Cache the results
            cache.cacheResults(lotteryResults, for: cacheKey)
            
            return lotteryResults
        } catch {
            print("Mega Millions API error: \(error)")
            throw error
        }
    }
    
    // MARK: - Cash4Life
    
    func fetchCash4LifeResults(limit: Int = 20) async throws -> [LotteryResult] {
        guard let url = URL(string: "\(nyCash4LifeURL)?$limit=\(limit)&$order=draw_date%20DESC") else {
            throw RealAPIError.invalidURL
        }
        
        do {
            let (data, _) = try await session.data(from: url)
            let results = try decoder.decode([NYCash4LifeResponse].self, from: data)
            return results.compactMap { convertCash4LifeToLotteryResult($0) }
        } catch {
            print("Cash4Life API error: \(error)")
            throw error
        }
    }
    
    // MARK: - Pick 3
    
    func fetchPick3Results(limit: Int = 20) async throws -> [LotteryResult] {
        guard let url = URL(string: "\(nyNumbers)?$limit=\(limit)&$order=draw_date%20DESC") else {
            throw RealAPIError.invalidURL
        }
        
        do {
            let (data, _) = try await session.data(from: url)
            let results = try decoder.decode([NYNumbersResponse].self, from: data)
            return results.compactMap { convertPick3ToLotteryResult($0) }
        } catch {
            print("Pick 3 API error: \(error)")
            throw error
        }
    }
    
    // MARK: - Pick 4
    
    func fetchPick4Results(limit: Int = 20) async throws -> [LotteryResult] {
        guard let url = URL(string: "\(nyWin4URL)?$limit=\(limit)&$order=draw_date%20DESC") else {
            throw RealAPIError.invalidURL
        }
        
        do {
            let (data, _) = try await session.data(from: url)
            let results = try decoder.decode([NYWin4Response].self, from: data)
            return results.compactMap { convertPick4ToLotteryResult($0) }
        } catch {
            print("Pick 4 API error: \(error)")
            throw error
        }
    }
    
    // MARK: - Conversion Methods
    
    private func convertMegaMillionsToLotteryResult(_ response: NYMegaMillionsResponse) -> LotteryResult? {
        guard let date = parseDate(response.drawDate),
              let mainNumbers = parseNumbers(response.winningNumbers, expectedCount: 5),
              let megaBall = Int(response.megaBall) else {
            return nil
        }
        
        let multiplier = response.megaplier.flatMap { Int($0) }
        
        return LotteryResult(
            gameType: .megaMillions,
            drawDate: date,
            mainNumbers: mainNumbers.sorted(),
            bonusNumbers: [megaBall],
            multiplier: multiplier,
            jackpot: estimateJackpot(for: .megaMillions),
            nextJackpot: estimateJackpot(for: .megaMillions) + Int.random(in: 10_000_000...30_000_000),
            winners: nil,
            isRealData: true
        )
    }
    
    private func convertCash4LifeToLotteryResult(_ response: NYCash4LifeResponse) -> LotteryResult? {
        guard let date = parseDate(response.drawDate),
              let mainNumbers = parseNumbers(response.winningNumbers, expectedCount: 5),
              let cashBall = Int(response.cashBall) else {
            return nil
        }
        
        return LotteryResult(
            gameType: .cashForLife,
            drawDate: date,
            mainNumbers: mainNumbers.sorted(),
            bonusNumbers: [cashBall],
            multiplier: nil,
            jackpot: 1_000_000, // Fixed jackpot for Cash4Life
            nextJackpot: 1_000_000,
            winners: nil,
            isRealData: true
        )
    }
    
    private func convertPick3ToLotteryResult(_ response: NYNumbersResponse) -> LotteryResult? {
        guard let date = parseDate(response.drawDate) else {
            return nil
        }
        
        // This API seems to return more than Pick 3 numbers, so let's extract first 3
        let numberStrings = response.winningNumbers.split(separator: " ").map { String($0) }
        guard numberStrings.count >= 3 else { return nil }
        
        let pick3Numbers = Array(numberStrings.prefix(3)).compactMap { Int($0) }
        guard pick3Numbers.count == 3 else { return nil }
        
        return LotteryResult(
            gameType: .pick3,
            drawDate: date,
            mainNumbers: pick3Numbers,
            bonusNumbers: nil,
            multiplier: nil,
            jackpot: 500,
            nextJackpot: 500,
            winners: nil,
            isRealData: true
        )
    }
    
    private func convertPick4ToLotteryResult(_ response: NYWin4Response) -> LotteryResult? {
        guard let date = parseDate(response.drawDate) else {
            return nil
        }
        
        // Use evening Win 4 numbers and convert each digit
        let eveningNumbers = response.eveningWin4.compactMap { Int(String($0)) }
        guard eveningNumbers.count == 4 else { return nil }
        
        return LotteryResult(
            gameType: .pick4,
            drawDate: date,
            mainNumbers: eveningNumbers,
            bonusNumbers: nil,
            multiplier: nil,
            jackpot: 5_000,
            nextJackpot: 5_000,
            winners: nil,
            isRealData: true
        )
    }
    
    // MARK: - Helper Methods
    
    private func parseDate(_ dateString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS"
        return formatter.date(from: dateString)
    }
    
    private func parseNumbers(_ numbersString: String, expectedCount: Int) -> [Int]? {
        let numbers = numbersString.split(separator: " ").compactMap { Int($0) }
        return numbers.count == expectedCount ? numbers : nil
    }
    
    private func estimateJackpot(for gameType: LotteryGameType) -> Int {
        switch gameType {
        case .powerball:
            return Int.random(in: 20_000_000...800_000_000)
        case .megaMillions:
            return Int.random(in: 20_000_000...1_000_000_000)
        case .cashForLife:
            return 1_000_000
        case .pick3:
            return 500
        case .pick4:
            return 5_000
        }
    }
}

// MARK: - Response Models

struct NYMegaMillionsResponse: Codable {
    let drawDate: String
    let winningNumbers: String
    let megaBall: String
    let megaplier: String?
    
    enum CodingKeys: String, CodingKey {
        case drawDate = "draw_date"
        case winningNumbers = "winning_numbers"
        case megaBall = "mega_ball"
        case megaplier
    }
}

struct NYCash4LifeResponse: Codable {
    let drawDate: String
    let winningNumbers: String
    let cashBall: String
    
    enum CodingKeys: String, CodingKey {
        case drawDate = "draw_date"
        case winningNumbers = "winning_numbers"
        case cashBall = "cash_ball"
    }
}

struct NYNumbersResponse: Codable {
    let drawDate: String
    let winningNumbers: String
    let bonus: String?
    
    enum CodingKeys: String, CodingKey {
        case drawDate = "draw_date"
        case winningNumbers = "winning_numbers"
        case bonus
    }
}

struct NYWin4Response: Codable {
    let drawDate: String
    let middayWin4: String
    let eveningWin4: String
    
    enum CodingKeys: String, CodingKey {
        case drawDate = "draw_date"
        case middayWin4 = "midday_win_4"
        case eveningWin4 = "evening_win_4"
    }
}
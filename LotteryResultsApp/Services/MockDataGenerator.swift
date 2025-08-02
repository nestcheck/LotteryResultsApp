import Foundation

class MockDataGenerator {
    static let shared = MockDataGenerator()
    
    private init() {}
    
    func generateResults(for gameType: LotteryGameType, count: Int = 10) -> [LotteryResult] {
        guard let game = LotteryGame.games[gameType] else { return [] }
        
        var results: [LotteryResult] = []
        var currentDate = Date()
        var currentJackpot = game.jackpotStartAmount
        
        for _ in 0..<count {
            let mainNumbers = generateRandomNumbers(
                count: game.mainBallCount,
                range: game.mainBallRange
            )
            
            let bonusNumbers: [Int]? = game.bonusBallCount != nil ? 
                generateRandomNumbers(
                    count: game.bonusBallCount!,
                    range: game.bonusBallRange!
                ) : nil
            
            let multiplier = gameType == .powerball || gameType == .megaMillions ? 
                Int.random(in: 2...5) : nil
            
            let hasJackpotWinner = Int.random(in: 1...100) <= 3 // 3% chance
            let nextJackpot = hasJackpotWinner ? 
                game.jackpotStartAmount : 
                currentJackpot + Int.random(in: 5_000_000...20_000_000)
            
            let result = LotteryResult(
                gameType: gameType,
                drawDate: currentDate,
                mainNumbers: mainNumbers.sorted(),
                bonusNumbers: bonusNumbers,
                multiplier: multiplier,
                jackpot: currentJackpot,
                nextJackpot: nextJackpot,
                winners: generateWinnerBreakdown(hasJackpotWinner: hasJackpotWinner)
            )
            
            results.append(result)
            
            // Move to previous draw date
            currentDate = previousDrawDate(from: currentDate, game: game)
            currentJackpot = nextJackpot
        }
        
        return results
    }
    
    func generateLatestResults() -> [LotteryResult] {
        var allResults: [LotteryResult] = []
        
        for gameType in LotteryGameType.allCases {
            if let latestResult = generateResults(for: gameType, count: 1).first {
                allResults.append(latestResult)
            }
        }
        
        return allResults
    }
    
    func generateResultsForState(_ state: String) -> [LotteryResult] {
        var stateResults: [LotteryResult] = []
        
        for (gameType, game) in LotteryGame.games {
            if game.states.contains(state) || game.states.contains("All US States") {
                if let latestResult = generateResults(for: gameType, count: 1).first {
                    stateResults.append(latestResult)
                }
            }
        }
        
        return stateResults
    }
    
    private func generateRandomNumbers(count: Int, range: ClosedRange<Int>) -> [Int] {
        var numbers: Set<Int> = []
        
        while numbers.count < count {
            numbers.insert(Int.random(in: range))
        }
        
        return Array(numbers)
    }
    
    private func generateWinnerBreakdown(hasJackpotWinner: Bool) -> LotteryResult.WinnerBreakdown {
        let jackpotWinners = hasJackpotWinner ? Int.random(in: 1...3) : 0
        let totalWinners = Int.random(in: 10_000...1_000_000)
        let totalPrize = Int.random(in: 1_000_000...50_000_000)
        
        return LotteryResult.WinnerBreakdown(
            jackpotWinners: jackpotWinners,
            totalWinners: totalWinners,
            totalPrize: totalPrize
        )
    }
    
    private func previousDrawDate(from date: Date, game: LotteryGame) -> Date {
        let calendar = Calendar.current
        
        if game.drawDays.first?.day == "Daily" {
            return calendar.date(byAdding: .day, value: -1, to: date) ?? date
        }
        
        // For weekly draws, go back appropriate number of days
        let daysToSubtract = game.drawDays.count == 3 ? 2 : 3
        return calendar.date(byAdding: .day, value: -daysToSubtract, to: date) ?? date
    }
}
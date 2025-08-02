import XCTest
@testable import LotteryResultsApp

final class LotteryAPITests: XCTestCase {
    var api: LotteryAPI!
    
    override func setUp() {
        super.setUp()
        api = LotteryAPI.shared
    }
    
    override func tearDown() {
        api = nil
        super.tearDown()
    }
    
    func testGetLatestResults() async throws {
        let results = try await api.getLatestResults()
        
        XCTAssertFalse(results.isEmpty, "Latest results should not be empty")
        XCTAssertEqual(results.count, LotteryGameType.allCases.count, "Should have one result per game type")
        
        // Verify each game type has a result
        for gameType in LotteryGameType.allCases {
            XCTAssertTrue(results.contains { $0.gameType == gameType }, "Missing result for \(gameType.rawValue)")
        }
    }
    
    func testGetResultsForSpecificGame() async throws {
        let gameType = LotteryGameType.powerball
        let results = try await api.getResults(for: gameType, limit: 5)
        
        XCTAssertEqual(results.count, 5, "Should return requested number of results")
        XCTAssertTrue(results.allSatisfy { $0.gameType == gameType }, "All results should be for requested game type")
        
        // Verify results are in descending date order
        for i in 0..<results.count - 1 {
            XCTAssertTrue(results[i].drawDate >= results[i + 1].drawDate, "Results should be in descending date order")
        }
    }
    
    func testGetLatestResultForGame() async throws {
        let gameType = LotteryGameType.megaMillions
        let result = try await api.getLatestResult(for: gameType)
        
        XCTAssertEqual(result.gameType, gameType, "Result should be for requested game type")
        XCTAssertTrue(result.mainNumbers.count == 5, "Mega Millions should have 5 main numbers")
        XCTAssertTrue(result.bonusNumbers?.count == 1, "Mega Millions should have 1 bonus number")
    }
    
    func testGetResultsForState() async throws {
        let state = "NY"
        let results = try await api.getResultsForState(state)
        
        XCTAssertFalse(results.isEmpty, "New York should have lottery results")
        
        // Verify games available in NY
        let gameTypes = results.map { $0.gameType }
        XCTAssertTrue(gameTypes.contains(.powerball), "NY should have Powerball")
        XCTAssertTrue(gameTypes.contains(.megaMillions), "NY should have Mega Millions")
        XCTAssertTrue(gameTypes.contains(.cashForLife), "NY should have Cash4Life")
    }
    
    func testGetAvailableGames() async throws {
        let games = try await api.getAvailableGames()
        
        XCTAssertEqual(games.count, LotteryGameType.allCases.count, "Should have all game types")
        
        // Verify game configurations
        let powerball = games.first { $0.type == .powerball }
        XCTAssertNotNil(powerball, "Powerball should exist")
        XCTAssertEqual(powerball?.mainBallCount, 5, "Powerball should have 5 main balls")
        XCTAssertEqual(powerball?.mainBallRange, 1...69, "Powerball main ball range should be 1-69")
        XCTAssertEqual(powerball?.bonusBallRange, 1...26, "Powerball bonus ball range should be 1-26")
    }
    
    func testGetGamesForState() async throws {
        let state = "FL"
        let games = try await api.getGamesForState(state)
        
        XCTAssertFalse(games.isEmpty, "Florida should have lottery games")
        
        let gameTypes = games.map { $0.type }
        XCTAssertTrue(gameTypes.contains(.powerball), "FL should have Powerball")
        XCTAssertTrue(gameTypes.contains(.cashForLife), "FL should have Cash4Life")
        XCTAssertTrue(gameTypes.contains(.fantasy5), "FL should have Fantasy 5")
    }
    
    func testGetResultsWithDateRange() async throws {
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -7, to: endDate)!
        
        let results = try await api.getResults(for: .powerball, from: startDate, to: endDate)
        
        XCTAssertFalse(results.isEmpty, "Should have results within date range")
        
        // Verify all results are within date range
        for result in results {
            XCTAssertTrue(result.drawDate >= startDate, "Result date should be after start date")
            XCTAssertTrue(result.drawDate <= endDate, "Result date should be before end date")
        }
    }
    
    func testInvalidStateError() async {
        do {
            _ = try await api.getResultsForState("XX")
            XCTFail("Should throw invalid state error")
        } catch {
            XCTAssertTrue(error is APIError, "Should throw APIError")
            if let apiError = error as? APIError {
                switch apiError {
                case .invalidState:
                    // Expected error
                    break
                default:
                    XCTFail("Wrong error type: \(apiError)")
                }
            }
        }
    }
    
    func testJackpotFormatting() {
        XCTAssertEqual(LotteryAPI.formatJackpot(500), "$500")
        XCTAssertEqual(LotteryAPI.formatJackpot(50_000), "$50,000")
        XCTAssertEqual(LotteryAPI.formatJackpot(1_000_000), "$1M")
        XCTAssertEqual(LotteryAPI.formatJackpot(25_000_000), "$25M")
        XCTAssertEqual(LotteryAPI.formatJackpot(1_200_000_000), "$1.2B")
    }
    
    func testNumberGeneration() async throws {
        // Test that generated numbers are within valid ranges
        let powerballResults = try await api.getResults(for: .powerball, limit: 10)
        
        for result in powerballResults {
            // Check main numbers
            XCTAssertEqual(result.mainNumbers.count, 5, "Powerball should have 5 main numbers")
            for number in result.mainNumbers {
                XCTAssertTrue((1...69).contains(number), "Main number \(number) should be between 1-69")
            }
            
            // Check bonus numbers
            XCTAssertEqual(result.bonusNumbers?.count, 1, "Powerball should have 1 bonus number")
            if let bonus = result.bonusNumbers?.first {
                XCTAssertTrue((1...26).contains(bonus), "Bonus number \(bonus) should be between 1-26")
            }
            
            // Check no duplicate main numbers
            let uniqueNumbers = Set(result.mainNumbers)
            XCTAssertEqual(uniqueNumbers.count, result.mainNumbers.count, "Main numbers should be unique")
        }
    }
}
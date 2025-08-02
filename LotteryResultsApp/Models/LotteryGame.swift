import Foundation

enum LotteryGameType: String, CaseIterable, Codable {
    case powerball = "Powerball"
    case megaMillions = "Mega Millions"
    case cashForLife = "Cash4Life"
    case pick3 = "Pick 3"
    case pick4 = "Pick 4"
}

struct LotteryGame: Codable, Identifiable {
    let id: UUID
    let type: LotteryGameType
    let name: String
    let mainBallCount: Int
    let mainBallRange: ClosedRange<Int>
    let bonusBallCount: Int?
    let bonusBallRange: ClosedRange<Int>?
    let drawDays: [DrawDay]
    let jackpotStartAmount: Int
    let states: [String] // States where this game is available
    
    init(id: UUID = UUID(), type: LotteryGameType, name: String, mainBallCount: Int, mainBallRange: ClosedRange<Int>, bonusBallCount: Int? = nil, bonusBallRange: ClosedRange<Int>? = nil, drawDays: [DrawDay], jackpotStartAmount: Int, states: [String]) {
        self.id = id
        self.type = type
        self.name = name
        self.mainBallCount = mainBallCount
        self.mainBallRange = mainBallRange
        self.bonusBallCount = bonusBallCount
        self.bonusBallRange = bonusBallRange
        self.drawDays = drawDays
        self.jackpotStartAmount = jackpotStartAmount
        self.states = states
    }
    
    struct DrawDay: Codable {
        let day: String
        let time: String
    }
}

struct LotteryResult: Codable, Identifiable {
    let id: UUID
    let gameType: LotteryGameType
    let drawDate: Date
    let mainNumbers: [Int]
    let bonusNumbers: [Int]?
    let multiplier: Int?
    let jackpot: Int
    let nextJackpot: Int
    let winners: WinnerBreakdown?
    let isRealData: Bool
    
    init(id: UUID = UUID(), gameType: LotteryGameType, drawDate: Date, mainNumbers: [Int], bonusNumbers: [Int]? = nil, multiplier: Int? = nil, jackpot: Int, nextJackpot: Int, winners: WinnerBreakdown? = nil, isRealData: Bool = false) {
        self.id = id
        self.gameType = gameType
        self.drawDate = drawDate
        self.mainNumbers = mainNumbers
        self.bonusNumbers = bonusNumbers
        self.multiplier = multiplier
        self.jackpot = jackpot
        self.nextJackpot = nextJackpot
        self.winners = winners
        self.isRealData = isRealData
    }
    
    struct WinnerBreakdown: Codable {
        let jackpotWinners: Int
        let totalWinners: Int
        let totalPrize: Int
    }
}

// Static game configurations
extension LotteryGame {
    static let games: [LotteryGameType: LotteryGame] = [
        .powerball: LotteryGame(
            type: .powerball,
            name: "Powerball",
            mainBallCount: 5,
            mainBallRange: 1...69,
            bonusBallCount: 1,
            bonusBallRange: 1...26,
            drawDays: [
                DrawDay(day: "Monday", time: "10:59 PM ET"),
                DrawDay(day: "Wednesday", time: "10:59 PM ET"),
                DrawDay(day: "Saturday", time: "10:59 PM ET")
            ],
            jackpotStartAmount: 20_000_000,
            states: ["All US States"]
        ),
        .megaMillions: LotteryGame(
            type: .megaMillions,
            name: "Mega Millions",
            mainBallCount: 5,
            mainBallRange: 1...70,
            bonusBallCount: 1,
            bonusBallRange: 1...25,
            drawDays: [
                DrawDay(day: "Tuesday", time: "11:00 PM ET"),
                DrawDay(day: "Friday", time: "11:00 PM ET")
            ],
            jackpotStartAmount: 20_000_000,
            states: ["All US States"]
        ),
        .cashForLife: LotteryGame(
            type: .cashForLife,
            name: "Cash4Life",
            mainBallCount: 5,
            mainBallRange: 1...60,
            bonusBallCount: 1,
            bonusBallRange: 1...4,
            drawDays: [
                DrawDay(day: "Daily", time: "9:00 PM ET")
            ],
            jackpotStartAmount: 1_000_000,
            states: ["FL", "GA", "IN", "MD", "MI", "MO", "NJ", "NY", "PA", "TN", "VA"]
        ),
        .pick3: LotteryGame(
            type: .pick3,
            name: "Pick 3",
            mainBallCount: 3,
            mainBallRange: 0...9,
            bonusBallCount: nil,
            bonusBallRange: nil,
            drawDays: [
                DrawDay(day: "Daily", time: "Various")
            ],
            jackpotStartAmount: 500,
            states: ["Most US States"]
        ),
        .pick4: LotteryGame(
            type: .pick4,
            name: "Pick 4",
            mainBallCount: 4,
            mainBallRange: 0...9,
            bonusBallCount: nil,
            bonusBallRange: nil,
            drawDays: [
                DrawDay(day: "Daily", time: "Various")
            ],
            jackpotStartAmount: 5_000,
            states: ["Most US States"]
        )
    ]
}
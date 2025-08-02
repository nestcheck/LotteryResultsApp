import SwiftUI

struct FullScreenGameDetailView: View {
    let gameType: LotteryGameType
    @State private var results: [LotteryResult] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss
    
    var latestResult: LotteryResult? {
        results.first
    }
    
    var historicalResults: [LotteryResult] {
        Array(results.dropFirst())
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [gameType.themeColor.opacity(0.1), Color(UIColor.systemBackground)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                if isLoading {
                    ProgressView("Loading \(gameType.rawValue) results...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = errorMessage {
                    ContentUnavailableView {
                        Label("Error Loading Results", systemImage: "exclamationmark.triangle")
                    } description: {
                        Text(error)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: Theme.spacing) {
                            // Latest Result Card - Prominent at top
                            if let latest = latestResult {
                                LatestWinningNumbersCard(result: latest, gameType: gameType)
                                    .padding(.horizontal)
                                    .padding(.top)
                            }
                            
                            // Historical Results Section
                            if !historicalResults.isEmpty {
                                VStack(alignment: .leading, spacing: Theme.spacing) {
                                    HStack {
                                        Text("Previous Drawings")
                                            .font(.title2)
                                            .fontWeight(.bold)
                                            .padding(.horizontal)
                                        
                                        Spacer()
                                    }
                                    
                                    LazyVStack(spacing: 12) {
                                        ForEach(historicalResults) { result in
                                            HistoricalResultRow(result: result, gameType: gameType)
                                                .padding(.horizontal)
                                        }
                                    }
                                }
                            }
                            
                            Spacer(minLength: 100)
                        }
                    }
                }
            }
            .navigationTitle(gameType.rawValue)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.medium)
                }
            }
        }
        .task {
            await loadResults()
        }
        .refreshable {
            await loadResults()
        }
    }
    
    private func loadResults() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            results = try await LotteryAPI.shared.getResultsWithRealData(for: gameType, limit: 20)
        } catch let cacheError as CacheError {
            // Handle rate limiting
            errorMessage = cacheError.localizedDescription
            print("Rate limited for \(gameType.rawValue): \(cacheError)")
        } catch {
            errorMessage = "Unable to load \(gameType.rawValue) results. Please check your internet connection."
            print("Failed to load \(gameType.rawValue) data: \(error)")
        }
    }
}

struct LatestWinningNumbersCard: View {
    let result: LotteryResult
    let gameType: LotteryGameType
    
    var body: some View {
        VStack(spacing: Theme.spacing) {
            // Header
            VStack(spacing: 8) {
                HStack {
                    Text("Latest Drawing")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    if result.isRealData {
                        Label("Live", systemImage: "dot.radiowaves.left.and.right")
                            .font(.caption)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color.green)
                            )
                    }
                }
                
                Text(LotteryAPI.formatDrawDate(result.drawDate))
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text(LotteryAPI.formatJackpot(result.jackpot))
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(gameType.themeColor)
                    .minimumScaleFactor(0.5)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical)
            
            // Winning Numbers - Large and prominent
            VStack(spacing: 16) {
                Text("Winning Numbers")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(result.mainNumbers, id: \.self) { number in
                            LargeNumberBall(
                                number: number,
                                color: gameType.themeColor,
                                size: 64
                            )
                        }
                        
                        if let bonusNumbers = result.bonusNumbers {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 2, height: 50)
                                .padding(.horizontal, 8)
                            
                            ForEach(bonusNumbers, id: \.self) { number in
                                LargeNumberBall(
                                    number: number,
                                    color: gameType == .powerball ? Theme.powerballRed : gameType.themeColor,
                                    size: 64,
                                    isSpecial: true
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                
                if let multiplier = result.multiplier {
                    HStack {
                        Image(systemName: "multiply.circle.fill")
                            .foregroundStyle(gameType.themeColor)
                        Text("Multiplier: \(multiplier)x")
                            .font(.headline)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 16)
                    .background(
                        Capsule()
                            .fill(gameType.themeColor.opacity(0.1))
                    )
                }
            }
            
            // Winner Info
            if let winners = result.winners, winners.jackpotWinners > 0 {
                HStack {
                    Image(systemName: "person.3.fill")
                        .foregroundStyle(.green)
                    Text("\(winners.jackpotWinners) Jackpot Winner(s)!")
                        .font(.headline)
                        .foregroundStyle(.green)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: Theme.smallCornerRadius)
                        .fill(Color.green.opacity(0.1))
                )
            }
            
            // Next Drawing Info
            VStack(spacing: 4) {
                Text("Next Jackpot")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(LotteryAPI.formatJackpot(result.nextJackpot))
                    .font(.title2)
                    .fontWeight(.bold)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .fill(Color(UIColor.systemBackground))
                .shadow(color: Theme.cardShadow, radius: 12, y: 6)
        )
    }
}

struct HistoricalResultRow: View {
    let result: LotteryResult
    let gameType: LotteryGameType
    
    var body: some View {
        HStack(spacing: 8) {
            // Date
            VStack(alignment: .leading, spacing: 2) {
                Text(formatDayOfWeek(result.drawDate))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(formatShortDate(result.drawDate))
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .frame(width: 50, alignment: .leading)
            
            // Numbers
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(result.mainNumbers, id: \.self) { number in
                        SmallNumberBall(
                            number: number,
                            color: gameType.themeColor.opacity(0.8),
                            size: 32
                        )
                    }
                    
                    if let bonusNumbers = result.bonusNumbers {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 1, height: 20)
                            .padding(.horizontal, 4)
                        
                        ForEach(bonusNumbers, id: \.self) { number in
                            SmallNumberBall(
                                number: number,
                                color: gameType == .powerball ? Theme.powerballRed : gameType.themeColor,
                                size: 32,
                                isSpecial: true
                            )
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
            }
            
            // Jackpot
            VStack(alignment: .trailing, spacing: 2) {
                Text(LotteryAPI.formatJackpot(result.jackpot))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                if let winners = result.winners, winners.jackpotWinners > 0 {
                    Label("\(winners.jackpotWinners)", systemImage: "person.fill")
                        .font(.caption2)
                        .foregroundStyle(.green)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .fill(Color(UIColor.secondarySystemBackground))
        )
    }
    
    private func formatDayOfWeek(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date).uppercased()
    }
    
    private func formatShortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
}

struct LargeNumberBall: View {
    let number: Int
    let color: Color
    let size: CGFloat
    var isSpecial: Bool = false
    
    var body: some View {
        ZStack {
            Circle()
                .fill(isSpecial ? color : Color(UIColor.systemBackground))
                .overlay(
                    Circle()
                        .stroke(color, lineWidth: isSpecial ? 4 : 3)
                )
            
            Text("\(number)")
                .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
                .foregroundStyle(isSpecial ? .white : color)
        }
        .frame(width: size, height: size)
        .shadow(color: color.opacity(0.3), radius: isSpecial ? 6 : 4, y: 3)
    }
}

struct SmallNumberBall: View {
    let number: Int
    let color: Color
    let size: CGFloat
    var isSpecial: Bool = false
    
    var body: some View {
        ZStack {
            Circle()
                .fill(isSpecial ? color : Color(UIColor.systemBackground))
                .overlay(
                    Circle()
                        .stroke(color, lineWidth: isSpecial ? 2 : 1.5)
                )
            
            Text("\(number)")
                .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
                .foregroundStyle(isSpecial ? .white : color)
        }
        .frame(width: size, height: size)
        .shadow(color: color.opacity(0.3), radius: 2, y: 1)
    }
}

#Preview {
    FullScreenGameDetailView(gameType: .powerball)
}
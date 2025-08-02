import SwiftUI

struct GameResultsView: View {
    let gameType: LotteryGameType
    @State private var results: [LotteryResult] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var selectedResult: LotteryResult?
    @State private var showingDetail = false
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [gameType.themeColor.opacity(0.1), Color(UIColor.systemBackground)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Theme.spacing) {
                    // Header Card
                    if let latestResult = results.first {
                        LatestResultHeader(result: latestResult, gameType: gameType)
                            .padding(.horizontal)
                            .padding(.top)
                    }
                    
                    // Results Section
                    VStack(alignment: .leading, spacing: Theme.spacing) {
                        if !results.isEmpty && results.count > 1 {
                            Text("Previous Draws")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                        }
                        
                        if isLoading && results.isEmpty {
                            ProgressView()
                                .frame(maxWidth: .infinity, minHeight: 200)
                        } else if let error = errorMessage {
                            ContentUnavailableView {
                                Label("Error", systemImage: "exclamationmark.triangle")
                            } description: {
                                Text(error)
                            }
                            .frame(minHeight: 200)
                        } else if results.isEmpty {
                            ContentUnavailableView {
                                Label("No Results", systemImage: "ticket")
                            } description: {
                                Text("No results available for \(gameType.rawValue)")
                            }
                            .frame(minHeight: 200)
                        } else {
                            ForEach(Array(results.dropFirst().enumerated()), id: \.element.id) { index, result in
                                ModernResultCard(result: result, gameType: gameType)
                                    .padding(.horizontal)
                                    .onTapGesture {
                                        withAnimation(.spring(response: 0.3)) {
                                            selectedResult = result
                                            showingDetail = true
                                        }
                                    }
                                    .opacity(isLoading ? 0.5 : 1.0)
                                    .animation(.easeInOut(duration: 0.3).delay(Double(index) * 0.05), value: isLoading)
                            }
                        }
                    }
                    .padding(.bottom)
                }
            }
        }
        .navigationTitle(gameType.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { Task { await loadResults() } }) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundStyle(gameType.themeColor)
                }
            }
        }
        .task {
            await loadResults()
        }
        .refreshable {
            await loadResults()
        }
        .sheet(isPresented: $showingDetail) {
            if let selectedResult = selectedResult {
                ResultDetailView(result: selectedResult, gameType: gameType)
            }
        }
    }
    
    private func loadResults() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            // Try to get real data
            results = try await LotteryAPI.shared.getResultsWithRealData(for: gameType, limit: 20)
        } catch {
            // If real data fails, show appropriate error message
            errorMessage = "Unable to load \(gameType.rawValue) results. Please check your internet connection."
            print("Failed to load \(gameType.rawValue) data: \(error)")
        }
    }
}

struct LatestResultHeader: View {
    let result: LotteryResult
    let gameType: LotteryGameType
    
    var body: some View {
        VStack(spacing: Theme.spacing) {
            // Title Section
            VStack(spacing: 8) {
                HStack {
                    Text("Latest Draw")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    if result.isRealData {
                        Label("Live", systemImage: "dot.radiowaves.left.and.right")
                            .font(.caption)
                            .foregroundStyle(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color.green.opacity(0.1))
                            )
                    }
                }
                
                Text(LotteryAPI.formatDrawDate(result.drawDate))
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text(LotteryAPI.formatJackpot(result.jackpot))
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(gameType.themeColor)
                    .minimumScaleFactor(0.5)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical)
            
            // Numbers Section
            VStack(spacing: Theme.spacing) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(result.mainNumbers, id: \.self) { number in
                            ModernNumberBall(
                                number: number,
                                color: gameType.themeColor.opacity(0.8),
                                size: 56
                            )
                        }
                        
                        if let bonusNumbers = result.bonusNumbers {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 2, height: 40)
                                .padding(.horizontal, 8)
                            
                            ForEach(bonusNumbers, id: \.self) { number in
                                ModernNumberBall(
                                    number: number,
                                    color: gameType == .powerball ? Theme.powerballRed : gameType.themeColor,
                                    size: 56,
                                    isSpecial: true
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 4)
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
            
            // Next Jackpot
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
                .fill(Theme.cardBackground)
                .shadow(color: Theme.cardShadow, radius: 8, y: 4)
        )
    }
}

struct ModernResultCard: View {
    let result: LotteryResult
    let gameType: LotteryGameType
    
    var body: some View {
        HStack(spacing: Theme.spacing) {
            // Date Section
            VStack(alignment: .leading, spacing: 4) {
                Text(formatDayOfWeek(result.drawDate))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(formatShortDate(result.drawDate))
                    .font(.headline)
            }
            .frame(width: 60, alignment: .leading)
            
            // Numbers Section
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(result.mainNumbers, id: \.self) { number in
                        ModernNumberBall(
                            number: number,
                            color: Color(UIColor.label).opacity(0.8),
                            size: 36
                        )
                    }
                    
                    if let bonusNumbers = result.bonusNumbers {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 1, height: 24)
                            .padding(.horizontal, 4)
                        
                        ForEach(bonusNumbers, id: \.self) { number in
                            ModernNumberBall(
                                number: number,
                                color: gameType == .powerball ? Theme.powerballRed : gameType.themeColor,
                                size: 36,
                                isSpecial: true
                            )
                        }
                    }
                }
            }
            
            Spacer()
            
            // Jackpot Section
            VStack(alignment: .trailing, spacing: 4) {
                Text(LotteryAPI.formatJackpot(result.jackpot))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                if let winners = result.winners, winners.jackpotWinners > 0 {
                    Label("\(winners.jackpotWinners)", systemImage: "person.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .fill(Theme.cardBackgroundSecondary)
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

struct ModernNumberBall: View {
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
                        .stroke(color, lineWidth: isSpecial ? 3 : 2)
                )
            
            Text("\(number)")
                .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
                .foregroundStyle(isSpecial ? .white : color)
        }
        .frame(width: size, height: size)
        .shadow(color: color.opacity(0.3), radius: isSpecial ? 4 : 2, y: 2)
    }
}

struct ResultDetailView: View {
    let result: LotteryResult
    let gameType: LotteryGameType
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.spacing) {
                    // Draw Info
                    VStack(spacing: 8) {
                        Text(LotteryAPI.formatDrawDate(result.drawDate))
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Draw #\(Int.random(in: 1000...9999))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    
                    // Numbers Display
                    VStack(spacing: Theme.spacing) {
                        Text("Winning Numbers")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        
                        HStack(spacing: 12) {
                            ForEach(result.mainNumbers, id: \.self) { number in
                                ModernNumberBall(
                                    number: number,
                                    color: gameType.themeColor,
                                    size: 64
                                )
                            }
                        }
                        
                        if let bonusNumbers = result.bonusNumbers {
                            VStack(spacing: 8) {
                                Text(gameType == .powerball ? "Powerball" : "Bonus")
                                    .font(.headline)
                                    .foregroundStyle(.secondary)
                                
                                ForEach(bonusNumbers, id: \.self) { number in
                                    ModernNumberBall(
                                        number: number,
                                        color: gameType == .powerball ? Theme.powerballRed : gameType.themeColor,
                                        size: 64,
                                        isSpecial: true
                                    )
                                }
                            }
                        }
                    }
                    .padding()
                    
                    // Prize Breakdown
                    if let winners = result.winners {
                        VStack(spacing: Theme.spacing) {
                            Text("Prize Breakdown")
                                .font(.headline)
                            
                            VStack(spacing: 12) {
                                HStack {
                                    Text("Jackpot Winners")
                                    Spacer()
                                    Text("\(winners.jackpotWinners)")
                                        .fontWeight(.semibold)
                                }
                                
                                Divider()
                                
                                HStack {
                                    Text("Total Winners")
                                    Spacer()
                                    Text("\(winners.totalWinners.formatted())")
                                        .fontWeight(.semibold)
                                }
                                
                                Divider()
                                
                                HStack {
                                    Text("Total Prizes")
                                    Spacer()
                                    Text(LotteryAPI.formatJackpot(winners.totalPrize))
                                        .fontWeight(.semibold)
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: Theme.cornerRadius)
                                    .fill(Theme.cardBackgroundSecondary)
                            )
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 50)
                }
            }
            .navigationTitle("Draw Details")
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
    }
}

#Preview {
    NavigationStack {
        GameResultsView(gameType: .powerball)
    }
}
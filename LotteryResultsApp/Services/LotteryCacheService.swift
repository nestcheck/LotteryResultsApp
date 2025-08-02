import Foundation

/// Caching service to prevent API spam and improve performance
class LotteryCacheService {
    static let shared = LotteryCacheService()
    
    private var cache: [String: CacheEntry] = [:]
    private let queue = DispatchQueue(label: "lottery.cache", attributes: .concurrent)
    private var lastRequestTimes: [String: Date] = [:]
    
    // Cache configuration
    private let cacheExpirationInterval: TimeInterval = 300 // 5 minutes
    private let rateLimitInterval: TimeInterval = 10 // 10 seconds between requests
    
    private init() {}
    
    // MARK: - Cache Entry
    
    private struct CacheEntry {
        let data: [LotteryResult]
        let timestamp: Date
        
        var isExpired: Bool {
            Date().timeIntervalSince(timestamp) > LotteryCacheService.shared.cacheExpirationInterval
        }
    }
    
    // MARK: - Public Methods
    
    /// Get cached results if available and not expired
    func getCachedResults(for key: String) -> [LotteryResult]? {
        return queue.sync {
            guard let entry = cache[key], !entry.isExpired else {
                // Remove expired entry
                cache.removeValue(forKey: key)
                return nil
            }
            return entry.data
        }
    }
    
    /// Cache lottery results with timestamp
    func cacheResults(_ results: [LotteryResult], for key: String) {
        queue.async(flags: .barrier) {
            self.cache[key] = CacheEntry(data: results, timestamp: Date())
        }
    }
    
    /// Check if we should rate limit this request
    func shouldRateLimit(for key: String) -> Bool {
        return queue.sync {
            guard let lastRequestTime = lastRequestTimes[key] else {
                lastRequestTimes[key] = Date()
                return false
            }
            
            let timeSinceLastRequest = Date().timeIntervalSince(lastRequestTime)
            if timeSinceLastRequest < rateLimitInterval {
                return true
            }
            
            lastRequestTimes[key] = Date()
            return false
        }
    }
    
    /// Get time remaining until next request is allowed
    func timeUntilNextRequestAllowed(for key: String) -> TimeInterval {
        return queue.sync {
            guard let lastRequestTime = lastRequestTimes[key] else {
                return 0
            }
            
            let timeSinceLastRequest = Date().timeIntervalSince(lastRequestTime)
            let timeRemaining = rateLimitInterval - timeSinceLastRequest
            return max(0, timeRemaining)
        }
    }
    
    /// Clear cache for a specific key
    func clearCache(for key: String) {
        queue.async(flags: .barrier) {
            self.cache.removeValue(forKey: key)
        }
    }
    
    /// Clear all cached data
    func clearAllCache() {
        queue.async(flags: .barrier) {
            self.cache.removeAll()
        }
    }
    
    /// Clear expired cache entries
    func cleanupExpiredEntries() {
        queue.async(flags: .barrier) {
            let expiredKeys = self.cache.compactMap { key, entry in
                entry.isExpired ? key : nil
            }
            
            for key in expiredKeys {
                self.cache.removeValue(forKey: key)
            }
        }
    }
    
    /// Get cache statistics for debugging
    func getCacheStats() -> CacheStats {
        return queue.sync {
            let totalEntries = cache.count
            let expiredEntries = cache.values.filter { $0.isExpired }.count
            let validEntries = totalEntries - expiredEntries
            
            return CacheStats(
                totalEntries: totalEntries,
                validEntries: validEntries,
                expiredEntries: expiredEntries
            )
        }
    }
}

// MARK: - Cache Statistics

struct CacheStats {
    let totalEntries: Int
    let validEntries: Int
    let expiredEntries: Int
}

// MARK: - Cache Keys

extension LotteryCacheService {
    enum CacheKey {
        case latestResults
        case gameResults(LotteryGameType, Int)
        case stateResults(String)
        
        var stringValue: String {
            switch self {
            case .latestResults:
                return "latest_results"
            case .gameResults(let gameType, let limit):
                return "game_\(gameType.rawValue.lowercased())_\(limit)"
            case .stateResults(let state):
                return "state_\(state.lowercased())"
            }
        }
    }
}

// MARK: - Rate Limiting Error

enum CacheError: Error, LocalizedError {
    case rateLimited(timeRemaining: TimeInterval)
    
    var errorDescription: String? {
        switch self {
        case .rateLimited(let timeRemaining):
            return "Please wait \(Int(ceil(timeRemaining))) seconds before refreshing"
        }
    }
}
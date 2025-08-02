# LotteryResultsApp

An iOS app built with SwiftUI that displays real-time lottery results from official government APIs.

## Features

- **Real-Time Results**: Fetches live lottery data from NY State data.gov APIs
- **Multiple Games**: Supports Powerball, Mega Millions, Cash4Life, Pick 3, and Pick 4
- **Modern UI**: Beautiful SwiftUI interface with game-specific themes
- **Smart Caching**: Prevents API spam with intelligent caching and rate limiting
- **Offline Support**: Shows cached results when network is unavailable

## Architecture

- **SwiftUI**: Modern declarative UI framework
- **SwiftData**: Persistence layer (ready for future features)
- **Async/Await**: Modern concurrency for network requests
- **MVVM Pattern**: Clean architecture with view models and services

## API Integration

The app uses official lottery APIs from:
- NY State Open Data (data.ny.gov)
- Real-time winning numbers
- Historical draw results

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Installation

1. Clone the repository
2. Open `LotteryResultsApp.xcodeproj` in Xcode
3. Build and run (Cmd+R)

## Testing

Run tests with Cmd+U in Xcode. The test suite includes:
- API response parsing
- Number generation validation
- Cache behavior testing
- Error handling scenarios

## License

This project is available under the MIT license.
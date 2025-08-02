# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is an iOS app project called LotteryResultsApp built with SwiftUI and SwiftData. The app is currently a basic template with Item model storage functionality.

## Development Commands

### Building and Running
- Open `LotteryResultsApp.xcodeproj` in Xcode
- Build: `Cmd+B` in Xcode or `xcodebuild` from command line
- Run: `Cmd+R` in Xcode to run on simulator/device
- Clean build: `Cmd+Shift+K` in Xcode

### Testing
- Run all tests: `Cmd+U` in Xcode
- Run specific test: Click the diamond next to test method in Xcode
- Unit tests are located in `LotteryResultsAppTests/`
- UI tests are located in `LotteryResultsAppUITests/`

## Architecture

### Core Components
- **LotteryResultsAppApp.swift**: Main app entry point, sets up SwiftData ModelContainer
- **ContentView.swift**: Main UI view with NavigationSplitView, displays Item list
- **Item.swift**: SwiftData model class with timestamp property

### Key Technologies
- **SwiftUI**: UI framework
- **SwiftData**: Persistence framework for data storage
- **Swift 6**: Language version (based on project creation date)

### App Configuration
- Bundle identifier and other settings in `Info.plist`
- Background modes enabled: remote-notification
- Entitlements file: `LotteryResultsApp.entitlements`

## Current State
The app is a basic template with:
- List view showing Items with timestamps
- Add/delete functionality for Items
- SwiftData persistence
- No lottery-specific functionality implemented yet
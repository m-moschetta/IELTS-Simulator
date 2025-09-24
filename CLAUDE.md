# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**IELTSSimulator** is a SwiftUI-based iOS app prototype that simulates IELTS speaking exams using real-time audio processing and Google's Gemini AI. The app captures microphone input, processes it through an audio pipeline, and integrates with Firebase AI for conversational evaluation.

## Build Commands

### Building the Project
```bash
# Open in Xcode
open IELTSSimulator.xcodeproj

# Build from command line
xcodebuild -project IELTSSimulator.xcodeproj -scheme IELTSSimulator -configuration Debug build

# Build for specific iOS Simulator
xcodebuild -project IELTSSimulator.xcodeproj -scheme IELTSSimulator -destination "platform=iOS Simulator,name=iPhone 15" build
```

### Testing
```bash
# Run unit tests
xcodebuild test -project IELTSSimulator.xcodeproj -scheme IELTSSimulator -destination "platform=iOS Simulator,name=iPhone 15"
```

## Architecture Overview

### Core Audio Pipeline

The app implements a real-time audio processing pipeline with three key components:

**AudioPermissionManager** (`AudioPermissionManager.swift`)
- Handles microphone permission requests via AVAudioSession
- Manages permission states: granted, denied, undetermined

**AudioManager** (`AudioManager.swift`)
- Configures AVAudioSession for voice chat mode (.playAndRecord category)
- Enables Bluetooth audio and default speaker routing
- Manages audio session activation/deactivation lifecycle

**RealTimeAudioEngine** (`RealTimeAudioEngine.swift`)
- AVAudioEngine-based audio capture system
- Real-time format conversion: converts input audio to 16kHz mono PCM Int16
- Uses AVAudioConverter with mixer node for sample rate conversion
- Callback-based architecture (`onAudioBuffer`) for sending processed audio chunks
- Buffer size: 2048 frames for tap installation

### AI Integration

**GeminiService** (`GeminiService.swift`)
- Firebase AI integration using GenerativeModel with "gemini-1.5-flash"
- Placeholder implementation for streaming audio (streaming API not yet implemented)
- Published `receivedText` property for SwiftUI observation
- Note: Audio streaming to Gemini is currently incomplete pending Firebase AI streaming API availability

**Firebase Configuration**
- Requires `GoogleService-Info.plist` in project
- Firebase initialized in `IELTSSimulatorApp.init()`
- App Check setup placeholder available

### Data Layer

**SwiftData Models** (`Item.swift`)
- Minimal SwiftData schema with single `Item` model (timestamp tracking)
- ModelContainer configured in `IELTSSimulatorApp` with persistent storage

### UI Architecture

**ContentView** (`ContentView.swift`)
- Main UI coordinating audio capture and AI service
- State management: `isRunning`, `micGranted`, `log[]`
- Session lifecycle: permission check → audio session setup → engine start → Gemini conversation
- Italian language UI for logging and user feedback

### Audio Processing Flow

1. User requests microphone permission via `AudioPermissionManager`
2. `AudioManager` configures AVAudioSession for voice chat
3. `RealTimeAudioEngine` starts capturing with AVAudioEngine
4. Audio is converted to 16kHz mono PCM Int16 format
5. Converted chunks sent to `GeminiService.sendAudioChunk()` (currently no-op)
6. UI displays received text from Gemini (when implemented)

### Key Dependencies

- **Firebase**: Core, AI (Gemini integration)
- **AVFoundation**: Audio session management, audio engine, format conversion
- **SwiftUI + SwiftData**: UI framework and local persistence
- Package dependencies resolved via SPM (see xcodebuild output for full list)

### Development Notes

- Italian language UI strings throughout the app
- Microphone usage description required in Info.plist
- Audio format: 16kHz sample rate, mono channel, PCM Int16 interleaved
- No active streaming implementation yet - awaiting Firebase AI streaming API integration
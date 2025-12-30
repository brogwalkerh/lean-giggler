# Lean Giggler 🎮

A MathBlasters-style educational arcade game for learning **Lean Six Sigma Green Belt** concepts!

## 🎯 About

Lean Giggler is a retro pixel-art shooter game where players blast away defects and waste while answering Lean Six Sigma questions. Navigate your spaceship through the DMAIC phases, eliminate process inefficiencies, and become a Green Belt champion!

## 🕹️ Gameplay

- **Control your ship**: Use arrow keys (macOS) or touch/tilt (iOS) to move
- **Answer questions**: Lean Six Sigma questions appear at the top
- **Blast the right answer**: Shoot the enemy carrying the correct answer
- **Avoid wrong answers**: Hitting wrong answers costs you points and health
- **Progress through DMAIC**: 5 levels representing Define, Measure, Analyze, Improve, Control

## 📚 Topics Covered

### Level 1: Define
- Project charters, Voice of the Customer (VOC), SIPOC diagrams, CTQ (Critical to Quality)

### Level 2: Measure
- Data collection, Process mapping, Baseline metrics, Measurement system analysis

### Level 3: Analyze
- Root cause analysis, 5 Whys, Fishbone diagrams, Pareto analysis

### Level 4: Improve
- Solution generation, Pilot testing, FMEA, Implementation planning

### Level 5: Control
- Control charts, Standard work, Control plans, Process capability (Cp, Cpk)

## 🎨 Features

- **Pixel art graphics** inspired by classic 80s/90s arcade games
- **Chiptune-style sound effects**
- **Progressive difficulty** - questions get harder as you advance
- **High score tracking**
- **Universal app** - runs on iOS and macOS

## 🛠️ Building

### Requirements
- Xcode 15.0+
- iOS 17.0+ / macOS 14.0+
- Swift 5.9+

### Build Steps

1. Open `LeanGiggler.xcodeproj` in Xcode
2. Select your target (iOS or macOS)
3. Build and run (⌘R)

## 📁 Project Structure

```
LeanGiggler/
├── Shared/                    # Cross-platform game code
│   ├── Game/                  # Core game mechanics
│   ├── Quiz/                  # Question system
│   ├── UI/                    # User interface
│   └── Utils/                 # Helpers and constants
├── iOS/                       # iOS-specific code
├── macOS/                     # macOS-specific code
└── Assets.xcassets/           # Images and colors
```

## 🎮 Controls

### macOS
- **←/→ Arrow Keys**: Move ship left/right
- **Space**: Fire laser
- **P**: Pause game
- **Esc**: Return to menu

### iOS
- **Touch & Drag**: Move ship
- **Tap**: Fire laser
- **Pause Button**: Pause game

## 📜 License

MIT License - See LICENSE file for details.

---

*"Eliminate waste, blast defects, achieve sigma excellence!"*

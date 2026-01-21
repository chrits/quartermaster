# Quartermaster

A comprehensive sailboat management iOS app for cruising sailors. Quartermaster helps you track safety equipment, documents, rigging, thru-hulls, voyages, and provides customizable checklists for various sailing scenarios.

## Features

### Dashboard
- Overview of items needing attention (overdue and due soon)
- Recent activity feed
- Quick status at a glance

### Checklists
- Pre-departure checklists (coastal and offshore)
- Crew safety briefing
- MOB drill checklist
- Heavy weather preparation
- Spring commissioning
- Fall decommissioning
- Arrival procedures
- Custom checklist support

### Systems Tracking
- **Safety Equipment**: Fire extinguishers, flares, life raft, EPIRB, PLBs, PFDs, harnesses, first aid kits
- **Rigging**: Standing rigging (stays, shrouds, chainplates) and running rigging (halyards, sheets)
- **Thru-Hulls**: Location, material, condition, and maintenance tracking

### Documents
- State registration
- USCG documentation
- Insurance policies
- FCC radio license
- Operator licenses
- Safety certificates
- Expiration date tracking with notifications

### Voyages
- Trip logging with departure/arrival ports
- Distance tracking
- Engine hours and fuel consumption
- Weather and sea state notes
- Link completed checklists to voyages

## Technical Stack

- **Platform**: iOS 18+
- **Language**: Swift 6.2
- **UI**: SwiftUI
- **Data**: SwiftData
- **Architecture**: MVVM

## Design

The app uses a nautical-inspired design system:
- **Navy Primary** (#1E3A5F): Deep navy for primary brand elements
- **Brass Accent** (#C9A227): Aged brass for accent colors
- **Status Colors**: Red for overdue, amber for due soon, green for OK

## Getting Started

1. Open `Quartermaster.xcodeproj` in Xcode 16 or later
2. Select your target device or simulator
3. Build and run

## Project Structure

```
Quartermaster/
├── App/                    # App entry point and root view
├── Design/                 # Theme, colors, typography, components
├── Models/                 # SwiftData models
├── Views/                  # Feature-organized view files
│   ├── Dashboard/
│   ├── Checklists/
│   ├── Systems/
│   ├── Voyages/
│   └── Documents/
├── ViewModels/             # Observable view models
├── Services/               # Business logic services
├── Utilities/              # Extensions and constants
├── Resources/              # Assets and default data
└── Preview Content/        # SwiftUI preview data
```

## License

Private - All rights reserved.

import Foundation

enum Constants {
    enum App {
        static let name = "Quartermaster"
        static let bundleIdentifier = "com.quartermaster.app"
    }

    enum Defaults {
        static let reminderDays = [30, 7]
        static let dueSoonThresholdDays = 30
    }

    enum UserDefaultsKeys {
        static let hasSeededDefaultChecklists = "hasSeededDefaultChecklists"
        static let preferredUnits = "preferredUnits"
    }
}

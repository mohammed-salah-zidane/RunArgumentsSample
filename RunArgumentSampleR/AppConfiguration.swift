//
//  AppConfiguration.swift
//  RunArgumentSampleR
//
//  Created by Mohamed Salah on 21/01/2026.
//

import Foundation

final class AppConfiguration {

    static let shared = AppConfiguration()

    private enum Key {
        static let useMockData = "-useMockData"
        static let resetUserDefaults = "-resetUserDefaults"
        static let disableAnimations = "-disableAnimations"
        static let apiBaseURL = "-apiBaseURL"
        static let enableDebugLogging = "-enableDebugLogging"
        static let skipOnboarding = "-skipOnboarding"
        static let mockUserID = "-mockUserID"
    }

    private init() {
        #if DEBUG
        if shouldResetUserDefaults {
            resetUserDefaults()
        }
        logConfiguration()
        #endif
    }

    // MARK: - Public API

    var useMockData: Bool {
        CommandLine.arguments.contains(Key.useMockData)
    }

    var disableAnimations: Bool {
        CommandLine.arguments.contains(Key.disableAnimations)
    }

    var apiBaseURL: String {
        argument(for: Key.apiBaseURL) ?? "https://api.example.com"
    }

    var skipOnboarding: Bool {
        CommandLine.arguments.contains(Key.skipOnboarding)
    }

    var mockUserID: String? {
        argument(for: Key.mockUserID)
    }

    var isTestingMode: Bool {
        useMockData || ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    // MARK: - Debug

    #if DEBUG
    var enableDebugLogging: Bool {
        CommandLine.arguments.contains(Key.enableDebugLogging)
    }

    func log(_ message: String) {
        guard enableDebugLogging else { return }
        print("[Config] \(message)")
    }
    #else
    func log(_ message: String) {}
    #endif

    // MARK: - Private

    private var shouldResetUserDefaults: Bool {
        CommandLine.arguments.contains(Key.resetUserDefaults)
    }

    private func argument(for key: String) -> String? {
        guard let index = CommandLine.arguments.firstIndex(of: key),
              index + 1 < CommandLine.arguments.count else {
            return nil
        }
        return CommandLine.arguments[index + 1]
    }

    private func resetUserDefaults() {
        guard let bundleID = Bundle.main.bundleIdentifier else { return }
        UserDefaults.standard.removePersistentDomain(forName: bundleID)
        UserDefaults.standard.synchronize()
    }

    private func logConfiguration() {
        guard enableDebugLogging else { return }
        print("""

        Configuration:
        - Mock Data: \(useMockData)
        - Disable Animations: \(disableAnimations)
        - API URL: \(apiBaseURL)
        - Skip Onboarding: \(skipOnboarding)
        - Mock User ID: \(mockUserID ?? "none")

        """)
    }
}

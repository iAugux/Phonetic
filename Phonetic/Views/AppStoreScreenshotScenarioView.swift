// Created by Codex on 11/30/26

#if DEBUG && targetEnvironment(simulator)
import Contacts
import SwiftUI

struct AppStoreScreenshotScenarioView: View {
    @EnvironmentObject private var appState: AppState
    @State private var sampleContact: CNContact?
    @State private var contactLoadError: String?

    private let screen = AppStoreScreenshotFixtures.selectedScreen

    var body: some View {
        Group {
            if let error = appState.screenshotFixturesError ?? contactLoadError {
                ContentUnavailableView("Screenshot Fixture Unavailable", systemImage: "exclamationmark.triangle", description: Text(verbatim: error))
            } else if !appState.screenshotFixturesReady {
                ProgressView("Preparing Screenshot Data")
            } else {
                scenario
            }
        }
        .background(AppColor.pageBackground.ignoresSafeArea())
        .accessibilityIdentifier("app-store-screen-\(screen.rawValue)")
        .task(id: appState.screenshotFixturesReady) {
            guard appState.screenshotFixturesReady, screen == .edit else { return }
            do {
                sampleContact = try AppStoreScreenshotFixtures.sampleContact()
            } catch {
                contactLoadError = error.localizedDescription
            }
        }
    }

    @ViewBuilder private var scenario: some View {
        switch screen {
        case .home:
            MainView()
        case .contacts:
            NavigationStack { WhitelistView() }
        case .search:
            NavigationStack { WhitelistView(initialSearchText: "Lin") }
        case .edit:
            if let sampleContact {
                EditableContactView(contact: sampleContact)
            } else {
                ProgressView("Preparing Contact")
            }
        case .polyphonic:
            PolyphonicView()
        case .whitelist:
            NavigationStack { WhitelistView(initialSegment: 1) }
        }
    }
}
#endif

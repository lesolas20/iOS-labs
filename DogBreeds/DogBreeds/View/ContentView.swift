import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = BreedViewModel()
    @EnvironmentObject private var settings: SettingsViewModel
    @State private var showingSettings = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                inputRow
                notificationWarning
                content
                Spacer(minLength: 0)
            }
            .padding()
            .navigationTitle("Dog Breeds")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gear")
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
                    .environmentObject(settings)
            }
        }
        .navigationViewStyle(.stack)
        // Runs on appear and on every scene phase change, so returning from
        // iOS Settings re-checks the permission.
        .task(id: scenePhase) {
            if scenePhase == .active {
                await viewModel.refreshNotificationPermission()
            }
        }
    }

    private var inputRow: some View {
        HStack {
            TextField("Breed ID (1-600)", text: $viewModel.idText)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)

            Button("Fetch") {
                viewModel.load()
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.parsedID == nil || viewModel.isLoading)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            Text("Enter a breed ID to load its details.")
                .foregroundColor(.secondary)
        case .loading:
            ProgressView()
        case .loaded(let breed):
            BreedDetailView(breed: breed, showDetails: settings.showDetailedInformation)
        case .failed(let message):
            Text(message)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
        }
    }

    @ViewBuilder
    private var notificationWarning: some View {
        if viewModel.notificationsDenied {
            VStack(alignment: .leading, spacing: 8) {
                Text("Notifications are disabled, so you will not be notified when a breed is loaded.")
                    .font(.footnote)

                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                }
                .font(.footnote.bold())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(Color.orange.opacity(0.15))
            .cornerRadius(8)
        }
    }
}

private struct BreedDetailView: View {
    let breed: Breed
    let showDetails: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(breed.name)
                    .font(.title)
                    .bold()

                field("ID", breed.id)

                if showDetails {
                    field("Also known as", breed.altNames)
                    field("Life span", breed.lifeSpan.map { String(localized: "\($0) years") })
                    field("Origin", breed.origin)
                    field("Temperament", breed.temperament)
                }

                field("Description", breed.description)

                if showDetails {
                    field("History", breed.history)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Renders a labeled value, skipping missing or empty values.
    @ViewBuilder
    private func field(_ title: LocalizedStringKey, _ value: String?) -> some View {
        if let value, !value.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
            }
        }
    }
}

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = BreedViewModel()
    @EnvironmentObject private var settings: SettingsViewModel
    @State private var showingSettings = false

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                inputRow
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
                    field("Life span", breed.lifeSpan.map { "\($0) years" })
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
    private func field(_ title: String, _ value: String?) -> some View {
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

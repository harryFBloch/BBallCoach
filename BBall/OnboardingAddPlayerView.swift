import SwiftUI

struct OnboardingAddPlayerView: View {
    @ObservedObject var gameManager: GameManager
    @State private var newPlayerName = ""
    @Environment(\.dismiss) private var dismiss
    @Binding var shouldShowPaywall: Bool
    @Binding var isOnboardingPresented: Bool

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 16) {
                    Text("Build Your Roster")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .themedForeground()
                    
                    Text("Add your players below. You can always add or remove players later.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .themedForeground()
                        .opacity(0.8)
                }
                .padding(.top, 20)
                .padding(.horizontal, 20)
                
                // Add Player Section
                VStack(spacing: 12) {
                    HStack {
                        TextField("Player Name", text: $newPlayerName)
                            .textInputAutocapitalization(.words)
                            .disableAutocorrection(true)
                            .padding()
                            .background(Theme.secondary.opacity(0.2))
                            .cornerRadius(10)
                            .themedForeground()
                        
                        Button("Add") {
                            if !newPlayerName.isEmpty {
                                gameManager.addPlayer(Player(name: newPlayerName))
                                newPlayerName = ""
                            }
                        }
                        .disabled(newPlayerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .padding()
                        .background(Theme.accent)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                
                // Players List
                if !gameManager.players.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Players (\(gameManager.players.count))")
                            .font(.headline)
                            .themedForeground()
                            .padding(.horizontal, 20)
                        
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(gameManager.players) { player in
                                    HStack {
                                        Text(player.name)
                                            .fontWeight(.medium)
                                            .themedForeground()
                                        Spacer()
                                        Button(action: {
                                            if let index = gameManager.players.firstIndex(of: player) {
                                                gameManager.deletePlayer(at: IndexSet(integer: index))
                                            }
                                        }) {
                                            Image(systemName: "trash")
                                                .foregroundColor(.red)
                                        }
                                    }
                                    .padding()
                                    .background(Theme.secondary)
                                    .cornerRadius(10)
                                    .padding(.horizontal, 20)
                                }
                            }
                        }
                    }
                }
                
                Spacer()
                
                // Continue Button
                VStack(spacing: 12) {
                    Button("Continue to App") {
                        shouldShowPaywall = true
                        isOnboardingPresented = false
                        dismiss()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Theme.accent)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .font(.headline)
                    .fontWeight(.semibold)
                    
                    if gameManager.players.isEmpty {
                        Text("Add at least one player to continue")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            .navigationTitle("Welcome!")
            .navigationBarItems(trailing: Button("Cancel") {
                shouldShowPaywall = true
                isOnboardingPresented = false
                dismiss()
            })
        }
        .themedBackground()
    }
}

struct OnboardingAddPlayerView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingAddPlayerView(gameManager: GameManager.shared, shouldShowPaywall: .constant(false), isOnboardingPresented: .constant(true))
    }
}

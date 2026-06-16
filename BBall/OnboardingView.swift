import SwiftUI

struct OnboardingView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var isPresented: Bool
    @Binding var shouldTriggerAddPlayer: Bool
    @Binding var shouldShowPaywall: Bool

    @State private var stepIndex: Int = 0
    @State private var showAddPlayerView = false
    private let totalSteps: Int = 2

    var body: some View {
        ZStack {
            // Background gradient
            Theme.gradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                TabView(selection: $stepIndex) {
                    welcomePage
                        .tag(0)
                    addPlayersPage
                        .tag(1)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: 400)
                
                Spacer()
                
                VStack(spacing: 20) {
                    // Page indicators
                    HStack(spacing: 8) {
                        ForEach(0..<totalSteps, id: \.self) { index in
                            Circle()
                                .fill(index == stepIndex ? Theme.accent : Theme.accent.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .scaleEffect(index == stepIndex ? 1.2 : 1.0)
                                .animation(.easeInOut(duration: 0.3), value: stepIndex)
                        }
                    }
                    
                    actionButton
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .sheet(isPresented: $showAddPlayerView) {
            OnboardingAddPlayerView(gameManager: gameManager, shouldShowPaywall: $shouldShowPaywall, isOnboardingPresented: $isPresented)
        }
    }

    private var welcomePage: some View {
        VStack(spacing: 32) {
            // App icon/logo area
            VStack(spacing: 16) {
                Image(systemName: "basketball.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Theme.accent)
                    .shadow(color: Theme.accent.opacity(0.3), radius: 10, x: 0, y: 5)
                
                Text("BBall")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundColor(.black)
            }
            
            VStack(spacing: 16) {
                Text("Welcome to the future of basketball coaching")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.black)
                
                Text("Track player performance, manage playtime, and unlock insights that help your team win.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.black.opacity(0.8))
                    .padding(.horizontal, 20)
            }
        }
        .padding(.horizontal, 40)
    }

    private var addPlayersPage: some View {
        VStack(spacing: 32) {
            VStack(spacing: 16) {
                Image(systemName: "person.3.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Theme.accent)
                
                Text("Let's build your roster")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
            }
            
            VStack(spacing: 16) {
                Text("Add your players to get started")
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundColor(.black)
                
                Text("You can always add, edit, or remove players later. Let's start with your core team.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.black.opacity(0.8))
                    .padding(.horizontal, 20)
            }
        }
        .padding(.horizontal, 40)
    }

    private var actionButton: some View {
        Button(action: handlePrimaryAction) {
            HStack {
                Text(stepIndex == 0 ? "Get Started" : "Add Players")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.accent)
                
                Image(systemName: stepIndex == 0 ? "arrow.right" : "person.badge.plus")
                    .font(.headline)
                    .foregroundColor(Theme.accent)
            }
            .foregroundColor(Theme.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.black)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
            )
        }
        .scaleEffect(1.0)
        .animation(.easeInOut(duration: 0.1), value: stepIndex)
    }

    private func handlePrimaryAction() {
        if stepIndex == 0 {
            withAnimation(.easeInOut(duration: 0.3)) {
                stepIndex = 1
            }
        } else {
            // Show add player view within onboarding
            showAddPlayerView = true
        }
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(gameManager: GameManager.shared, isPresented: .constant(true), shouldTriggerAddPlayer: .constant(false), shouldShowPaywall: .constant(false))
            .themedBackground()
    }
}

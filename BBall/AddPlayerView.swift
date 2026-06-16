import SwiftUI

struct AddPlayerView: View {
    @ObservedObject var gameManager: GameManager
    @State private var newPlayerName = ""
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationView {
            Form {
                TextField("Player Name", text: $newPlayerName)
                Button("Add Player") {
                    if !newPlayerName.isEmpty {
                        gameManager.addPlayer(Player(name: newPlayerName))
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .foregroundColor(Theme.accent)
            }
            .navigationTitle("Add New Player")
            .navigationBarItems(trailing: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

struct AddPlayerView_Previews: PreviewProvider {
    static var previews: some View {
        AddPlayerView(gameManager: GameManager.shared)
    }
}

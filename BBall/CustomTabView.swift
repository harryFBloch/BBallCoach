import SwiftUI

struct TabItem: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let tag: Int
}

struct CustomTabView<Content: View>: View {
    @Binding var selectedTab: Int
    @State private var selectedTabOffset: [Int: CGFloat] = [:]
    let content: Content
    
    private let tabs = [
        TabItem(icon: "person.3", title: "Players", tag: 0),
        TabItem(icon: "basketball", title: "Games", tag: 1),
        TabItem(icon: "chart.bar", title: "Stats", tag: 2),
        TabItem(icon: "gear", title: "Settings", tag: 3)
    ]
    
    init(selectedTab: Binding<Int>, @ViewBuilder content: () -> Content) {
        self._selectedTab = selectedTab
        self.content = content()
        
        // Hide default tab bar if it appears
        UITabBar.appearance().isHidden = true
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Main content that fills the screen
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.bottom, 100)
            
            // Custom tab bar with separate background at the bottom
            VStack(spacing: 0) {
                HStack {
                    ForEach(tabs) { tab in
                        Spacer()
                        tabButton(tab: tab)
                            .offset(y: selectedTabOffset[tab.tag] ?? 0)
                        Spacer()
                    }
                }
                .padding(.vertical, 12)
                .background(
                    Rectangle()
                        .fill(Theme.primary)
                )
                .frame(maxWidth: .infinity)
            }
            .background(
                Rectangle()
                    .fill(Theme.primary)
                    .frame(height: 80)
                    .offset(y: 55)
            )
            .ignoresSafeArea(edges: .bottom)
        }
        .edgesIgnoringSafeArea(.bottom)
    }
    
    private func tabButton(tab: TabItem) -> some View {
        Button(action: {
            selectedTab = tab.tag
            performBounceAnimation(for: tab.tag)
        }) {
            VStack(spacing: 4) {
                Image(systemName: tab.icon)
                    .font(.system(size: 24, weight: selectedTab == tab.tag ? .bold : .regular))
                Text(tab.title)
                    .font(.caption)
                    .fontWeight(selectedTab == tab.tag ? .bold : .regular)
            }
            .foregroundColor(selectedTab == tab.tag ? Theme.accent : .gray.opacity(0.7))
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(selectedTab == tab.tag ? Theme.accent.opacity(0.15) : Color.clear)
                    .scaleEffect(selectedTab == tab.tag ? 1 : 0.8)
            )
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab == tab.tag)
        }
    }
    
    private func performBounceAnimation(for tag: Int) {
        // Initial quick drop
        withAnimation(.easeIn(duration: 0.15)) {
            selectedTabOffset[tag] = 40 // Drop down fast
        }
        
        // First bounce up
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
                selectedTabOffset[tag] = -20 // Bounce up
            }
        }
        
        // Second drop (smaller)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeIn(duration: 0.15)) {
                selectedTabOffset[tag] = 30 // Drop down again but not as far
            }
        }
        
        // Final bounce and settle
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                selectedTabOffset[tag] = 0 // Return to normal with a slight spring
            }
        }
    }
}

#Preview {
    ContentView()
}

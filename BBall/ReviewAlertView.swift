//
//  ReviewAlertView.swift
//  BBall
//
//  Created by harry bloch on 9/9/24.
//

import Foundation
import SwiftUI
import StoreKit

enum ReviewState {
    case initial, feedback, none
}

struct ReviewAlertView: View {
    
    @Binding var isShowing: Bool
    @State private var reviewState: ReviewState = .initial

    var body: some View {
        Text("")
        .alert(isPresented: $isShowing) {
            switch reviewState {
            case .initial:
                return Alert(title: Text("Enjoying the App?"),
                             primaryButton: .default(Text("Yes"), action: reviewAction),
                             secondaryButton: .destructive(Text("No"), action: feedbackAction))
                
            case .feedback:
                return Alert(title: Text("We Value Your Feedback!"),
                                 message: Text("We're always striving to improve. Your feedback helps us understand what we're doing right and where we can do better. Whether it's something you didn't like or a feature you wish we had, we would love to hear from you."),
                                 primaryButton: .default(Text("Yes"), action: emailAction),
                                 secondaryButton: .destructive(Text("No"), action: noAction))
                
            case .none:
                return Alert(title: Text("")) // Placeholder, should ideally never be shown.
            }
        }
    }
    
    func reviewAction() {
        if let windowScene = UIApplication.shared.windows.first?.windowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
        reviewState = .none
        isShowing = false
    }
    
    func feedbackAction() {
        reviewState = .none // Close current alert
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.reviewState = .feedback // Trigger feedback alert
            self.isShowing = true
        }
    }
    
    func emailAction() {
        let subject = "Feedback for the Area Calculator Floor Planner App".addingPercentEncoding(withAllowedCharacters: .urlHostAllowed)!
        let body = """
        Hello Area Calculator Floor Planner team,

        I wanted to share some feedback on the app:

        1. What do you like about the app?

        2. What do you dislike or find frustrating?

        3. Are there any features you wish the app had?

        4. Do you experience any technical issues? If so, please specify.

        5. Any other suggestions or comments?

        
        """.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed)!
        
        if let url = URL(string: "mailto:blochware.feedback@gmail.com?subject=\(subject)&body=\(body)") {
            UIApplication.shared.open(url)
        }
        reviewState = .none
        isShowing = false
    }

    
    func noAction() {
        reviewState = .none
        isShowing = false
    }
}

struct ReviewAlertView_Previews: PreviewProvider {
    @State static private var showingAlert: Bool = false
    
    static var previews: some View {
        VStack {
            Button("Toggle Alert") {
                showingAlert.toggle()
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            
            ReviewAlertView(isShowing: $showingAlert)
        }
    }
}

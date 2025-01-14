//
//  Paywall.swift
//  BBall
//
//  Created by harry bloch on 1/6/25.
//

import SwiftUI
import StoreKit

var ProductIDS = ["BC0001", "BC0002"]

struct Paywall: View {
    @StateObject private var purchaseManager = PurchaseManager()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        SubscriptionStoreView(productIDs: ProductIDS) {
                VStack(spacing: 16) {
                    HStack {
                        Spacer()
                        
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                        }
                        .buttonStyle(.plain)
                        .padding()
                    }
                    
                    HStack {
                        Text("Go Premium")
                            .font(.largeTitle)
                            .bold()
                        Image(systemName: "crown.fill")
                            .font(.title)
                            .foregroundColor(.yellow)
                    }
                    .padding(.top)

                    Text("Unlock premium to track player Score and unlock more data visualizations")
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 12) {
                        FeatureView(icon: "chart.bar.fill", color: .blue, text: "Track points and score for every player during the game.")
                        FeatureView(icon: "person.3.fill", color: .green, text: "Get detailed player performance insights and playing time analytics.")
                        FeatureView(icon: "star.fill", color: .yellow, text: "Access premium features like score tracking and visualization tools.")
                    }
                    .padding(.top, 8)
                    .font(.body)
                    .foregroundColor(.white)
                }
                .background(.indigo)
            }
            .subscriptionStorePolicyDestination(for: .termsOfService) {
                TermsView()
                    .frame(maxWidth: UIScreen.main.bounds.width)
                    .padding()
            }
            .subscriptionStorePolicyDestination(for: .privacyPolicy) {
                PrivacyView()
                    .frame(maxWidth: UIScreen.main.bounds.width)
                    .padding()
            }
            .subscriptionStorePolicyForegroundStyle(.white)
            .subscriptionStorePickerItemBackground(.thinMaterial)
            .subscriptionStoreControlStyle(.prominentPicker)
            .subscriptionStoreControlBackground(LinearGradient(colors: [.indigo, .black], startPoint: .top, endPoint: .bottom))
            
            .storeButton(.visible, for: .restorePurchases)
            .storeButton(.hidden, for: .cancellation)
            .onInAppPurchaseCompletion { product, result in
                purchaseManager.handlePurchaseCompletion(product: product, result: result)
            }
            .background(.indigo)
        }
    
}

struct FeatureView: View {
    var icon: String
    var color: Color
    var text: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 50, height: 50)
                .foregroundColor(color)
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

class PurchaseManager: ObservableObject {
    @Published var purchasedProductIDs: Set<String> = []
    
    init() {
        // Check for purchased products when the app loads
        checkPurchasedProducts()
    }
    
    func checkPurchasedProducts() {
            Task {
                do {
                    // Fetch all transactions
                    for await result in Transaction.all {
                        switch result {
                        case .verified(let transaction):
                           
                            print("Verified purchase for product ID: \(transaction.productID)")
                            DispatchQueue.main.async {
                                // Add the product ID to purchasedProductIDs
                                self.purchasedProductIDs.insert(transaction.productID)
                                // Set the user as a premium user if the product is in the purchased list
                                if ProductIDS.contains(transaction.productID) {
                                    GameManager.shared.premiumUser = true
                                }
                            }
                        case .unverified:
                            print("Unverified purchase")
                        }
                    }
                } catch {
                    print("Failed to fetch transactions: \(error)")
                }
            }
        }
    
    func handlePurchaseCompletion(product: Product, result: Result<Product.PurchaseResult, any Error>) {
        switch result {
        case .success:
            print("Purchase successful for product ID: \(product.id)")
            DispatchQueue.main.async {
                GameManager.shared.premiumUser = true
                self.purchasedProductIDs.insert(product.id)
            }
        case .failure(let error):
            print("Purchase failed for product ID: \(product.id) with error: \(error)")
        }
    }
}

#Preview {
    Paywall()
}

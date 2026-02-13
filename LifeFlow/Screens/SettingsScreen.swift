//
//  SettingsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 08/01/26.
//

import SwiftUI
import StoreKit

struct SettingsScreen: View {
    @AppStorage("financialCurrency") private var currency: String = "USD"
    @State private var isPremium = false
    @State private var product: Product?
    @State private var isLoading = false
    @State private var showSubscriptionSheet = false
    
    private let productID = SubscriptionsService.shared.premiumAnnualProductID
    
    private let currencies: [String] = [
        "AUD",
        "BRL",
        "EUR",
        "USD"
    ]
    
    var body: some View {
        Form {
            Section {
                Picker("Select your Goals Currency", selection: $currency) {
                    ForEach(currencies, id: \.self) {
                        Text($0)
                            .tag($0)
                    }
                }
                .padding(.vertical, 8)
                .pickerStyle(.menu)
                .tint(.secondary)
            } header: {
                Text("Financial Section")
                    .font(.title)
            }
            
            Section {
                if isLoading {
                    HStack {
                        ProgressView()
                        Text("Loading...")
                            .foregroundStyle(.secondary)
                    }
                } else if isPremium {
                    // Active subscription view
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "crown.fill")
                                .foregroundStyle(.yellow)
                            Text("LifeFlow Premium")
                                .font(.headline)
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        }
                        
                        Text("You have full access to all premium features")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        Button("Manage Subscription") {
                            if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                                UIApplication.shared.open(url)
                            }
                        }
                        .font(.footnote)
                    }
                    .padding(.vertical, 8)
                    
                } else {
                    // Not subscribed view
                    Button {
                        showSubscriptionSheet = true
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Image(systemName: "crown.fill")
                                        .foregroundStyle(.yellow)
                                    Text("LifeFlow Premium - Annual")
                                        .font(.headline)
                                }
                                
                                Text("Full access to all premium features for 1 year")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                
                                if let product = product {
                                    Text(product.displayPrice + " per year")
                                        .font(.subheadline)
                                        .foregroundStyle(.primary)
                                        .padding(.top, 4)
                                }
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                                .font(.caption)
                        }
                    }
                    .padding(.vertical, 8)
                    .buttonStyle(.plain)
                    
                    Button("Restore Purchases") {
                        Task {
                            await restorePurchases()
                        }
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
            } header: {
                Text("Premium Subscriptions")
                    .font(.title)
            }
        }
        .navigationTitle("Settings")
        .sheet(isPresented: $showSubscriptionSheet) {
            SubscriptionView()
        }
        .task {
            await loadSubscriptionStatus()
        }
    }
    
    // MARK: - Methods
    private func loadSubscriptionStatus() async {
        isLoading = true
        defer { isLoading = false }
        
        // Check subscription status
        isPremium = await SubscriptionsService.shared.isPremiumAnnualActive()
        
        // Load product info if not premium
        if !isPremium {
            do {
                let products = try await Product.products(for: [productID])
                product = products.first
            } catch {
                print("Error loading product: \(error)")
            }
        }
    }
    
    private func restorePurchases() async {
        do {
            try await AppStore.sync()
            await loadSubscriptionStatus()
        } catch {
            print("Error restoring purchases: \(error)")
        }
    }
}

#Preview {
    SettingsScreen()
}

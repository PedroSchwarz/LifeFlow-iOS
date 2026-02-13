//
//  SubscriptionsSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 13/02/26.
//
import SwiftUI
import StoreKit

struct SubscriptionView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var product: Product?
    @State private var isPurchasing = false
    @State private var errorMessage: String?
    @State private var showError = false
    
    private let productID = SubscriptionsService.shared.premiumAnnualProductID
    
    var body: some View {
        NavigationView {
            ZStack {
                if let product = product {
                    subscriptionContent(for: product)
                } else {
                    ProgressView("Loading...")
                }
            }
            .navigationTitle("Premium Subscription")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem {
                    Button(role: .close) { dismiss() }
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage ?? "Something went wrong. Please try again later.")
            }
        }
        .task {
            await loadProduct()
        }
    }
    
    @ViewBuilder
    private func subscriptionContent(for product: Product) -> some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 12) {
                Image(.lifeFlow)
                
                Text("LifeFlow Premium")
                    .font(.title.bold())
                
                Text("You have full access to all premium features for 1 year.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top)
            
            // Features
            VStack(alignment: .leading, spacing: 16) {
                FeatureRow(icon: "checkmark.circle.fill", text: "Create as many Life Goals as you want.", color: .green)
                FeatureRow(icon: "star.fill", text: "Unlock Goods and Skills micro goals.", color: .yellow)
                FeatureRow(icon: "brain.fill", text: "Use AI to generate goals suggestions for you.", color: .pink)
                FeatureRow(icon: "arrow.trianglehead.2.clockwise.rotate.90.icloud.fill", text: "Sync your data with iCloud.", color: .blue)
                FeatureRow(icon: "bolt.fill", text: "No adds or interruptions.", color: .red)
            }
            
            Spacer()
            
            // Pricing
            VStack(spacing: 8) {
                Text(product.displayPrice)
                    .font(.system(size: 48, weight: .bold))
                
                Text("per year")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                if let monthlyPrice = calculateMonthlyPrice(from: product.price) {
                    Text("Only \(monthlyPrice)/month")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }
            
            // Purchase Button
            Button {
                Task {
                    await purchase(product)
                }
            } label: {
                if isPurchasing {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Subscribe now")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.glassProminent)
            .disabled(isPurchasing)
            
            // Terms
            VStack(spacing: 4) {
                Text("Auto-renews annually")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                
                Button("Restore Purchases") {
                    Task {
                        await restorePurchases()
                    }
                }
                .font(.caption)
            }
        }
        .padding(.horizontal)
    }
    
    // MARK: - Methods
    
    private func loadProduct() async {
        do {
            let products = try await Product.products(for: [productID])
            product = products.first
        } catch {
            errorMessage = "Unable to load subscriptions at the moment. Please, try again later."
            showError = true
        }
    }
    
    private func purchase(_ product: Product) async {
        isPurchasing = true
        defer { isPurchasing = false }
        
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    // Grant access to premium features
                    await transaction.finish()
                    dismiss()
                    
                case .unverified:
                    errorMessage = "The purchase could not be verified"
                    showError = true
                }
                
            case .userCancelled:
                // User cancelled, do nothing
                break
                
            case .pending:
                errorMessage = "Purchase pending. Please wait for approval"
                showError = true
                
            @unknown default:
                break
            }
        } catch {
            errorMessage = "Purchase error: \(error.localizedDescription)"
            showError = true
        }
    }
    
    private func restorePurchases() async {
        do {
            try await AppStore.sync()
            
            // Check if subscription is active after restore
            let isActive = await SubscriptionsService.shared.isPremiumAnnualActive()
            if isActive {
                dismiss()
            } else {
                errorMessage = "No purchases found to restore"
                showError = true
            }
        } catch {
            errorMessage = "Restore error: \(error.localizedDescription)"
            showError = true
        }
    }
    
    private func calculateMonthlyPrice(from annualPrice: Decimal) -> String? {
        let monthlyPrice = annualPrice / 12
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: monthlyPrice as NSNumber)
    }
}

// MARK: - Feature Row

struct FeatureRow: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            
            Text(text)
                .font(.body)
                .lineLimit(3)
            
            Spacer()
        }
    }
}

// MARK: - Preview

#Preview {
    SubscriptionView()
}

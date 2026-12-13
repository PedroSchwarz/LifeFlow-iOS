//
//  SubscriptionsSheet.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 13/02/26.
//
import SwiftUI
import StoreKit

struct SubscriptionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var priceFontSize: CGFloat = 48
    @Bindable private var subscriptionService = SubscriptionsService.shared
    @State private var isPurchasing = false
    @State private var errorMessage: String?
    @State private var showError = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                if let product = subscriptionService.product {
                    subscriptionContent(for: product)
                } else {
                    VStack(spacing: 12) {
                        ProgressView("Loading...")
                        
                        Text("Unable to load subscription. Please try again.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        Button("Retry") {
                            Task {
                                await subscriptionService.loadProduct()
                            }
                        }
                    }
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
            if subscriptionService.product == nil {
               await subscriptionService.loadProduct()
            }
        }
    }
    
    @ViewBuilder
    private func subscriptionContent(for product: Product) -> some View {
        ScrollView {
            LazyVStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    Image(.lifeFlow)
                        .accessibilityHidden(true)
                    
                    Text("LifeFlow Premium")
                        .font(.title.bold())
                        .accessibilityAddTraits(.isHeader)
                    
                    Text("You have full access to all premium features for 1 year.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top)
                
                // Features
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(Color.places.opacity(0.2))
                        .frame(width: 175, height: 175)
                        .blur(radius: 10)
                        .offset(x: -75)
                        .phaseAnimator(reduceMotion ? [false] : [false, true]) { content, phase in
                            content
                                .scaleEffect(phase ? 1.15 : 0.95)
                                .offset(
                                    x: phase ? -55 : -75,
                                    y: phase ? -75 : -95
                                )
                        } animation: { phase in
                                .easeInOut(duration: 10)
                        }
                    
                    Circle()
                        .fill(Color.financial.opacity(0.5))
                        .frame(width: 150, height: 150)
                        .blur(radius: 10)
                        .offset(y: 100)
                        .phaseAnimator(reduceMotion ? [false] : [false, true]) { content, phase in
                            content
                                .scaleEffect(phase ? 1.15 : 0.95)
                                .offset(
                                    x: phase ? -55 : -75,
                                    y: phase ? -75 : -95
                                )   
                        } animation: { phase in
                                .easeInOut(duration: 10)
                        }
                    
                    Circle()
                        .fill(Color.goods.opacity(0.5))
                        .frame(width: 200, height: 200)
                        .blur(radius: 10)
                        .offset(x: -50, y: 220)
                        .phaseAnimator(reduceMotion ? [false] : [false, true]) { content, phase in
                            content
                                .scaleEffect(phase ? 1.15 : 0.95)
                                .offset(
                                    x: phase ? -55 : -75,
                                    y: phase ? -75 : -95
                                )
                        } animation: { phase in
                                .easeInOut(duration: 10)
                        }
                    
                    Circle()
                        .fill(Color.career.opacity(0.5))
                        .frame(width: 150, height: 150)
                        .blur(radius: 10)
                        .offset(x: 30, y: 250)
                        .phaseAnimator(reduceMotion ? [false] : [false, true]) { content, phase in
                            content
                                .scaleEffect(phase ? 1.15 : 0.95)
                                .offset(
                                    x: phase ? -55 : -75,
                                    y: phase ? -75 : -95
                                )
                        } animation: { phase in
                                .easeInOut(duration: 10)
                        }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        FeatureRow(
                            icon: "infinity",
                            text: String(localized: ".unlimitedGoals", defaultValue: "Create unlimited Life and Micro Goals and track your progress"),
                            color: .purple
                        )
                        FeatureRow(
                            icon: "checkmark.circle",
                            text: String(localized: ".completeGoals", defaultValue: "Complete Life Goals to mark your achievements and stay motivated."),
                            color: .green
                        )
                        FeatureRow(
                            icon: "star.fill",
                            text: String(localized: ".unlockGoodsAndSkills", defaultValue: "Unlock Goods and Skills micro-goals for detailed planning"),
                            color: .yellow
                        )
                        FeatureRow(
                            icon: "brain.fill",
                            text: String(localized: ".getAiPoweredSuggestions", defaultValue: "Get AI-powered goal suggestions tailored to your journey"),
                            color: .pink
                        )
                        FeatureRow(
                            icon: "map",
                            text: String(localized: ".generateItinerary", defaultValue: "Create personalized, detailed itineraries for any destination. Plan smarter, customize freely, and share effortlessly."),
                            color: .indigo
                        )
                        FeatureRow(
                            icon: "magnifyingglass",
                            text: String(localized: ".quickSearchLifeGoals", defaultValue: "Quick search goals to find exactly what you're looking for"),
                            color: .blue
                        )
                    }
                    .padding(16)
                    .glassEffect(.regular, in: .rect(cornerRadius: 8))
                    .clipShape(.rect(cornerRadius: 8))
                }
                
                VStack(spacing: 4) {
                    Text("By subscribing, you agree to our")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    HStack(spacing: 4) {
                        Link("Terms of Use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                        
                        Text("and")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        Link("Privacy Policy", destination: URL(string: "https://sites.google.com/view/lifeflow-goals-privacy-policy/home")!)
                    }
                    .font(.subheadline)
                }
                
                Spacer()
                
                // Pricing
                VStack(spacing: .zero) {
                    Text(product.displayPrice)
                        .font(.system(size: priceFontSize, weight: .bold))
                    
                    Text("1-year subscription")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    
                    Text("Only \(monthlyPrice(for: product))/month")
                        .font(.caption)
                        .foregroundStyle(.green)
                        .padding(.top, 16)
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
                .sensoryFeedback(.impact(weight: .medium), trigger: isPurchasing) { _, isPurchasing in
                    isPurchasing
                }
                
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
        .scrollIndicators(.hidden)
    }
    
    // MARK: - Methods
    
    private func purchase(_ product: Product) async {
        isPurchasing = true
        defer { isPurchasing = false }
        
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    await transaction.finish()
                    
                    Task {
                        await subscriptionService.checkSubscriptionStatus()
                    }
                    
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
            try await subscriptionService.restorePurchases()
            
            // Check if subscription is active after restore
            if subscriptionService.isPremium {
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
    
    private func monthlyPrice(for product: Product) -> String {
        (product.price / 12).formatted(product.priceFormatStyle)
    }
}

// MARK: - Feature Row

struct FeatureRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .resizable()
                .scaledToFit()
                .frame(width: 18)
                .foregroundStyle(color)
                .accessibilityHidden(true)
            
            Text(text)
                .font(.callout)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 3)
            
            Spacer()
        }
    }
}

// MARK: - Preview

#Preview {
    SubscriptionSheet()
}

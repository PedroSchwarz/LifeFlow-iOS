//
//  SettingsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 08/01/26.
//

import SwiftUI
import StoreKit
import SwiftData

struct SettingsScreen: View {
    @Environment(\.openURL) var openURL
    @Environment(\.modelContext) private var modelContext
    @AppStorage("financialCurrency") private var currency: String = "USD"
    @AppStorage("dueDateReminders") private var dueDateReminders: Bool = true
    
    let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    @State private var showTutorial: Bool = false
    @State private var showPremiumTutorial: Bool = false
    @State private var showSubscriptionSheet:Bool = false
    
    private let currencies = Locale.commonISOCurrencyCodes.sorted()

    var body: some View {
        NavigationStack {
            TabViewBackground {
                Form {
                    Section {
                        Picker(selection: $currency) {
                            ForEach(currencies, id: \.self) {
                                Text($0)
                                    .tag($0)
                            }
                        } label: {
                            Text("Displayed Currency")
                        }
                        .pickerStyle(.menu)
                        .tint(.secondary)
                    } header: {
                        Text("Customizations")
                            .font(.title)
                    }
                    
                    Section {
                        Toggle("Due Date Reminders", isOn: $dueDateReminders)
                            .onChange(of: dueDateReminders) {
                                Task {
                                    await GoalRemindersService.shared.sync(
                                        context: modelContext,
                                        enabled: dueDateReminders,
                                        requestPermission: true
                                    )
                                }
                            }
                    } header: {
                        Text("Reminders")
                            .font(.title)
                    } footer: {
                        Text("Get a heads-up 30 days before and on the target date of each micro goal.")
                    }
                    
                    Section {
                        Button {
                            if let url = URL(string: "https://apps.apple.com/br/app/clearflow-tasks-focus/id6761635076?l=en-GB") {
                                openURL(url)
                            }
                        } label: {
                            Text("Try our new minimalist tasks app!")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(.isLink)
                    } header: {
                        Text("ClearFlow App")
                            .font(.title)
                    }
                    
//                    Section {
//                        if subscriptionService.isLoading {
//                            HStack {
//                                ProgressView()
//                                Text("Loading...")
//                                    .foregroundStyle(.secondary)
//                            }
//                        } else if subscriptionService.isPremium {
//                            // Active subscription view
//                            VStack(alignment: .leading, spacing: 12) {
//                                HStack {
//                                    Text("LifeFlow Premium")
//                                        .font(.headline)
//                                    Spacer()
//                                    Image(systemName: "checkmark.circle.fill")
//                                        .foregroundStyle(.green)
//                                }
//                                
//                                Text("You have full access to all premium features")
//                                    .font(.caption)
//                                    .foregroundStyle(.secondary)
//                            }
//                            .padding(.vertical, 8)
//                            
//                            Button("Manage Subscription") {
//                                if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
//                                    UIApplication.shared.open(url)
//                                }
//                            }
//                            .font(.footnote)
//                            
//                        } else {
//                           // Not subscribed view
//                            VStack(alignment: .leading, spacing: 6) {
//                                HStack {
//                                    Image(systemName: "crown.fill")
//                                        .foregroundStyle(.yellow)
//                                    Text("LifeFlow Premium - Annual")
//                                        .font(.headline)
//                                }
//                                
//                                Text("Full access to all premium features for 1 year")
//                                    .font(.caption)
//                                    .foregroundStyle(.secondary)
//                                
//                                if let product = subscriptionService.product {
//                                    Text(product.displayPrice + " per year")
//                                        .font(.subheadline)
//                                        .foregroundStyle(.primary)
//                                        .padding(.top, 4)
//                                }
//                                
//                                Button("Tap to check benefits") {
//                                    showSubscriptionSheet = true
//                                }
//                                .padding(.top, 8)
//                                .font(.callout)
//                            }
//                            .padding(.vertical, 8)
//                            
//                            Button("Restore Purchases") {
//                                Task {
//                                    try? await subscriptionService.restorePurchases()
//                                }
//                            }
//                            .font(.footnote)
//                        }
//                    } header: {
//                        Text("Subscriptions")
//                            .font(.title)
//                    }
                    
                    Section {
                        Button {
                            if let url = URL(string: "https://apps.apple.com/br/app/lifeflow-life-goals-builder/id6757645708?l=en-GB") {
                                openURL(url)
                            }
                        } label: {
                            Text("Rate us on the App Store")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(.isLink)
                    } header: {
                        Text("Support the App")
                            .font(.title)
                    }
                    
                    Section {
                        Button {
                            showTutorial = true
                        } label: {
                            Text("App Tutorial")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        
                        if subscriptionService.isPremium {
                            Button {
                                showPremiumTutorial = true
                            } label: {
                                Text("Premium Tutorial")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        Text("Tutorials")
                            .font(.title)
                    }
                    
                    VStack {
                        Text("Crafted by Schwarz Software Solutions")
                            .font(.caption)
                            .padding(.top)
                        
                        Text("App Version \(appVersion ?? "1.0.0")")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }
                .scrollIndicators(.hidden)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
        }
        .sheet(isPresented: $showSubscriptionSheet) {
            SubscriptionSheet()
        }
        .tutorialCover(isPresented: $showTutorial) {
            TutorialScreen(showActions: false)
        }
        .tutorialCover(isPresented: $showPremiumTutorial) {
            PremiumTutorialScreen(showActions: false)
        }
    }
}

#Preview {
    NavigationStack {
        SettingsScreen()
    }
}

//
//  SettingsScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 08/01/26.
//

import SwiftUI

struct SettingsScreen: View {
    @AppStorage("financialCurrency") private var currency: String = "USD"
    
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
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    SettingsScreen()
}

//
//  CurrencyText.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 09/01/26.
//

import SwiftUI

struct CurrencyText: View {
    @AppStorage("financialCurrency") private var currency: String = "USD"
    @AppStorage("privacyMode") private var privacyMode: Bool = false
    
    let amount: Decimal
    let font: Font?
    
    var body: some View {
        Text(amount, format: .currency(code: currency))
            .font(font)
            .redacted(reason: privacyMode ? .placeholder : .privacy)
            .animation(.snappy, value: privacyMode)
            .accessibilityLabel(
                privacyMode
                    ? String(localized: ".amountHidden", defaultValue: "Amount hidden")
                    : amount.formatted(.currency(code: currency))
            )
    }
}

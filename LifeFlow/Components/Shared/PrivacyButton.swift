//
//  PrivacyToolbarItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 09/01/26.
//

import SwiftUI

struct PrivacyButton: View {
    @AppStorage("privacyMode") private var privacyMode: Bool = false
    
    var body: some View {
        Button {
            privacyMode.toggle()
        } label: {
            Label(
                privacyMode
                    ? String(localized: ".showAmounts", defaultValue: "Show Amounts")
                    : String(localized: ".hideAmounts", defaultValue: "Hide Amounts"),
                systemImage: privacyMode ? "eye" : "eye.slash"
            )
            .contentTransition(.symbolEffect(.replace))
        }
        .labelStyle(.iconOnly)
    }
}

#Preview {
    PrivacyButton()
}

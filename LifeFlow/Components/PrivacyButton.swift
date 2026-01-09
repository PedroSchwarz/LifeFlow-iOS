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
            Image(systemName: privacyMode ? "eye" : "eye.slash")
                .contentTransition(.symbolEffect(.replace))
        }
    }
}

#Preview {
    PrivacyButton()
}

//
//  AIButton.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 15/02/26.
//

import SwiftUI

struct AIButton: View {
    let onPressed: () -> Void
    
    var body: some View {
        Button(
            String(localized: ".aiSuggestions", defaultValue: "AI Suggestions"),
            systemImage: "sparkles",
            action: onPressed
        )
        .labelStyle(.iconOnly)
    }
}

#Preview {
    AIButton { }
}

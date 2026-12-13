//
//  EditGoalButton.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 11/01/26.
//

import SwiftUI

struct EditGoalButton: View {
    let onPressed: () -> Void
    
    var body: some View {
        Button(
            String(localized: ".edit", defaultValue: "Edit"),
            systemImage: "pencil",
            action: onPressed
        )
        .labelStyle(.iconOnly)
        .tint(.blue)
    }
}

#Preview {
    EditGoalButton { }
}

//
//  LifeGoalLinkButton.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 11/01/26.
//

import SwiftUI

struct LifeGoalLinkButton: View {
    let onPressed: () -> Void
    
    var body: some View {
        Button {
            onPressed()
        } label: {
            Image(systemName: "staroflife")
        }
        .tint(.app)
    }
}

#Preview {
    LifeGoalLinkButton { }
}

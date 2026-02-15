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
        Button {
            onPressed()
        } label: {
            Image(systemName: "sparkles")
        }
    }
}

#Preview {
    AIButton { }
}

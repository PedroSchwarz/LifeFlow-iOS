//
//  MicroGoalBox.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct MicroGoalBox: View {
    let title: String
    let subtitle: String
    let color: Color
    let onNavigate: () -> Void
    
    var body: some View {
        Button {
            onNavigate()
        } label: {
            VStack(alignment: .leading) {
                Text(title)
                    .font(.title2)
                
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(8)
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
            .background(color.gradient.opacity(0.5))
            .clipShape(.rect(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .glassEffect(in: .rect(cornerRadius: 8))
    }
}

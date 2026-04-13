//
//  LifeGoalActions.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 07/01/26.
//

import SwiftUI

struct LifeGoalActions: View {
    let onDelete: () -> Void
    let onToggleSelection: (() -> Void)?
    let isSelecing: Bool
    let canSelect: Bool
    
    var body: some View {
        HStack {
            Button {
                onDelete()
            } label: {
                Image(systemName: "trash")
                    .padding(8)
                    .contentShape(.circle)
            }
            .buttonBorderShape(.circle)
            .buttonStyle(.glass)
            .tint(.red)
            
            if canSelect {
                Button {
                    onToggleSelection?()
                } label: {
                    Image(systemName: "plus")
                        .padding(8)
                        .contentShape(.circle)
                        .rotationEffect(.degrees(isSelecing ? -135 : 0))
                        .animation(.linear, value: isSelecing)
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.glass)
            }
        }
    }
}

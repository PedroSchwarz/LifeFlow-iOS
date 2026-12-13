//
//  CareerItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct CareerItem: View {
    let career: CareerGoal
    let isLocked: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if isLocked == false {
                MicroGoalItemHeader(
                    dueDate: career.dueDate,
                    isLinked: career.isLinked,
                    aiGenerated: career.aiGenerated
                )
            }
            
            Text(career.title)
                .font(.title)
            
            if isLocked == false, career.notes.isEmpty == false {
                Text(career.notes)
                    .foregroundStyle(.secondary)
            }
            
            HStack {
                if career.companyName.isEmpty == false {
                    Text(career.companyName)
                        .font(.subheadline)
                        .bold()
                }
                
                Spacer(minLength: 16)
                
                if isLocked == false {
                    Text("**\(career.companySize.value)** Size")
                        .font(.subheadline)
                }
            }
            .padding(.vertical, 8)
        }
        .disabled(isLocked)
        .opacity(isLocked ? 0.5 : 1)
        .if(isLocked) {
            $0.overlay(alignment: .topTrailing, content: {
                Image(systemName: "lock")
                    .foregroundStyle(.goods)
                    .accessibilityLabel(String(localized: ".locked", defaultValue: "Locked"))
            })
        }
        .accessibilityElement(children: .combine)
    }
}

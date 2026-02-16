//
//  CareerItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct CareerItem: View {
    let career: CareerGoal
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MicroGoalItemHeader(
                dueDate: career.dueDate,
                isLinked: career.isLinked,
                aiGenerated: career.aiGenerated
            )
            
            Text(career.title)
                .font(.title)
            
            if career.notes.isEmpty == false {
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
                
                Text("**\(career.companySize.value)** Size")
                    .font(.subheadline)
            }
            .padding(.vertical, 8)
        }
    }
}

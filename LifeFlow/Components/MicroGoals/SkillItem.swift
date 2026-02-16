//
//  SkillItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct SkillItem: View {
    let skill: SkillGoal
    let collapsed: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MicroGoalItemHeader(
                dueDate: skill.dueDate,
                isLinked: skill.isLinked,
                aiGenerated: skill.aiGenerated
            )
            
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    if collapsed == false {
                        Text(skill.name)
                            .font(.largeTitle)
                    } else {
                        Text(skill.name)
                            .font(.title)
                    }
                    
                    Text(skill.expectedOutcome)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    if skill.notes.isEmpty == false {
                        Text(skill.notes)
                            .foregroundStyle(.secondary)
                    }
                    
                    if collapsed == false {
                        GoalImagePreview(data: skill.image, maxHeight: .infinity)
                    }
                }
                
                Spacer()
                
                if collapsed {
                    if let data = skill.image, let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable()
                            .frame(width: 80, height: 80)
                            .clipShape(.circle)
                    }
                }
            }
        }
    }
}

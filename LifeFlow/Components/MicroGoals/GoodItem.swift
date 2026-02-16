//
//  GoodItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct GoodItem: View {
    let good: GoodGoal
    let collapsed: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MicroGoalItemHeader(
                dueDate: good.dueDate,
                isLinked: good.isLinked,
                aiGenerated: good.aiGenerated
            )
            
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    if collapsed == false {
                        Text(good.name)
                            .font(.largeTitle)
                    } else {
                        Text(good.name)
                            .font(.title)
                    }
                    
                    CurrencyText(amount: good.price, font: .headline)
                    
                    if good.notes.isEmpty == false {
                        Text(good.notes)
                            .foregroundStyle(.secondary)
                    }
                    
                    if collapsed == false {
                        GoalImagePreview(data: good.image, maxHeight: .infinity)
                    }
                }
                
                Spacer()
                
                if collapsed {
                    if let data = good.image, let image = UIImage(data: data) {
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

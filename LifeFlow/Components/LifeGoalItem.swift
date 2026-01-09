//
//  LifeGoalItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 07/01/26.
//

import SwiftUI

struct LifeGoalItem: View {
    let goal: LifeGoal
    let onPressed: () -> Void
    let onEdit: () -> Void
    
    var body: some View {
        Button {
            onPressed()
        } label: {
            HStack(spacing: 20) {
                GoalTimeline(centered: false, color: .app)
                
                VStack(alignment: .leading) {
                    HStack(spacing: 4) {
                        Text("From")
                        Text(goal.startDate, format: .dateTime.month().year())
                            .bold()
                        Text("to")
                        Text(goal.endDate, format: .dateTime.month().year())
                            .bold()
                    }
                    .font(.headline)
                    .foregroundStyle(.secondary)
                    
                    if let place = goal.place {
                        Text(place.name)
                            .font(.title)
                            .bold()
                    } else if let career = goal.career {
                        Text(career.title)
                            .font(.title)
                            .bold()
                    } else if let financial = goal.financial {
                        CurrencyText(amount: financial.income, font: .title)
                            .bold()
                    } else {
                        HStack {
                            if goal.goods.isEmpty == false {
                                Text("Goods")
                            }
                            
                            if goal.goods.isEmpty == false && goal.skills.isEmpty == false {
                                Text("**+**")
                            }
                            
                            if goal.skills.isEmpty == false {
                                Text("Skills")
                            }
                        }
                        .font(.title)
                    }
                    
                    if goal.place != nil, let career = goal.career {
                        Text(career.title)
                            .font(.title2)
                    } else if goal.place == nil, goal.career != nil, let financial = goal.financial {
                        CurrencyText(amount: financial.income, font: .title2)
                    } else if goal.place != nil, goal.career == nil, let financial = goal.financial {
                        CurrencyText(amount: financial.income, font: .title2)
                    }
                    
                    if goal.place != nil, goal.career != nil, let financial = goal.financial {
                        CurrencyText(amount: financial.income, font: .title3)
                    } else if goal.place != nil, goal.career != nil, goal.financial == nil {
                        Spacer(minLength: 32)
                        
                        HStack {
                            if goal.goods.isEmpty == false {
                                Text("Goods")
                            }
                            
                            if goal.goods.isEmpty == false && goal.skills.isEmpty == false {
                                Text("**+**")
                            }
                            
                            if goal.skills.isEmpty == false {
                                Text("Skills")
                            }
                        }
                        .font(.title3)
                    } else if goal.place == nil, goal.career != nil, goal.financial != nil {
                        Spacer(minLength: 32)
                        
                        HStack {
                            if goal.goods.isEmpty == false {
                                Text("Goods")
                            }
                            
                            if goal.goods.isEmpty == false && goal.skills.isEmpty == false {
                                Text("**+**")
                            }
                            
                            if goal.skills.isEmpty == false {
                                Text("Skills")
                            }
                        }
                        .font(.title3)
                    }
                    
                    if goal.place != nil, goal.career != nil, goal.financial != nil {
                        Spacer(minLength: 32)
                        
                        HStack {
                            if goal.goods.isEmpty == false {
                                Text("Goods")
                            }
                            
                            if goal.goods.isEmpty == false && goal.skills.isEmpty == false {
                                Text("**+**")
                            }
                            
                            if goal.skills.isEmpty == false {
                                Text("Skills")
                            }
                        }
                    } else if goal.place == nil, goal.career == nil, goal.financial != nil {
                        Spacer(minLength: 32)
                        
                        HStack {
                            if goal.goods.isEmpty == false {
                                Text("Goods")
                            }
                            
                            if goal.goods.isEmpty == false && goal.skills.isEmpty == false {
                                Text("**+**")
                            }
                            
                            if goal.skills.isEmpty == false {
                                Text("Skills")
                            }
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: 200, alignment: .topLeading)
                .background {
                    if let place = goal.place, let image = place.image {
                        ZStack {
                            GoalImagePreview(data: image, maxHeight: 200)
                            
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.background.opacity(0.6))
                        }
                    } else {
                        let goalColor = if goal.career != nil {
                            Color.career
                        } else if goal.financial != nil {
                            Color.financial
                        } else if goal.goods.isEmpty == false {
                            Color.goods
                        } else {
                            Color.skills
                        }
                        
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            goalColor,
                                            Color.app
                                        ],
                                       startPoint: .topLeading,
                                       endPoint: .bottomTrailing
                                      )
                                )
                                .frame(maxWidth: .infinity, maxHeight: 200)
                            
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.background.opacity(0.6))
                        }
                    }
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .leading) {
            Button {
                onEdit()
            } label: {
                Image(systemName: "pencil")
            }
            .tint(.blue)
        }
    }
}

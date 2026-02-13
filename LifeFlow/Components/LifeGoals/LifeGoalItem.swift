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
    let onToggleComplete: () -> Void
    
    var body: some View {
        Button {
            onPressed()
        } label: {
            HStack(spacing: 20) {
//                VStack {
//                    if goal.completed {
//                        Spacer()
//                    }
//                    
//                    Circle()
//                        .fill(goal.completed ? .green : .clear)
//                        .overlay(
//                            Circle()
//                                .stroke(.app, lineWidth: 2)
//                                .opacity(goal.completed ? 0 : 1)
//                        )
//                        .frame(width: 10, height: 10)
//                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: goal.completed)
//                    
//                    RoundedRectangle(cornerRadius: 8)
//                        .fill(.app.opacity(0.5))
//                        .frame(maxWidth: 2, maxHeight: goal.completed ? 0 : .infinity)
//                        .animation(.easeInOut(duration: 0.3).delay(0.2), value: goal.completed)
//                    
//                    if goal.completed {
//                        Spacer()
//                    }
//                }
                
                VStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.green.opacity(0.5))
                        .frame(maxWidth: 2, maxHeight: goal.completed ? .infinity : 0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7), value: goal.completed)
                    
                    Circle()
                        .fill(goal.completed ? .green : .clear)
                        .overlay(
                            Circle()
                                .stroke(.app, lineWidth: 2)
                                .opacity(goal.completed ? 0 : 1)
                        )
                        .frame(width: 10, height: 10)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: goal.completed)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.app.opacity(0.5))
                        .frame(maxWidth: 2, maxHeight: goal.completed ? 0 : .infinity)
                        .animation(.easeInOut(duration: 0.4), value: goal.completed)
                }
                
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
                    
                    
                    // Primary content (title-sized)
                    primaryContent
                    
                    // Secondary content (title2-sized)
                    secondaryContent
                    
                    // Tertiary content (title3-sized or with spacer)
                    tertiaryContent
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: 300, alignment: .topLeading)
                .background {
                    if let place = goal.place, let image = place.image {
                        ZStack {
                            GoalImagePreview(data: image, maxHeight: 300)
                            
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.black.opacity(0.6))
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
                                .fill(.black.opacity(0.2))
                        }
                    }
                }
                .clipShape(.rect(cornerRadius: 8))
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .leading) {
            Button {
                onToggleComplete()
            } label: {
                Image(systemName: goal.completed ? "arrow.uturn.backward" : "checkmark")
                    .contentTransition(.symbolEffect(.replace))
            }
            .tint(goal.completed ? .orange : .green)
            
            Button {
                onEdit()
            } label: {
                Image(systemName: "pencil")
            }
            .tint(.blue)
        }
        .overlay(alignment: .topTrailing, content: {
            Image(systemName: "checkmark.seal.fill")
                .padding()
                .foregroundStyle(.goods)
                .background {
                    Circle()
                        .fill(.white)
                        .frame(width: 12, height: 12)
                }
                .scaleEffect(goal.completed ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.3).delay(0.7), value: goal.completed)
        })
        .colorScheme(.dark)
    }
    
    @ViewBuilder
    private var primaryContent: some View {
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
            goodsAndSkills(font: .title)
        }
    }
    
    @ViewBuilder
    private var secondaryContent: some View {
        if goal.place != nil, let career = goal.career {
            Text(career.title)
                .font(.title2)
        } else if goal.place == nil, goal.career != nil, let financial = goal.financial {
            CurrencyText(amount: financial.income, font: .title2)
        } else if goal.place != nil, goal.career == nil, let financial = goal.financial {
            CurrencyText(amount: financial.income, font: .title2)
        }
    }
    
    @ViewBuilder
    private var tertiaryContent: some View {
        let hasPlace = goal.place != nil
        let hasCareer = goal.career != nil
        let hasFinancial = goal.financial != nil
        
        let showsGoodsAndSkills = (hasPlace && hasCareer) ||
        (hasCareer && hasFinancial) ||
        (hasPlace && hasFinancial) ||
        (!hasPlace && !hasCareer && hasFinancial) ||
        (hasPlace && !hasCareer && !hasFinancial)
        
        if hasPlace && hasCareer && hasFinancial {
            CurrencyText(amount: goal.financial!.income, font: .title3)
            
            if goal.goods.isEmpty == false || goal.skills.isEmpty == false {
                Spacer(minLength: 32)
                goodsAndSkills(font: .title3)
            }
        } else if showsGoodsAndSkills {
            Spacer(minLength: 32)
            goodsAndSkills(font: .title3)
        }
    }
    
    @ViewBuilder
    private func goodsAndSkills(font: Font) -> some View {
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
        .font(font)
    }
}

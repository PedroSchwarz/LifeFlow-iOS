//
//  LifeGoalDetailsHeader.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 11/01/26.
//

import SwiftUI

struct LifeGoalDetailsHeader: View {
    let goal: LifeGoal
    
    private var height: CGFloat {
        if goal.place != nil {
            500
        } else {
            200
        }
    }
    
    private var threshold: CGFloat {
        if goal.place != nil {
            -350
        } else {
            -50
        }
    }
    
    var body: some View {
        GeometryReader { proxy in
            let minY = proxy.frame(in: .global).minY
            let offsetSpeed: CGFloat = (minY / 0.9)
            
            let offset = if offsetSpeed <= threshold {
                CGFloat(threshold - minY)
            } else if minY < 0 {
                abs(minY) + offsetSpeed
            } else {
                -minY
            }
            
            let goalColor = if goal.place != nil {
                Color.primary
            } else if goal.career != nil {
                Color.career
            } else if goal.financial != nil {
                Color.financial
            } else if goal.goods.isEmpty == false {
                Color.goods
            } else {
                Color.skills
            }
            
            Group {
                if let place = goal.place, let data = place.image, let imagePreview = UIImage(data: data) {
                    Image(uiImage: imagePreview)
                        .resizable()
                        .frame(maxWidth: .infinity, maxHeight: height)
                } else {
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
                        .frame(maxWidth: .infinity, minHeight: height)
                }
            }
            .overlay {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                .black.opacity(0.3),
                                .black.opacity(0.5),
                                .black.opacity(0.8),
                                .black.opacity(1)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 20, bottomTrailingRadius: 20))
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading) {
                    if let place = goal.place  {
                        HStack {
                            Text(place.name)
                                .font(.title)
                                .lineLimit(2)
                            
                            Spacer()
                            
                            Text(place.dueDate, format: .dateTime.month().year())
                                .font(.headline)
                                .foregroundStyle(.secondary)
                        }
                        
                        Text(place.notes)
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
                .opacity(1 - (-minY / 200))
                .colorScheme(.dark)
            }
            .shadow(color: goalColor.opacity(0.3), radius: minY < 0 ? (-minY / 5) : 0, y: minY < 0 ? (-minY / 5) : 0)
            .blur(radius: min(-minY / 50, 3))
            .offset(y: offset)
            .scaleEffect(max(1 - (-minY / 5000), 0.7))
        }
        .frame(height: height)
    }
}

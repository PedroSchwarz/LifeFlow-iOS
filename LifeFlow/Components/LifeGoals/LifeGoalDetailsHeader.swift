//
//  LifeGoalDetailsHeader.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 11/01/26.
//

import SwiftUI

struct LifeGoalDetailsHeader: View {
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var subscriptionService = SubscriptionsService.shared
    
    let goal: LifeGoal
    let onMapPressed: () -> Void
    
    private var height: CGFloat {
        if goal.place != nil && goal.place?.image != nil {
            500
        } else {
            250
        }
    }
    
    private var threshold: CGFloat {
        if goal.place != nil && goal.place?.image != nil {
            -350
        } else {
            -100
        }
    }
    
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let minY = proxy.frame(in: .global).minY
            let offsetSpeed: CGFloat = (minY / 0.9)
            let overlayColor: Color = colorScheme == .dark ? .black : .white
            
            let offset = if offsetSpeed <= threshold {
                CGFloat(threshold - minY)
            } else if minY < 0 {
                abs(minY) + offsetSpeed
            } else {
                -minY
            }
            
            let goalColor = if goal.place != nil && goal.place?.image != nil {
                Color.primary
            } else if goal.place != nil {
                Color.places
            } else if goal.career != nil {
                Color.career
            } else if goal.financial != nil {
                Color.financial
            } else if (goal.goods ?? []).isEmpty == false {
                Color.goods
            } else {
                Color.skills
            }
            
            Group {
                if let place = goal.place, let data = place.image, let imagePreview = UIImage(data: data) {
                    Image(uiImage: imagePreview)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: size.width, minHeight: height)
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
                        .frame(maxWidth: size.width, minHeight: height)
                }
            }
            .overlay {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.clear, overlayColor],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 20, bottomTrailingRadius: 20))
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading) {
                    if let place = goal.place  {
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading) {
                                Text(place.name)
                                    .font(.title)
                                    .lineLimit(2)
                                
                                Text(place.notes)
                                    .font(.title3)
                                    .foregroundStyle(.secondary)
                                
                                Text(place.dueDate, format: .dateTime.month(.abbreviated).year())
                                    .font(.headline)
                                    .foregroundStyle(.secondary)
                                    .padding(.top, 4)
                            }
                            
                            Spacer()
                            
                            if subscriptionService.isPremium && goal.place != nil {
                                Button {
                                    onMapPressed()
                                } label: {
                                    AnimatedMeshGradient()
                                        .frame(width: 18, height: 18)
                                        .mask {
                                            Image(systemName: "map")
                                        }
                                }
                                .buttonBorderShape(.circle)
                                .buttonStyle(.glass)
                                .controlSize(.large)
                            }
                        }
                    }
                }
                .padding()
                .opacity(1 - (-minY / 200))
            }
            .shadow(color: goalColor.opacity(0.3), radius: minY < 0 ? (-minY / 5) : 0, y: minY < 0 ? (-minY / 5) : 0)
            .blur(radius: min(-minY / 50, 3))
            .offset(y: offset)
            .scaleEffect(max(1 - (-minY / 5000), 0.7))
        }
        .frame(height: height)
    }
}

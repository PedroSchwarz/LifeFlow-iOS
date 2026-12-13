//
//  LifeGoalDetailsHeader.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 11/01/26.
//

import SwiftUI

struct LifeGoalDetailsHeader: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    let goal: LifeGoal
    let onMapPressed: () -> Void
    
    private var height: CGFloat {
        if goal.place != nil {
            500
        } else {
            250
        }
    }
    
    private var threshold: CGFloat {
        if goal.place != nil {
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
            
            // Extracted into its own view so the image is not re-decoded on every
            // scroll-driven GeometryReader update; it only re-renders when its inputs change.
            HeaderBackground(
                imageData: goal.place?.image,
                goalColor: goalColor,
                width: size.width,
                height: height
            )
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
            // Mirrors and blurs the photo into the safe area beside it, like
            // under the iPhone Duo's vertical bar, so the header reads edge
            // to edge while the text and buttons below stay in the safe area.
            .backgroundExtensionEffect()
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading) {
                    if let place = goal.place  {
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading) {
                                Text(place.name)
                                    .font(.title)
                                    .lineLimit(4)
                                    .accessibilityAddTraits(.isHeader)
                                
                                Text(place.notes)
                                    .font(.title3)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(5)
                                
                                Text(place.dueDate, format: .dateTime.month(.abbreviated).year())
                                    .font(.headline)
                                    .foregroundStyle(.secondary)
                                    .padding(.top, 4)
                            }
                            
                            Spacer()
                            
                            if goal.place != nil {
                                Button(
                                    String(localized: ".viewOnMap", defaultValue: "View on Map"),
                                    systemImage: "map",
                                    action: onMapPressed
                                )
                                .labelStyle(.iconOnly)
                                .buttonBorderShape(.circle)
                                .buttonStyle(.glass)
                                .controlSize(.large)
                                .disabled(subscriptionService.isPremium == false)
                            }
                        }
                    }
                }
                .padding()
                .opacity(1 - (-minY / 200))
            }
            .shadow(color: goalColor.opacity(0.15), radius: minY < 0 ? (-minY / 5) : 0, y: minY < 0 ? (-minY / 5) : 0)
            .blur(radius: reduceMotion ? 0 : min(-minY / 50, 3))
            .offset(y: offset)
            .scaleEffect(reduceMotion ? 1 : max(1 - (-minY / 5000), 0.7))
        }
        .frame(height: height)
    }
}

private struct HeaderBackground: View {
    let imageData: Data?
    let goalColor: Color
    let width: CGFloat
    let height: CGFloat
    
    var body: some View {
        if let imageData, let imagePreview = UIImage(data: imageData) {
            Image(uiImage: imagePreview)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: width, minHeight: height)
                .accessibilityHidden(true)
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
                .frame(maxWidth: width, minHeight: height)
        }
    }
}

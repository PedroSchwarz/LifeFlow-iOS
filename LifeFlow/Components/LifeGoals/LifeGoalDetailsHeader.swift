//
//  LifeGoalDetailsHeader.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 11/01/26.
//

import SwiftUI

struct LifeGoalDetailsHeader: View {
    @Environment(\.colorScheme) private var colorScheme
    
    @Bindable private var subscriptionService = SubscriptionsService.shared
    
    let goal: LifeGoal
    /// Insets for the text and map button, so they clear bars beside the
    /// header (the iPhone Duo's vertical bar) while the photo runs under them.
    var contentInsets = EdgeInsets()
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
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading) {
                    if let place = goal.place  {
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading) {
                                Text(place.name)
                                    .font(.title)
                                    .lineLimit(4)
                                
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
                .padding(.leading, contentInsets.leading)
                .padding(.trailing, contentInsets.trailing)
                .opacity(1 - (-minY / 200))
            }
            .shadow(color: goalColor.opacity(0.15), radius: minY < 0 ? (-minY / 5) : 0, y: minY < 0 ? (-minY / 5) : 0)
            .blur(radius: min(-minY / 50, 3))
            .offset(y: offset)
            .scaleEffect(max(1 - (-minY / 5000), 0.7))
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

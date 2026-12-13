//
//  GoalImagePreview.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct GoalImagePreview: View {
    let data: Data?
    let maxHeight: CGFloat?
    
    var body: some View {
        if let imageData = data, let imagePreview = UIImage(data: imageData) {
            if maxHeight == nil || maxHeight == .infinity {
                // At its own shape, as wide as offered: a frame that only
                // caps the height lets a filled image spill past a narrow
                // grid column.
                Color.clear
                    .aspectRatio(imagePreview.size.width / max(imagePreview.size.height, 1), contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .overlay {
                        Image(uiImage: imagePreview)
                            .resizable()
                            .scaledToFill()
                    }
                    .clipShape(.rect(cornerRadius: 8))
                    .accessibilityHidden(true)
            } else {
                Image(uiImage: imagePreview)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: maxHeight)
                    .clipShape(.rect(cornerRadius: 8))
                    .accessibilityHidden(true)
            }
        }
    }
}

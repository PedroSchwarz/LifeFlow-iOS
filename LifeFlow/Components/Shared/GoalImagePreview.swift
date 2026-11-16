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
            Image(uiImage: imagePreview)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: maxHeight)
                .clipShape(.rect(cornerRadius: 8))
        }
    }
}

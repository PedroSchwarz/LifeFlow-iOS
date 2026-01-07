//
//  GoalImagePreview.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct GoalImagePreview: View {
    let data: Data?
    
    var body: some View {
        if let imageData = data, let imagePreview = UIImage(data: imageData) {
            Image(uiImage: imagePreview)
                .resizable()
                .frame(maxWidth: .infinity, maxHeight: 150)
                .cornerRadius(8)
        }
    }
}

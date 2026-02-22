//
//  GoalImagePicker.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI
import PhotosUI

struct GoalImagePicker: View {
    @State private var selectedImage: PhotosPickerItem? = nil
    
    let data: Data?
    let onImageSelected: (Data?) -> Void
    
    var body: some View {
        HStack {
            PhotosPicker(
                selection: $selectedImage,
                matching: .images,
                photoLibrary: .shared()
            ) {
                Text("Select an Image")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)
            .onChange(of: selectedImage) { _, value in
                Task {
                    guard let data = try await value?.loadTransferable(type: Data.self),
                          let uiImage = UIImage(data: data),
                          let compressed = uiImage.compressedData()
                    else { return }
                    
                    onImageSelected(compressed)
                }
            }
            
            if data != nil || selectedImage != nil {
                Button {
                    selectedImage = nil
                    onImageSelected(nil)
                } label: {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.glass)
                .tint(.red)
            }
        }
        .onChange(of: data, { oldValue, newValue in
            if newValue == nil && selectedImage != nil {
                selectedImage = nil
            }
        })
    }
}

#Preview {
    GoalImagePicker(data: nil) { _ in }
}

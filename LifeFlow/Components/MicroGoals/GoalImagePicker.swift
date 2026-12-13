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
            // `task(id:)` cancels an in-flight load when a newer image is picked, so a slow,
            // stale load can't overwrite the latest selection.
            .task(id: selectedImage) {
                guard let selectedImage,
                      let data = try? await selectedImage.loadTransferable(type: Data.self),
                      Task.isCancelled == false,
                      let uiImage = UIImage(data: data),
                      let compressed = uiImage.compressedData()
                else { return }
                
                onImageSelected(compressed)
            }
            
            if data != nil || selectedImage != nil {
                Button {
                    selectedImage = nil
                    onImageSelected(nil)
                } label: {
                    Label(String(localized: ".removeImage", defaultValue: "Remove Image"), systemImage: "xmark")
                        .labelStyle(.iconOnly)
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

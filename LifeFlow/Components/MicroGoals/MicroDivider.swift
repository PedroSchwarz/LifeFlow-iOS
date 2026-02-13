//
//  MicroDivider.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 13/02/26.
//

import SwiftUI

struct MicroDivider: View {
    var body: some View {
        Rectangle()
            .fill(.secondary.opacity(0.3))
            .frame(maxWidth: .infinity, maxHeight: 1)
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }
}

#Preview {
    MicroDivider()
}

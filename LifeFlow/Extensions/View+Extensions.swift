//
//  View+Extensions.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 14/02/26.
//

import SwiftUI

extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

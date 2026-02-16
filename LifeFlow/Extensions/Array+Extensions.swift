//
//  Array+Extensions.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 16/02/26.
//

import Foundation

extension Array where Element: Identifiable, Element.ID: Hashable {
    func removingDuplicateIDs() -> [Element] {
        var seen = Set<Element.ID>()
        
        return filter { element in
            seen.insert(element.id).inserted
        }
    }
}

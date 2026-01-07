//
//  LifeGoal.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 05/01/26.
//

import Foundation
import SwiftData

@Model
final class LifeGoal: Identifiable {
    @Attribute(.unique) var id: UUID
    
    var startDate: Date
    var endDate: Date
    
    @Relationship(deleteRule: .nullify, inverse: \PlaceGoal.lifeGoal)
    var place: PlaceGoal?
    
    @Relationship(deleteRule: .nullify, inverse: \CareerGoal.lifeGoal)
    var career: CareerGoal?
    
    @Relationship(deleteRule: .nullify, inverse: \FinancialGoal.lifeGoal)
    var financial: FinancialGoal?
    
    @Relationship(deleteRule: .nullify, inverse: \SkillGoal.lifeGoal)
    var skills: [SkillGoal] = []
    
    @Relationship(deleteRule: .nullify, inverse: \GoodGoal.lifeGoal)
    var goods: [GoodGoal] = []
    
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        place: PlaceGoal? = nil,
        career: CareerGoal? = nil,
        financial: FinancialGoal? = nil,
        skills: [SkillGoal] = [],
        goods: [GoodGoal] = [],
        startDate: Date,
        endDate: Date,
        createdAt: Date = .now
    ) {
        self.id = id
        self.place = place
        self.career = career
        self.financial = financial
        self.goods = goods
        self.skills = skills
        self.startDate = startDate
        self.endDate = endDate
        self.createdAt = createdAt
    }
}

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
    var id: UUID = UUID()
    
    @Relationship(deleteRule: .nullify, inverse: \PlaceGoal.lifeGoal)
    var place: PlaceGoal?
    
    @Relationship(deleteRule: .nullify, inverse: \CareerGoal.lifeGoal)
    var career: CareerGoal?
    
    @Relationship(deleteRule: .nullify, inverse: \FinancialGoal.lifeGoal)
    var financial: FinancialGoal?
    
    @Relationship(deleteRule: .nullify, inverse: \SkillGoal.lifeGoal)
    var skills: [SkillGoal]?
    
    @Relationship(deleteRule: .nullify, inverse: \GoodGoal.lifeGoal)
    var goods: [GoodGoal]?
    
    var completed: Bool = false
    var createdAt: Date = Date()
    
    var notNullGoods: [GoodGoal] { goods ?? [] }
    
    var notNullSkills: [SkillGoal] { skills ?? [] }
    
    var startDate: Date {
        return [
            place?.dueDate,
            career?.dueDate,
            financial?.dueDate,
            skills?.lazy.map(\.dueDate).max(),
            goods?.lazy.map(\.dueDate).max()
        ].compactMap { $0 }.min() ?? .now
    }
    
    var endDate: Date {
        return [
            place?.dueDate,
            career?.dueDate,
            financial?.dueDate,
            skills?.lazy.map(\.dueDate).max(),
            goods?.lazy.map(\.dueDate).max()
        ].compactMap { $0 }.max() ?? .now
    }
    
    init(
        id: UUID = UUID(),
        place: PlaceGoal? = nil,
        career: CareerGoal? = nil,
        financial: FinancialGoal? = nil,
        skills: [SkillGoal]? = nil,
        goods: [GoodGoal]? = nil,
        completed: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.place = place
        self.career = career
        self.financial = financial
        self.goods = goods
        self.skills = skills
        self.completed = completed
        self.createdAt = createdAt
    }
}

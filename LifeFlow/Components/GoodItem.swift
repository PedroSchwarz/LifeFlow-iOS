//
//  GoodItem.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 06/01/26.
//

import SwiftUI

struct GoodItem: View {
    @AppStorage("financialCurrency") private var currency: String = "USD"
    
    let good: GoodGoal
    let collapsed: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(good.dueDate, format: .dateTime.month().year())
                    .font(.headline)
                    .foregroundStyle(.secondary)
                
                if collapsed == false {
                    Text(good.name)
                        .font(.largeTitle)
                } else {
                    Text(good.name)
                        .font(.title)
                }
                
                Text(good.price, format: .currency(code: currency))
                    .font(.headline)
                
                if good.notes.isEmpty == false {
                    Text(good.notes)
                        .foregroundStyle(.secondary)
                }
                
                if collapsed == false {
                    GoalImagePreview(data: good.image)
                }
            }
            
            if collapsed {
                Spacer()
                
                if let data = good.image, let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable()
                        .frame(width: 80, height: 80)
                        .clipShape(.circle)
                }
            }
        }
    }
}

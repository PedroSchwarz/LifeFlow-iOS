//
//  AISuggestions.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 15/02/26.
//

import SwiftUI

struct AISuggestions: View {
    @State private var isGenerating: Bool = false
    @State private var description: String = ""
    @State private var targetDate: Date = .now
    
    @State private var isPlacesSelected: Bool = false
    @State private var isCareerSelected: Bool = false
    @State private var isFinancesSelected: Bool = false
    @State private var isGoodsSelected: Bool = false
    @State private var isSkillsSelected: Bool = false
    
    @FocusState private var focused: Bool
    
    private var canGenerate: Bool {
        !isGenerating && !description.isEmpty && (
            isPlacesSelected || isCareerSelected ||
            isFinancesSelected || isGoodsSelected ||
            isSkillsSelected
        )
    }
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                VStack(spacing: 2) {
                    Text("Describe what you have in mind.")
                    Text("Let AI suggest goals tailored to your ideas.")
                    Text("Select the Micro Goals you’d like to generate.")
                    Text("Review AI-generated suggestions.")
                    Text("Swipe to accept or dismiss.")
                }
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                
                TextField("Describe your goals here...", text: $description, axis: .vertical)
                    .textInputAutocapitalization(.sentences)
                    .lineLimit(10...25)
                    .font(.title3)
                    .focused($focused)
                    .foregroundStyle(.secondary)
                    .padding()
                    .background {
                        Color(.systemGray6)
                    }
                    .overlay(alignment: .center) {
                        if focused {
                            AnimatedMeshGradient()
                                .allowsHitTesting(false)
                                .mask {
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(lineWidth: 2)
                                        .blur(radius: 2)
                                }
                        }
                    }
                    .compositingGroup()
                    .clipShape(.rect(cornerRadius: 16))
                
                DatePicker("Target Date", selection: $targetDate, displayedComponents: .date)
            }
            .padding()
            
            LazyVGrid(columns: .init(repeating: .init(.flexible(), spacing: 8, alignment: .top), count: 3)) {
                AIMicroButton(
                    title: String(localized: ".places", defaultValue: "Places"),
                    color: .places,
                    isSelected: isPlacesSelected,
                    onPressed: { isPlacesSelected.toggle() }
                )
                
                AIMicroButton(
                    title: String(localized: ".career", defaultValue: "Career"),
                    color: .career,
                    isSelected: isCareerSelected,
                    onPressed: { isCareerSelected.toggle() }
                )
                
                AIMicroButton(
                    title: String(localized: ".finances", defaultValue: "Finances"),
                    color: .financial,
                    isSelected: isFinancesSelected,
                    onPressed: { isFinancesSelected.toggle() }
                )
                
                AIMicroButton(
                    title: String(localized: ".goods", defaultValue: "Goods"),
                    color: .goods,
                    isSelected: isGoodsSelected,
                    onPressed: { isGoodsSelected.toggle() }
                )
                
                AIMicroButton(
                    title: String(localized: "Skills", defaultValue: "Skills"),
                    color: .skills,
                    isSelected: isSkillsSelected,
                    onPressed: { isSkillsSelected.toggle() }
                )
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                Task {
                    await MainActor.run {
                        withAnimation {
                            isGenerating = true
                        }
                    }
                    try? await Task.sleep(for: .seconds(5))
                    await MainActor.run {
                        withAnimation {
                            isGenerating = false
                        }
                    }
                }
            } label: {
                Label("Generate", systemImage: "sparkles")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)
            .padding(.horizontal)
            .disabled(canGenerate == false)
        }
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                HStack {
                    Spacer()
                    
                    Button {
                        focused.toggle()
                    } label: {
                        Text("Close")
                    }
                }
            }
        }
        .overlay {
            if isGenerating {
                AnimatedMeshGradient()
                    .ignoresSafeArea()
                    .mask {
                        RoundedRectangle(cornerRadius: 44)
                            .stroke(style: .init(lineWidth: 44, lineCap: .round, lineJoin: .round))
                            .blur(radius: 44)
                    }
                    .transition(.opacity)
            }
        }
        .scrollIndicators(.hidden)
        .navigationTitle("AI Suggestions")
    }
}

#Preview {
    AISuggestions()
}

//
//  AISuggestions.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 15/02/26.
//

import SwiftUI

struct AISuggestionsScreen: View {
    // Held in @State so the session survives view re-initialization; it's reset once per
    // screen appearance in `onAppear` rather than in `init` (which can run many times).
    @State private var aiSuggestionService = AISuggestionsService.shared
    @State private var hasResetSession: Bool = false
    
    @State private var isGenerating: Bool = false
    @State private var description: String = ""
    @State private var targetDate: Date = .now
    @State private var hasGenerationError: Bool = false
    @State private var suggestions: [GeneratedSuggestion] = []
    
    @State private var isPlacesSelected: Bool = false
    @State private var isCareerSelected: Bool = false
    @State private var isFinancesSelected: Bool = false
    @State private var isGoodsSelected: Bool = false
    @State private var isSkillsSelected: Bool = false
    
    @FocusState private var focused: Bool
    
    @Environment(\.colorSchemeContrast) private var contrast
    
    private var isShowingSuggestion: Binding<Bool> {
        .init {
            suggestions.isEmpty == false
        } set: { value in
            suggestions = []
        }
    }
    
    private var showTextFieldOutline: Bool {
        (description.isEmpty == false || focused) && isGenerating == false
    }
    
    private var canGenerate: Bool {
        suggestions.isEmpty && !isGenerating && !description.isEmpty && (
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
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                
                TextField("Describe your goals here...", text: $description, axis: .vertical)
                    .textInputAutocapitalization(.sentences)
                    .lineLimit(10...25)
                    .foregroundStyle(.primary)
                    .focused($focused)
                    .foregroundStyle(.secondary)
                    .padding()
                    .overlay {
                        if showTextFieldOutline {
                            AnimatedMeshGradient()
                                .allowsHitTesting(false)
                                .mask {
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(lineWidth: 2)
                                        .blur(radius: 2)
                                }
                        } else {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(lineWidth: 2)
                                .fill(contrast == .increased ? Color(.systemGray) : Color(.systemGray6))
                        }
                    }
                    .compositingGroup()
                    .clipShape(.rect(cornerRadius: 16))
                    .disabled(isGenerating)
                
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
                .sensoryFeedback(.selection, trigger: isPlacesSelected)
                
                AIMicroButton(
                    title: String(localized: ".career", defaultValue: "Career"),
                    color: .career,
                    isSelected: isCareerSelected,
                    onPressed: { isCareerSelected.toggle() }
                )
                .sensoryFeedback(.selection, trigger: isCareerSelected)
                
                AIMicroButton(
                    title: String(localized: ".finances", defaultValue: "Finances"),
                    color: .financial,
                    isSelected: isFinancesSelected,
                    onPressed: { isFinancesSelected.toggle() }
                )
                .sensoryFeedback(.selection, trigger: isFinancesSelected)
                
                AIMicroButton(
                    title: String(localized: ".goods", defaultValue: "Goods"),
                    color: .goods,
                    isSelected: isGoodsSelected,
                    onPressed: { isGoodsSelected.toggle() }
                )
                .sensoryFeedback(.selection, trigger: isGoodsSelected)
                
                AIMicroButton(
                    title: String(localized: "Skills", defaultValue: "Skills"),
                    color: .skills,
                    isSelected: isSkillsSelected,
                    onPressed: { isSkillsSelected.toggle() }
                )
                .sensoryFeedback(.selection, trigger: isSkillsSelected)
            }
            .padding(.horizontal)
            .padding(.bottom)
            
            Button {
                Task {
                    await generateSuggestions()
                }
            } label: {
                Label("Generate", systemImage: "sparkles")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)
            .overlay {
                if canGenerate {
                    AnimatedMeshGradient()
                        .allowsHitTesting(false)
                        .mask {
                            Capsule()
                                .stroke(style: .init(lineWidth: 3))
                                .blur(radius: 2)
                        }
                        .transition(.opacity.animation(.linear))
                        .clipShape(.capsule)
                }
            }
            .compositingGroup()
            .padding(.horizontal)
            .disabled(canGenerate == false)
            .sensoryFeedback(.impact(weight: .heavy), trigger: isGenerating)
            .padding(.bottom)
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
        .navigationBarBackButtonHidden(isGenerating)
        .alert("We couldn’t generate suggestions", isPresented: $hasGenerationError) {
            Button("Try again", role: .close) { }
        } message: {
            Text("Try adding a little more detail or refining your description to help us create better suggestions.")
                .multilineTextAlignment(.center)
        }
        .sheet(isPresented: isShowingSuggestion) {
            AISuggestionsSheet(suggestions: suggestions)
        }
        .onAppear(perform: resetSessionIfNeeded)
    }
    
    private func resetSessionIfNeeded() {
        guard hasResetSession == false else { return }
        hasResetSession = true
        aiSuggestionService.resetSession()
    }
    
    @MainActor
    private func generateSuggestions() async {
        withAnimation {
            isGenerating = true
            hasGenerationError = false
        }
        
        defer {
            withAnimation {
                isGenerating = false
            }
        }
        
        do {
            let suggestions = try await aiSuggestionService.generateSuggestions(
                description: description,
                forPlace: isPlacesSelected,
                forCareer: isCareerSelected,
                forFinancial: isFinancesSelected,
                forGoods: isGoodsSelected,
                forSkills: isSkillsSelected,
                targetDate: targetDate
            ).removingDuplicateIDs()
            
            withAnimation {
                self.suggestions = suggestions
                hasGenerationError = suggestions.isEmpty
            }
            
        } catch {
            hasGenerationError = true
            #if DEBUG
            print("Suggestion generation error:", error)
            #endif
        }
    }
}

#Preview {
    AISuggestionsScreen()
}

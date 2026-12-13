//
//  ClearFlowPromoScreen.swift
//  LifeFlow
//
//  Created by Pedro Schwarz Rodrigues on 21/06/26.
//

import SwiftUI

struct ClearFlowPromoScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @AppStorage("showClearFlowPromo") private var showClearFlowPromo: Bool = true

    @State private var animate: Bool = false

    let showActions: Bool

    private let clearFlowURL = URL(string: "https://apps.apple.com/br/app/clearflow-tasks-focus/id6761635076?l=en-GB")

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Spacer()

                Image("ClearFlow")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .shadow(color: .black.opacity(0.15), radius: 20, y: 10)
                    .scaleEffect(animate ? 1 : 0.8)
                    .opacity(animate ? 1 : 0)
                    .accessibilityHidden(true)

                VStack(spacing: 12) {
                    Text("Try ClearFlow")
                        .font(.title)
                        .fontWeight(.semibold)

                    Text("A new minimalist tasks app to help you stay focused on your **daily tasks**. Perfectly complements your **Life Goals** in LifeFlow.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .opacity(animate ? 1 : 0)
                .offset(y: animate ? 0 : 16)

                Spacer()

                VStack(spacing: 12) {
                    Button {
                        if let clearFlowURL {
                            openURL(clearFlowURL)
                        }
                        finish()
                    } label: {
                        Text("Get ClearFlow")
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .buttonStyle(.glassProminent)
                    .controlSize(.extraLarge)

                    if showActions {
                        Button {
                            finish()
                        } label: {
                            Text("Maybe later")
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                        .buttonStyle(.glass)
                    }
                }
                .opacity(animate ? 1 : 0)
                .offset(y: animate ? 0 : 16)
            }
            .tutorialPageLayout()
            .navigationTitle("ClearFlow 🎉")
            .toolbar {
                if showActions == false {
                    Button(role: .close) { dismiss() }
                }
            }
            .onAppear {
                withAnimation(.smooth(duration: 0.6)) {
                    animate = true
                }
            }
        }
    }

    private func finish() {
        if showActions {
            showClearFlowPromo = false
        } else {
            dismiss()
        }
    }
}

#Preview {
    ClearFlowPromoScreen(showActions: true)
}

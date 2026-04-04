//
//  ContentView.swift
//  DeepFlash
//
//  Created by Michael Welch on 3/1/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.black, .white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 12) {
                Text("DeepFlash")
                    .font(.system(size: 48, weight: .bold, design: .default))
                    .foregroundStyle(.white)

                Text("Organized Learning System")
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
    }
}

#Preview {
    ContentView()
}

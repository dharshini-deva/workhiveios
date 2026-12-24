//
//  ContentView.swift
//  MyFirstProject
//
//  Created by MANOJKUMAR M on 10/02/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(Color.whYellow)
            Text("Hello, world!")
                .foregroundColor(Color.whText)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.whWhite)
    }
}

#Preview {
    ContentView()
}

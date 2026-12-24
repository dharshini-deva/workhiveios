//
//  AppHomePageView.swift
//  WorkHive
//
//  Created by SAIL on 05/12/25.
//

import SwiftUI

struct AppHomePageView: View {
    
    @Binding var path:NavigationPath
    
    var body: some View {
        VStack(spacing: 50) {
            Spacer()
            
            Image("WorkForm")
                .resizable()
                .scaledToFit()
                .frame(width: 300, height: 200)
            
            Button(action: {
                //path.append("login")
                path.append(AppRoute.login)
            }) {
                Text("Get Started")
                    .font(.headline)
                    .fontWeight(.bold)
                    .frame(width: 220, height: 48)
                    .background(Color.whYellow)
                    .foregroundColor(Color.whText)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.whWhite)
    }
}

//struct AppHomePageView_Previews: PreviewProvider {
//    static var previews: some View {
//        AppHomePageView()
//
//    }
//}

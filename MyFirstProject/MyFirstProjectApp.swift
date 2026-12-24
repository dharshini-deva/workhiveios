//
//  MyFirstProjectApp.swift
//  MyFirstProject
//
//  Created by MANOJKUMAR M on 10/02/26.
//

import SwiftUI

@main
struct MyFirstProjectApp: App {
    init() {
        // Consistent White + Golden Yellow (#FDB913) + #222222 system bar styling
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = UIColor.white
        tabAppearance.shadowColor = UIColor(red: 253/255, green: 185/255, blue: 19/255, alpha: 0.45)

        let activeYellow = UIColor(red: 253/255, green: 185/255, blue: 19/255, alpha: 1.0)
        let darkText = UIColor(red: 34/255, green: 34/255, blue: 34/255, alpha: 1.0)
        let mutedText = UIColor(red: 74/255, green: 74/255, blue: 74/255, alpha: 1.0)

        tabAppearance.stackedLayoutAppearance.selected.iconColor = activeYellow
        tabAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: darkText]
        tabAppearance.stackedLayoutAppearance.normal.iconColor = mutedText
        tabAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: mutedText]

        tabAppearance.inlineLayoutAppearance.selected.iconColor = activeYellow
        tabAppearance.inlineLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: darkText]
        tabAppearance.inlineLayoutAppearance.normal.iconColor = mutedText
        tabAppearance.inlineLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: mutedText]

        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance

        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor.white
        navAppearance.titleTextAttributes = [.foregroundColor: darkText]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: darkText]
        navAppearance.shadowColor = UIColor(red: 253/255, green: 185/255, blue: 19/255, alpha: 0.35)

        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().tintColor = darkText
    }

    var body: some Scene {
        WindowGroup {
            NavigationViews()
                .preferredColorScheme(.light)
        }
    }
}

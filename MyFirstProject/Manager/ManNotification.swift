//
//  ManNotification.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.
//

import SwiftUI
import Combine

struct ManNotificationsView: View {
    @StateObject private var viewModel = ManNotificationViewModel()

    @Binding var path: NavigationPath

    var body: some View {
        ZStack(alignment: .bottomTrailing) {

            VStack(spacing: 0) {

                // MARK: - Header
                HStack(spacing: 12) {
                    

                    Text("Notifications")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)
                        .padding(.leading)

                    Spacer()
                }
                .padding()
                .whHeaderStyle()

                // MARK: - Content
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {

                        ForEach(viewModel.notifications) { notification in
                            NotificationCard(
                                title: notification.title,
                                message: notification.message,
                                time: notification.createdAt,
                                imageUrl: notification.profileImage
                            )
                        }

                        if viewModel.notifications.isEmpty {
                            Text("No notifications yet")
                                .foregroundColor(Color.whTextMuted)
                                .padding(.top, 40)
                        }


                        Spacer(minLength: 40)
                    }
                    .padding()
                }
                .onAppear {
                    viewModel.fetchNotifications()
                }

            }

            // MARK: - Floating Action Button
            Button(action: {
                path.append((AppRoute.mancreatenotifi))
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color.whText)
                    .frame(width: 60, height: 60)
                    .background(Color.whYellow)
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.18), radius: 6, x: 0, y: 3)
            }
            .padding()
        }
        .background(Color.whWhite)
    }
}

// MARK: - Notification Card
struct NotificationCard: View {

    let title: String
    let message: String
    let time: String
    let imageUrl: String? // ✅ Added imageUrl

    var body: some View {
        HStack(alignment: .top, spacing: 12) {

            if let urlString = imageUrl, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 42, height: 42)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.whYellow, lineWidth: 1.5))
                    } else if phase.error != nil {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 42, height: 42)
                            .foregroundColor(Color.whYellow)
                    } else {
                        ProgressView()
                            .tint(Color.whYellow)
                            .frame(width: 42, height: 42)
                    }
                }
            } else {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 42, height: 42)
                    .foregroundColor(Color.whYellow)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(Color.whText)

                Text(message)
                    .font(.subheadline)
                    .foregroundColor(Color.whTextMuted)

                HStack {
                    Spacer()
                    Text(time)
                        .font(.caption)
                        .foregroundColor(Color.whTextMuted)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .whCardStyle(cornerRadius: 14)
        }
    }
}


//
//  EmpNoti.swift
//  MyFirstProject
//
//  Created by MANOJKUMAR M on 10/02/26.
//

//
//  EmpNotification.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.

import SwiftUI

struct NotificationsView: View {

    @Binding var path: NavigationPath
    @StateObject private var viewModel = EmpNotificationModel()

    @AppStorage("employeeId") private var employeeId: String = ""


    var body: some View {
        VStack(spacing: 0) {

            // Header
            HStack {
                Text("Notifications")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)
                Spacer()
            }
            .padding()
            .whHeaderStyle()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {

                    ForEach(viewModel.notifications) { notification in
                        EmpNotificationCard(
                            imageName: "person.circle.fill",
                            title: notification.title,
                            message: notification.message,
                            date: notification.createdAt,
                            imageUrl: notification.profileImage // ✅ Pass Profile Image
                        )
                    }

                    if viewModel.notifications.isEmpty {
                        Text("No notifications yet")
                            .foregroundColor(Color.whTextMuted)
                            .padding(.top, 40)
                    }
                }
                .padding()
            }
        }
        .background(Color.whWhite)
        .onAppear {
            viewModel.fetchNotifications(userId: employeeId)
        }
    }
}


//
// MARK: - Notification Card
//
struct EmpNotificationCard: View {

    let imageName: String // Keeping this for backward compatibility if needed, though we primarily use imageUrl now
    let title: String
    let message: String
    let date: String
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
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.whText)

                Text(message)
                    .font(.caption)
                    .foregroundColor(Color.whTextMuted)
                    .fixedSize(horizontal: false, vertical: true)

                HStack {
                    Spacer()
                    Text(date)
                        .font(.caption2)
                        .foregroundColor(Color.whTextMuted)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .whCardStyle(cornerRadius: 12)
        }
    }
}



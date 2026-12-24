//
//  ManDashboard.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.
//

import SwiftUI

struct ManDashboardView: View {

    @Binding var path: NavigationPath

    // ✅ NEW VIEWMODEL FOR DASHBOARD
    @StateObject private var viewModel = ManDashboardViewModel()

    var body: some View {
        VStack(spacing: 0) {

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {

                    // MARK: - Header
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 10) {
                                whHeadingAccentBar()
                                Text("Dashboard")
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color.whText)
                            }

                            Text("Welcome back, Manager")
                                .foregroundColor(Color.whTextMuted)
                        }

                        Spacer()

                        Button {
                            path.append(AppRoute.mannotifi)
                        } label: {
                            Image(systemName: "bell")
                                .font(.title2)
                                .foregroundColor(Color.whText)
                                .padding(10)
                                .background(Color.whYellowSoft)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.whYellow, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)

                    // MARK: - Stats Cards
                    HStack(spacing: 16) {

                        // ✅ ACTIVE PROJECT COUNT
                        ManStatCard(
                            icon: "folder.fill",
                            iconColor: Color.whYellow,
                            title: "Active Projects",
                            value: "\(viewModel.activeProjectsCount)"
                        )

                        // ✅ PENDING TASKS COUNT
                        ManStatCard(
                            icon: "clock.fill",
                            iconColor: Color.whYellowSoft,
                            title: "Pending Tasks",
                            value: "\(viewModel.pendingTasksCount)" 
                        )
                    }
                    .padding(.horizontal)

                    // MARK: - Review Task
                    HStack(spacing: 8) {
                        whHeadingAccentBar()
                        Text("Review Tasks")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color.whText)
                    }
                    .padding(.horizontal)

                    if viewModel.pendingTasks.isEmpty {
                        Text("No pending tasks to review")
                            .foregroundColor(Color.whTextMuted)
                            .padding(.horizontal)
                    } else {
                        VStack(spacing: 16) {
                            ForEach(viewModel.pendingTasks) { task in
                                ReviewTaskRow(
                                    title: task.task_name,
                                    subtitle: task.project_title,
                                    submittedDate: task.displayDate,
                                    onView: {
                                        // ✅ Navigation
                                        path.append(AppRoute.managerReviewTask(task))
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.top)
            }

            // Floating Action Button
            HStack {
                Spacer()
                Button {
                    path.append(AppRoute.manreq)
                } label: {
                    Image(systemName: "plus")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(Color.whText)
                    .frame(width: 64, height: 64)
                    .background(Color.whYellow)
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.18), radius: 6, x: 0, y: 3)
                }
                .padding()
            }
        }
        .background(Color.whWhite)
        .onAppear {
            // ✅ FETCH DASHBOARD DATA
            viewModel.fetchDashboardData()
        }
    }
}

//
// MARK: - Stat Card
//
struct ManStatCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(Color.whText)
                .frame(width: 36, height: 36)
                .background(iconColor)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.whYellow, lineWidth: 1)
                )

            Text(title)
                .font(.subheadline)
                .foregroundColor(Color.whTextMuted)

            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(Color.whText)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .whCardStyle(cornerRadius: 16, highlighted: true)
    }
}

//
// MARK: - Review Task Row
//
struct ReviewTaskRow: View {
    let title: String
    let subtitle: String // Added subtitle
    let submittedDate: String
    let onView: () -> Void // ✅ Callback for button action

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(Color.whText)
                
                Text(subtitle)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Color.whTextMuted)

                Text("Submitted: \(submittedDate)")
                    .font(.caption)
                    .foregroundColor(Color.whTextMuted)
            }

            Spacer()

            Button(action: onView) { // ✅ Use callback
                Text("View")
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 8)
            }
            .buttonStyle(WHPrimaryButtonStyle(cornerRadius: 10))
        }
        .padding()
        .whCardStyle(cornerRadius: 12)
    }
}

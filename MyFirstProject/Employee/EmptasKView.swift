//
//  EmptasKView.swift
//  MyFirstProject
//
//  Created by MANOJKUMAR M on 10/02/26.
//

import SwiftUI

struct MyTasksView: View {

    @StateObject private var viewModel = EmpTaskViewModel()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {

                headerView

                if viewModel.isLoading {
                    ProgressView("Loading...")
                        .tint(Color.whYellow)
                        .foregroundColor(Color.whTextMuted)
                        .padding(.top, 30)
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.whText)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .whCardStyle(cornerRadius: 12, highlighted: true)
                        .padding(.horizontal)
                        .padding(.top, 20)
                }

                tasksList

                Spacer(minLength: 30)
            }
        }
        .background(Color.whWhite)
        .onAppear {
            if viewModel.projects.isEmpty {
                viewModel.fetchEmployeeProjects()
            }
        }
    }
}

// MARK: - Subviews
private extension MyTasksView {

    var headerView: some View {
        HStack {
            HStack(spacing: 10) {
                whHeadingAccentBar()
                Text("My Tasks")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)
            }

            Spacer()

            Text("See all")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color.whText)
                .underline(color: Color.whYellow)
        }
        .padding(.horizontal)
        .padding(.top)
    }

    var tasksList: some View {
        VStack(spacing: 14) {

            if viewModel.projects.isEmpty && !viewModel.isLoading {
                Text("No tasks assigned yet")
                    .font(.subheadline)
                    .foregroundColor(Color.whTextMuted)
                    .padding(.top, 40)
            }

            ForEach(viewModel.projects) { project in
                EmployeeTaskCard(
                    title: project.title,
                    deadline: viewModel.formattedDate(project.deadline),
                    review: viewModel.formattedDate(project.reviewOn),
                    status: project.status,
                    progress: viewModel.progressValue(for: project)
                )
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Employee Task Card (Manager-style)
struct EmployeeTaskCard: View {

    let title: String
    let deadline: String
    let review: String
    let status: String
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Top Row
            HStack {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.whText)

                Spacer()

                Text(status)
                    .font(.caption.weight(.bold))
                    .foregroundColor(Color.whText)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        status.lowercased() == "completed"
                        ? Color.whYellow
                        : Color.whYellowSoft
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.whYellow, lineWidth: 1)
                    )
                    .cornerRadius(12)
            }

            // Progress
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Progress")
                        .font(.caption)
                        .foregroundColor(Color.whTextMuted)

                    Spacer()

                    Text("\(Int(progress * 100))%")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(Color.whText)
                }

                ProgressView(value: progress)
                    .tint(Color.whYellow)
            }

            // Dates
            VStack(alignment: .leading, spacing: 4) {
                Text("Deadline: \(deadline)")
                    .font(.caption)
                    .foregroundColor(Color.whTextMuted)

                Text("Review: \(review)")
                    .font(.caption)
                    .foregroundColor(Color.whTextMuted)
            }
        }
        .padding()
        .whCardStyle(cornerRadius: 12)
    }
}

#Preview {
    MyTasksView()
}

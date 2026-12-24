//
//  DirProject.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.
//

import SwiftUI

struct ProjectsView: View {

    @StateObject private var viewModel = DirectorProjectsViewModel()

    // MARK: - Filters
    @State private var selectedFilter: String = "All Projects"
    private let filters = ["All Projects", "Active", "Completed"]

    var body: some View {
        VStack(spacing: 0) {

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - Header
                    HStack(spacing: 10) {
                        whHeadingAccentBar()
                        Text("Projects")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(Color.whText)

                        Spacer()
                    }
                    .padding(.horizontal)

                    // MARK: - Filter Tabs
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(filters, id: \.self) { filter in
                                Text(filter)
                                    .font(.subheadline)
                                    .fontWeight(selectedFilter == filter ? .bold : .medium)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 8)
                                    .background(
                                        selectedFilter == filter
                                        ? Color.whYellow
                                        : Color.whWhite
                                    )
                                    .foregroundColor(Color.whText)
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(selectedFilter == filter ? Color.whYellow : Color.whYellowBorder, lineWidth: 1.2)
                                    )
                                    .onTapGesture {
                                        selectedFilter = filter
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // MARK: - Project Cards
                    VStack(spacing: 16) {

                        if viewModel.isLoading {
                            ProgressView()
                                .tint(Color.whYellow)
                                .padding(.top, 40)
                        }

                        ForEach(filteredProjects) { project in
                            ProjectCard(
                                title: project.title,
                                owner: project.ownerName,
                                progress: progressValue(project.status),
                                status: project.status,
                                statusColor: statusColor(project.status),
                                date: project.deadline ?? "-"
                            )
                        }

                        if !viewModel.isLoading && viewModel.projects.isEmpty {
                            Text("No projects found")
                                .foregroundColor(Color.whTextMuted)
                                .padding(.top, 40)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.top)
            }
        }
        .background(Color.whWhite)
        .onAppear {
            viewModel.fetchProjects()
        }
    }

    // MARK: - Filtered Projects
    
    private func normalizedStatus(_ status: String) -> String {
        status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private var filteredProjects: [DirectorProject] {
        switch selectedFilter {
        case "Active":
            return viewModel.projects.filter {
                normalizedStatus($0.status) == "active"
            }
        case "Completed":
            return viewModel.projects.filter {
                normalizedStatus($0.status) == "completed"
            }
        default:
            return viewModel.projects
        }
    }


    // MARK: - Helpers
    private func statusColor(_ status: String) -> Color {
        switch status.lowercased() {
        case "active":
            return Color.whYellow
        case "completed":
            return Color.whYellow
        default:
            return Color.whTextMuted
        }
    }

    private func progressValue(_ status: String) -> Double {
        switch status.lowercased() {
        case "completed":
            return 1.0
        case "active":
            return 0.6
        case "on hold":
            return 0.3
        default:
            return 0.0
        }
    }
}

//
// MARK: - Project Card
//
struct ProjectCard: View {

    let title: String
    let owner: String
    let progress: Double
    let status: String
    let statusColor: Color
    let date: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundColor(Color.whText)

                Spacer()

                Text(status.capitalized)
                    .font(.caption.weight(.bold))
                    .foregroundColor(Color.whText)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(status.lowercased() == "completed" ? Color.whYellow : Color.whYellowSoft)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.whYellow, lineWidth: 1)
                    )
                    .cornerRadius(10)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Progress")
                        .foregroundColor(Color.whTextMuted)

                    Spacer()

                    Text("\(Int(progress * 100))%")
                        .fontWeight(.semibold)
                        .foregroundColor(Color.whText)
                }

                ProgressView(value: progress)
                    .tint(Color.whYellow)
            }

            HStack {
                Text(owner)
                    .foregroundColor(Color.whTextMuted)

                Spacer()

                Text(date)
                    .foregroundColor(Color.whTextMuted)
            }
            .font(.subheadline)
        }
        .padding()
        .whCardStyle(cornerRadius: 16)
    }
}

#Preview {
    ProjectsView()
}

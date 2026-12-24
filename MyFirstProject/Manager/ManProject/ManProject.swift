import SwiftUI

struct ManProjectsView: View {

    @Binding var path: NavigationPath
    @StateObject private var viewModel = ManProjectsViewModel()

    @State private var selectedFilter = "All Projects"
    private let filters = ["All Projects", "Active", "Completed"]

    var filteredProjects: [ManProject] {
        switch selectedFilter {
        case "Active":
            return viewModel.projects.filter {
                $0.status.lowercased() == "active"
            }
        case "Completed":
            return viewModel.projects.filter {
                $0.status.lowercased() == "completed"
            }
        default:
            return viewModel.projects
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {

                // Header
                HStack {
                    HStack(spacing: 10) {
                        whHeadingAccentBar()
                        Text("Projects")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color.whText)
                    }

                    Spacer()

                    Button {
                        path.append(AppRoute.Mancp)
                    } label: {
                        Image(systemName: "plus")
                            .font(.title2.weight(.bold))
                            .foregroundColor(Color.whText)
                            .padding(10)
                            .background(Color.whYellow)
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                    }
                }
                .padding(.horizontal)
                .padding(.top)

                // Filters (scrollable on smaller screens)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(filters, id: \.self) { filter in
                            Text(filter)
                                .font(.subheadline)
                                .fontWeight(selectedFilter == filter ? .bold : .medium)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule()
                                        .fill(
                                            selectedFilter == filter
                                            ? Color.whYellow
                                            : Color.whWhite
                                        )
                                )
                                .overlay(
                                    Capsule()
                                        .stroke(selectedFilter == filter ? Color.whYellow : Color.whYellowBorder, lineWidth: 1.2)
                                )
                                .foregroundColor(Color.whText)
                                .onTapGesture {
                                    selectedFilter = filter
                                }
                        }
                    }
                    .padding(.horizontal)
                }

                if viewModel.isLoading {
                    ProgressView("Loading projects...")
                        .tint(Color.whYellow)
                        .foregroundColor(Color.whTextMuted)
                        .padding(.top, 40)
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(Color.whText)
                        .fontWeight(.medium)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .whCardStyle(cornerRadius: 12, highlighted: true)
                        .padding(.horizontal)
                }

                VStack(spacing: 14) {
                    ForEach(filteredProjects) { project in

                        let progress: Double = {
                            switch project.status.lowercased() {
                            case "completed": return 1.0
                            case "active": return 0.6
                            default: return 0.0
                            }
                        }()

                        ManProjectCard(
                            title: project.title,
                            status: project.status.capitalized,
                            statusColor: statusColor(project.status),
                            progress: progress,
                            owner: "Teams: \(project.teamCount)",
                            date: project.deadline
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
        .background(Color.whWhite)
        .onAppear {
            viewModel.fetchManagerProjects()
        }
    }

    private func statusColor(_ status: String) -> Color {
        switch status.lowercased() {
        case "active": return Color.whYellow
        case "completed": return Color.whYellow
        default: return Color.whTextMuted
        }
    }
}



struct ManProjectCard: View {

    let title: String
    let status: String
    let statusColor: Color
    let progress: Double
    let owner: String
    let date: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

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

            HStack {
                Text(owner)
                    .font(.caption)
                    .foregroundColor(Color.whTextMuted)

                Spacer()

                Text(date)
                    .font(.caption)
                    .foregroundColor(Color.whTextMuted)
            }
        }
        .padding()
        .whCardStyle(cornerRadius: 14)
    }
}

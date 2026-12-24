//
//  ManTeamsOverView.swift
//  MyFirstProject
//
//  Created by MANOJKUMAR M on 10/02/26.
//

//


import SwiftUI


struct ManTeamsView: View {

    @Binding var path: NavigationPath
    @StateObject private var viewModel = ManTeamsOverViewModel()
    @State private var selectedTeam: TeamOverview?

    var body: some View {
        ScrollView(showsIndicators: false) {

            VStack(alignment: .leading, spacing: 18) {

                // MARK: - Header
                HStack(spacing: 10) {
                    whHeadingAccentBar()
                    Text("Teams")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)
                }
                .padding(.horizontal)
                .padding(.top)

                if viewModel.isLoading {
                    ProgressView()
                        .tint(Color.whYellow)
                        .padding(.top, 30)
                }

                VStack(spacing: 14) {

                    ForEach(viewModel.teams) { team in
                        ManTeamCard(
                            teamName: team.teamName,
                            progress: team.projectStatus.lowercased() == "completed" ? 1.0 : 0.6,
                            progressColor: Color.whYellow,
                            teamSize: "\(team.teamSize)",
                            manager: team.managerName,
                            rightTitle: "Project",
                            rightValue: team.projectTitle,
                            highlightColor: Color.whText,
                            onViewTap: {
                                selectedTeam = team   // 👈 SET TEAM
                            }
                        )
                    }

                }
                .padding(.horizontal)

                Spacer(minLength: 30)
            }
        }
        .navigationDestination(item: $selectedTeam) { team in
                    TeamDetailView(teamId: team.id)   // 👈 SAME AS DIRECTOR
                }
        .background(Color.whWhite)
        .onAppear {
            viewModel.fetchTeams()
        }
    }
}


//
// MARK: - Team Card
//
struct ManTeamCard: View {

    let teamName: String
    let progress: Double?
    let progressColor: Color

    let teamSize: String
    let manager: String

    let rightTitle: String
    let rightValue: String
    let highlightColor: Color

    let onViewTap: () -> Void   // 👈 ADD THIS

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack {
                Text(teamName)
                    .font(.headline)
                    .foregroundColor(Color.whText)

                Spacer()

                Text("View")
                    .font(.caption.weight(.bold))
                    .foregroundColor(Color.whText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Color.whYellow)
                    .cornerRadius(8)
                    .onTapGesture {
                        onViewTap()   // 👈 NAVIGATE
                    }
            }

            if let progress {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Progress")
                        .font(.caption)
                        .foregroundColor(Color.whTextMuted)

                    ProgressView(value: progress)
                        .tint(progressColor)
                }
            }

            HStack {

                VStack(alignment: .leading, spacing: 4) {
                    Text("Team Size")
                        .font(.caption)
                        .foregroundColor(Color.whTextMuted)
                    Text(teamSize)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.whText)
                }

                Spacer()

                VStack(alignment: .leading, spacing: 4) {
                    Text("Managed By")
                        .font(.caption)
                        .foregroundColor(Color.whTextMuted)
                    Text(manager)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.whText)
                }

                Spacer()

                VStack(alignment: .leading, spacing: 4) {
                    Text(rightTitle)
                        .font(.caption)
                        .foregroundColor(Color.whTextMuted)
                    Text(rightValue)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(highlightColor)
                }
            }
        }
        .padding()
        .whCardStyle(cornerRadius: 12)
    }
}



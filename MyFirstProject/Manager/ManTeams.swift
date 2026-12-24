//
//  ManTeams.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.
//

//
//  DirTeam.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.
//

import SwiftUI

struct ManTeamDetailView: View {

    var body: some View {
        VStack(spacing: 0) {

            // MARK: - Header
            HStack(spacing: 12) {
                

                Text("Team A")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)
                    .padding(.leading)

                Spacer()
            }
            .padding()
            .whHeaderStyle()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {

                    // MARK: - Managers
                    Text("Managers")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)

                    ManagerView(
                        imageName: "person.circle.fill",
                        name: "Sarah Williams",
                        role: "Team Lead"
                    )

                    // MARK: - Team Members
                    Text("Team Members")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)

                    HStack(spacing: 26) {
                        MemberView(name: "Sarah Williams", role: "Team Lead")
                        MemberView(name: "Sarah Williams", role: "Team Lead")
                        MemberView(name: "Sarah Williams", role: "Team Lead")
                    }

                    // MARK: - Project Details
                    Text("Project Details")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)

                    ProjectDetailCard(
                        title: "Mobile App Redesign",
                        progress: 0.75
                    )

                    Spacer(minLength: 30)
                }
                .padding()
            }
        }
        .background(Color.whWhite)
    }
}

// MARK: - Manager View
struct ManManagerView: View {
    let imageName: String
    let name: String
    let role: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: imageName)
                .resizable()
                .frame(width: 70, height: 70)
                .foregroundColor(Color.whYellow)
                .clipShape(Circle())

            Text(name)
                .font(.headline)
                .foregroundColor(Color.whText)

            Text(role)
                .font(.subheadline)
                .foregroundColor(Color.whTextMuted)
        }
    }
}
// MARK: - Member View
struct ManMemberView: View {
    let name: String
    let role: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "person.circle.fill")
                .resizable()
                .frame(width: 64, height: 64)
                .foregroundColor(Color.whYellow)
                .clipShape(Circle())

            Text(name)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Color.whText)
                .multilineTextAlignment(.center)

            Text(role)
                .font(.caption)
                .foregroundColor(Color.whTextMuted)
        }
        .frame(maxWidth: .infinity)
    }
}
// MARK: - Project Detail Card
struct ManProjectDetailCard: View {
    let title: String
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundColor(Color.whText)

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(Color.whYellow)
                    .fontWeight(.semibold)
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
        }
        .padding()
        .whCardStyle(cornerRadius: 16)
    }
}

#Preview {
    ManTeamDetailView()
}

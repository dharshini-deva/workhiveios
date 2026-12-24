//
//  DirTeam.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.
//

import SwiftUI

struct TeamDetailView: View {

    let teamId: Int
    @StateObject private var viewModel = DirectorTeamDetailViewModel()

    var body: some View {
        VStack(spacing: 0) {

            // Header
            HStack {
                Text(viewModel.teamName)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)

                Spacer()
            }
            .padding()
            .whHeaderStyle()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {

                    Text("Managers")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            ForEach(viewModel.managers) { manager in
                                PersonCardView(person: manager)
                            }
                        }
                        
                    }
                   

                    Text("Team Members")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)

                    let columns = [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ]

                    LazyVGrid(columns: columns, spacing: 24) {
                        ForEach(viewModel.members) { member in
                            PersonCardView(person: member)
                        }
                    }


                    Text("Project Details")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)

                    ProjectDetailCard(
                        title: viewModel.projectTitle,
                        progress: viewModel.progress
                    )
                }
                .padding()
            }
        }
        .background(Color.whWhite)
        .onAppear {
            viewModel.fetchTeamDetails(teamId: teamId)
        }
    }
}

struct PersonCardView: View {

    let person: TeamPerson

    var body: some View {
        VStack(spacing: 8) {

            AsyncImage(url: person.imageURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .foregroundColor(Color.whYellow)
                }
            }
            .frame(width: 70, height: 70)
            .clipShape(Circle())
            .overlay(Circle().stroke(Color.whYellowBorder, lineWidth: 1.5))

            Text(person.name)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Color.whText)
                .multilineTextAlignment(.center)

            Text(person.role)
                .font(.caption)
                .foregroundColor(Color.whTextMuted)
        }
        .frame(width: 100)
    }
}


// MARK: - Manager View
struct ManagerView: View {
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
struct MemberView: View {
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
struct ProjectDetailCard: View {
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



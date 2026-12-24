//
//  DirDashboard.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.
//

import SwiftUI


struct DirectorDashboardView: View {

    @Binding var path: NavigationPath
    @StateObject private var viewModel = DirectorRequestsViewModel()
    @StateObject private var projectViewModel = DirectorProjectsViewModel()


    var body: some View {
        VStack(spacing: 0) {

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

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

                            Text("Welcome back")
                                .foregroundColor(Color.whTextMuted)
                        }

                        Spacer()

                        Button {
                            path.append(AppRoute.dirNotifi)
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
                        StatCard(
                            title: "Active Projects",
                            value: "\(projectViewModel.activeProjectsCount)")
                        StatCard(
                            title: "Pending Approvals",
                            value: "\(viewModel.requests.count)"
                        )
                    }
                    .padding(.horizontal)

                    // MARK: - Approval Requests
                    HStack(spacing: 8) {
                        whHeadingAccentBar()
                        Text("Approval Requests")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color.whText)
                    }
                    .padding(.horizontal)

                    if viewModel.isLoading {
                        ProgressView()
                            .tint(Color.whYellow)
                            .padding()
                    } else if viewModel.requests.isEmpty {
                        Text("No pending requests")
                            .foregroundColor(Color.whTextMuted)
                            .padding(.horizontal)
                    } else {
                        VStack(spacing: 16) {
                            ForEach(viewModel.requests) { req in
                                ApprovalCard(
                                    requestId: req.id,
                                    title: req.title,
                                    project: req.projectId == 0
                                        ? "General Request"
                                        : "Project ID \(req.projectId)",
                                    requestedBy: req.managerName,
                                    value: req.value,
                                    urgent: req.requestType.lowercased() == "budget",
                                    onApprove: { id in
                                        viewModel.processRequest(
                                            requestId: id,
                                            action: "approve"
                                        )
                                    },
                                    onReject: { id in
                                        viewModel.processRequest(
                                            requestId: id,
                                            action: "reject"
                                        )
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.top)
            }
            .onAppear {
                
                viewModel.fetchDirectorRequests(status: "pending")
                projectViewModel.fetchProjects() 
            }

        }
        .background(Color.whWhite)
    }
}


//# MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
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
        .whCardStyle(cornerRadius: 14, highlighted: true)
    }
}
// MARK: - Approval Card
struct ApprovalCard: View {

    let requestId: Int
    let title: String
    let project: String
    let requestedBy: String
    let value: String
    let urgent: Bool

    let onApprove: (Int) -> Void
    let onReject: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(Color.whText)

                    Text(project)
                        .foregroundColor(Color.whTextMuted)
                        .font(.subheadline)
                }

                Spacer()

                if urgent {
                    Text("Urgent")
                        .font(.caption.weight(.bold))
                        .foregroundColor(Color.whText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.whYellowSoft)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.whText, lineWidth: 1.2)
                        )
                        .cornerRadius(10)
                }
            }

            HStack {
                Text("Requested by \(requestedBy)")
                    .foregroundColor(Color.whTextMuted)
                    .font(.subheadline)

                Spacer()

                Text(value)
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.whYellowSoft)
                    .cornerRadius(8)
            }

            HStack(spacing: 12) {

                Button {
                    onApprove(requestId)
                } label: {
                    Text("Approve")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(WHPrimaryButtonStyle(cornerRadius: 10))

                Button {
                    onReject(requestId)
                } label: {
                    Text("Reject")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(WHSecondaryButtonStyle(cornerRadius: 10))
            }
        }
        .padding()
        .whCardStyle(cornerRadius: 16)
    }
}



struct TabItem: View {
    let icon: String
    let title: String
    var active: Bool = false

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(active ? Color.whYellow : Color.whTextMuted)

            Text(title)
                .font(.caption)
                .fontWeight(active ? .bold : .regular)
                .foregroundColor(active ? Color.whText : Color.whTextMuted)
        }
        .frame(maxWidth: .infinity)
    }
}


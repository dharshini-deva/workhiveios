//
//  HrDashboard.swift
//  WorkHive
//
//  HR Dashboard – FINAL (As Requested)
//

import SwiftUI
import Combine

struct DashboardView: View {

    // MARK: - State
    @State private var searchText: String = ""
    @AppStorage("hrId") private var hrId: String = ""
    @AppStorage("employeeId") private var employeeId: String = ""

    // ✅ CORRECT ViewModel (LIST)
    @StateObject private var employeeVM = HrEmployeeViewModel()

    // MARK: - Navigation
    @Binding var path: NavigationPath

    var body: some View {
        VStack(spacing: 0) {

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - Header
                    HStack(spacing: 10) {
                        whHeadingAccentBar()
                        Text("Dashboard")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(Color.whText)

                        Spacer()
                    }
                    .padding(.horizontal)

                    // MARK: - Profile Card
                    Button {
                        path.append(AppRoute.hrpro)
                    } label: {
                        HStack(spacing: 16) {

                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .frame(width: 56, height: 56)
                                .foregroundColor(Color.whYellow)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Welcome Back")
                                    .foregroundColor(Color.whTextMuted)

                                Text("Alex Williams")
                                    .font(.headline)
                                    .foregroundColor(Color.whText)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(Color.whYellow)
                                .fontWeight(.semibold)
                        }
                    }
                    .buttonStyle(.plain)
                    .padding()
                    .whCardStyle(cornerRadius: 16, highlighted: true)
                    .padding(.horizontal)

                    // MARK: - Quick Actions
                    HStack(spacing: 8) {
                        whHeadingAccentBar()
                        Text("Quick Actions")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color.whText)
                    }
                    .padding(.horizontal)

                    HStack(spacing: 16) {

                        Button {
                            path.append(AppRoute.hrLeave)
                        } label: {
                            QuickActionCard(
                                title: "Leave Requests",
                                color: Color.whYellow,
                                textColor: Color.whText
                            )
                        }
                        .buttonStyle(.plain)

                        Button {
                            path.append(AppRoute.Hrnotifi)
                        } label: {
                            QuickActionCard(
                                title: "Notifications",
                                color: Color.whYellowSoft,
                                textColor: Color.whText
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)

                    // MARK: - Employee Directory
                    HStack(spacing: 8) {
                        whHeadingAccentBar()
                        Text("Employee Directory")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color.whText)
                    }
                    .padding(.horizontal)

                    // Search Bar (UI only – logic optional)
                    TextField("Search employees...", text: $searchText, prompt: Text("Search employees...").foregroundColor(Color.whTextMuted.opacity(0.75)))
                        .foregroundColor(Color.whText)
                        .padding()
                        .whInputStyle(cornerRadius: 14)
                        .padding(.horizontal)

                    // MARK: - Employee List
                    VStack(spacing: 14) {

                        if employeeVM.isLoading {
                            ProgressView()
                                .tint(Color.whYellow)
                                .padding()
                        }

                        if let error = employeeVM.errorMessage {
                            Text(error)
                                .foregroundColor(Color.whText)
                                .fontWeight(.medium)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .whCardStyle(cornerRadius: 12, highlighted: true)
                        }

                        ForEach(employeeVM.employees) { user in
                            Button {
                                employeeId = String(user.id)   // ✅ correct
                                path.append(AppRoute.hrEmployeeDetail)
                            } label: {
                                EmployeeRow(user: user)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.top)
            }
            .onAppear {
                employeeVM.fetchEmployees()
            }
        }
        .background(Color.whWhite)
    }
}

//
// MARK: - Quick Action Card
//
struct QuickActionCard: View {
    let title: String
    let color: Color
    let textColor: Color

    var body: some View {
        Text(title)
            .fontWeight(.bold)
            .foregroundColor(textColor)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(color)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.whYellow, lineWidth: 1.5)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

//
// MARK: - Employee Row
struct EmployeeRow: View {

    let user: HrUser

    var body: some View {

        HStack(spacing: 14) {

            AsyncImage(url: profileImageURL(user.profile_image)) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .tint(Color.whYellow)
                        .frame(width: 48, height: 48)

                case .success(let image):
                    image.resizable()
                        .scaledToFill()
                        .frame(width: 48, height: 48)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.whYellow, lineWidth: 1.5))

                default:
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 48, height: 48)
                        .foregroundColor(Color.whYellow)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(user.full_name)
                    .font(.headline)
                    .foregroundColor(Color.whText)
                Text(user.role)
                    .foregroundColor(Color.whTextMuted)
                Text(user.status_text)
                    .font(.caption)
                    .foregroundColor(Color.whTextMuted)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(Color.whYellow)
                .fontWeight(.semibold)
        }
        .padding()
        .whCardStyle(cornerRadius: 16)
    }
}


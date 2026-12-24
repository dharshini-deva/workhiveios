//
//  AdminDashboard.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.
//

import SwiftUI

struct AdminHomeView: View {

    @State private var selectedRole: String = "All"
    @StateObject private var vm = AdminUserViewModel()

    @Binding var path: NavigationPath

    // ✅ Filtered users based on role
    var filteredUsers: [AdminUser] {
        if selectedRole == "All" {
            return vm.users
        }
        return vm.users.filter { $0.role == selectedRole }
    }

    var body: some View {

        VStack {
            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    HStack(spacing: 10) {
                        whHeadingAccentBar()
                        Text("Welcome Back")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(Color.whText)
                    }

                    // MARK: - Role Filter
                    Text("Select Role")
                        .font(.headline)
                        .foregroundColor(Color.whText)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {

                            // ✅ All tab
                            RoleChip(
                                title: "All",
                                selected: selectedRole == "All"
                            ) {
                                selectedRole = "All"
                            }

                            // ✅ Dynamic roles
                            ForEach(vm.roles, id: \.self) { role in
                                RoleChip(
                                    title: role,
                                    selected: selectedRole == role
                                ) {
                                    selectedRole = role
                                }
                            }
                        }
                    }

                    // MARK: - User List
                    if vm.isLoading {
                        ProgressView()
                            .tint(Color.whYellow)
                            .frame(maxWidth: .infinity)
                    } else {

                        VStack(spacing: 16) {
                            ForEach(filteredUsers) { user in
                                AdminUserCard(
                                    user: user,
                                    onEdit: {
                                        path.append(AppRoute.adminuseredit(user))
                                    },
                                    onDelete: {
                                        vm.deleteUser(userId: user.id)
                                    }
                                )
                            }

                        }
                    }
                }
                .padding()
            }
        }
        .background(Color.whWhite)
        .onAppear {
            vm.fetchUsers()
        }
    }
}


//////////////////////////////////////////////////////////
// MARK: - Components
//////////////////////////////////////////////////////////

struct RoleChip: View {
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(selected ? .bold : .medium)
                .padding(.vertical, 10)
                .padding(.horizontal, 18)
                .background(
                    selected ? Color.whYellow : Color.whWhite
                )
                .foregroundColor(Color.whText)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(selected ? Color.whYellow : Color.whYellowBorder, lineWidth: 1.2)
                )
        }
    }
}

struct AdminUserCard: View {

    let user: AdminUser
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack {

            VStack(alignment: .leading, spacing: 6) {
                Text(user.full_name)
                    .font(.headline)
                    .foregroundColor(Color.whText)

                Text(user.role)
                    .font(.subheadline)
                    .foregroundColor(Color.whTextMuted)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 10) {
                Button("Edit") {
                    onEdit()
                }
                .font(.subheadline.weight(.bold))
                .foregroundColor(Color.whText)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(Color.whYellow)
                .cornerRadius(8)

                Button("Delete") {
                    onDelete()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color.whText)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.whText, lineWidth: 1.2)
                )
            }
        }
        .padding()
        .whCardStyle(cornerRadius: 16)
    }
}





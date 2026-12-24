import SwiftUI

struct HrLeaveView: View {

    @Binding var path: NavigationPath
    

    @StateObject private var viewModel = HrLeaveViewModel()
    @State private var selectedTab: LeaveTab = .all

    var filteredLeaves: [HrLeave] {
        switch selectedTab {
        case .all:
            return viewModel.leaves
        case .pending:
            return viewModel.leaves.filter {
                $0.status.lowercased() == "pending"
            }
        case .approved:
            return viewModel.leaves.filter {
                $0.status.lowercased() == "approved"
            }
        case .rejected:
            return viewModel.leaves.filter {
                $0.status.lowercased() == "rejected"
            }
        }
    }


    var body: some View {
        VStack(spacing: 0) {

            // MARK: - Header
            HStack {
                Text("Leave Management")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)
                Spacer()
            }
            .padding()
            .whHeaderStyle()

            // MARK: - Tabs
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    tabButton(.all)
                    tabButton(.pending)
                    tabButton(.approved)
                    tabButton(.rejected)
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }

            // MARK: - Leave List
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {

                    ForEach(filteredLeaves, id: \.id) { leave in
                        leaveCard(leave)
                    }

                    if filteredLeaves.isEmpty {
                        Text("No leave requests")
                            .foregroundColor(Color.whTextMuted)
                            .padding(.top, 40)
                    }
                }
                .padding()
            }
        }
        .background(Color.whWhite)
        .onAppear {
            viewModel.fetchLeaves()
        }
    }

    // MARK: - Leave Card (INLINE)
    private func leaveCard(_ leave: HrLeave) -> some View {
        VStack(alignment: .leading, spacing: 14) {

            // MARK: - Status Badge
            HStack {
                Spacer()

                Text(leave.status.capitalized)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(statusBackground(leave.status))
                    .foregroundColor(Color.whText)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(statusBorder(leave.status), lineWidth: 1.2)
                    )
            }

            // MARK: - Leave Details
            Text("Employee: \(leave.employeeName)")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(Color.whText)

            
            Text("Type: \(leave.leaveType)")
                .font(.subheadline)
                .foregroundColor(Color.whText)

            Text("Dates: \(leave.startDate) - \(leave.endDate)")
                .font(.subheadline)
                .foregroundColor(Color.whText)

            Text("Duration: \(leave.duration)")
                .font(.subheadline)
                .foregroundColor(Color.whText)

            Text("Reason")
                .fontWeight(.semibold)
                .foregroundColor(Color.whText)

            Text(leave.reason)
                .foregroundColor(Color.whTextMuted)

            // MARK: - Action Buttons (ONLY for Pending)
            if leave.status.lowercased() == "pending" {
                HStack(spacing: 12) {

                    // Reject Button
                    Button {
                        viewModel.processLeave(
                            leaveId: leave.id,
                            action: "reject"
                        )

                    } label: {
                        Text("Reject")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .foregroundColor(Color.whText)
                            .background(Color.whWhite)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.whText, lineWidth: 1.3)
                            )
                    }

                    // Approve Button
                    Button {
                        viewModel.processLeave(
                            leaveId: leave.id,
                            
                            action: "accept"
                        )
                    } label: {
                        Text("Approve")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(WHPrimaryButtonStyle(cornerRadius: 10))
                }
                .padding(.top, 6)
            }
        }
        .padding()
        .whCardStyle(cornerRadius: 14)
    }


    // MARK: - Helpers
    private func tabButton(_ tab: LeaveTab) -> some View {
        Button {
            selectedTab = tab
        } label: {
            Text(tab.rawValue)
                .font(.subheadline)
                .fontWeight(selectedTab == tab ? .bold : .medium)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(selectedTab == tab ? Color.whYellow : Color.whWhite)
                .foregroundColor(Color.whText)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(selectedTab == tab ? Color.whYellow : Color.whYellowBorder, lineWidth: 1.2)
                )
        }
    }

    private func statusBackground(_ status: String) -> Color {
        switch status.lowercased() {
        case "approved":
            return Color.whYellow
        case "rejected":
            return Color.whWhite
        default:
            return Color.whYellowSoft
        }
    }

    private func statusBorder(_ status: String) -> Color {
        switch status.lowercased() {
        case "approved":
            return Color.whYellow
        case "rejected":
            return Color.whText
        default:
            return Color.whYellow
        }
    }
}

// MARK: - Tabs Enum
enum LeaveTab: String {
    case all = "All"
    case pending = "Pending"
    case approved = "Approved"
    case rejected = "Rejected"
}

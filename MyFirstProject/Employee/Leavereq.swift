import SwiftUI

struct EmpLeaveRequestView: View {

    @Binding var path: NavigationPath

    // MARK: - Backend mapped fields
    @State private var leaveType: String = "Casual Leave"
    @State private var startDate: String = "2025-01-10"
    @State private var endDate: String = "2025-01-12"
    @State private var duration: String = "3 days"
    @State private var reason: String = ""
    @State private var status: String = "pending"

    @AppStorage("employeeId") private var employeeId: String = ""


    @StateObject private var viewModel = EmpLeaveViewModel()

    @State private var showAlert: Bool = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {

                // MARK: - Title
                HStack(spacing: 10) {
                    whHeadingAccentBar()
                    Text("Leave Request")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)
                    Spacer()
                }
                .padding(.top)

                // MARK: - Leave Type
                readOnlyField(title: "Leave Type", value: leaveType)

                // MARK: - Start Date
                readOnlyField(title: "Start Date", value: startDate)

                // MARK: - End Date
                readOnlyField(title: "End Date", value: endDate)

                // MARK: - Duration
                readOnlyField(title: "Duration", value: duration)

                // MARK: - Reason (Editable)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Reason")
                        .font(.headline)
                        .foregroundColor(Color.whText)

                    TextEditor(text: $reason)
                        .scrollContentBackground(.hidden)
                        .foregroundColor(Color.whText)
                        .frame(height: 120)
                        .padding(10)
                        .whInputStyle()
                }

                // MARK: - Status (Read-only)
                HStack {
                    Text("Status")
                        .font(.headline)
                        .foregroundColor(Color.whText)

                    Spacer()

                    Text(status.capitalized)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(statusBackground)
                        .foregroundColor(Color.whText)
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(statusBorder, lineWidth: 1.2)
                        )
                }

                // MARK: - Submit Button
                Button {
                    viewModel.reason = reason
                    viewModel.leaveType = leaveType

                    viewModel.submitLeave(userId: employeeId) { success, message in
                        showAlert = true
                        if success {
                            status = "pending"   // system state
                        }
                    }
                } label: {
                    Text(viewModel.isLoading ? "Submitting..." : "Submit Request")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(WHPrimaryButtonStyle(cornerRadius: 12))
                .opacity((viewModel.isLoading || reason.isEmpty) ? 0.55 : 1.0)
                .disabled(viewModel.isLoading || reason.isEmpty)

                Spacer(minLength: 30)
            }
            .padding()
            .alert("Leave Request", isPresented: $showAlert) {
                Button("OK") {
                    if viewModel.isSuccess {
                        path.removeLast()
                    }
                }
            } message: {
                Text(viewModel.errorMessage ?? "Leave request submitted successfully")
            }
        }
        .background(Color.whWhite)
    }

    // MARK: - Status Color
    private var statusBackground: Color {
        switch status.lowercased() {
        case "approved":
            return Color.whYellow
        case "rejected":
            return Color.whWhite
        default:
            return Color.whYellowSoft // pending
        }
    }

    private var statusBorder: Color {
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

//
// MARK: - Reusable Read-Only Field
//
private extension EmpLeaveRequestView {

    func readOnlyField(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
                .foregroundColor(Color.whText)

            Text(value)
                .foregroundColor(Color.whText)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .whInputStyle()
        }
    }
}

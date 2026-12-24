import SwiftUI

struct ManagerTaskDetailView: View {
    @Binding var path: NavigationPath
    let task: ManagerPendingTask
    @AppStorage("managerId") private var managerId: String = ""

    @State private var comments: String = ""
    @State private var isLoading: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    var body: some View {
        VStack(spacing: 0) {
            
            // MARK: - Header
            HStack {
                Button {
                    path.removeLast()
                } label: {
                    Image(systemName: "arrow.left")
                        .font(.title2)
                        .foregroundColor(Color.whText)
                }
                
                Text("Task Details")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)
                    .frame(maxWidth: .infinity)
                
                Spacer().frame(width: 24) // Balance the back button
            }
            .padding()
            .whHeaderStyle()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Task Info Card
                    VStack(alignment: .leading, spacing: 16) {
                        detailRow(title: "Task Name", value: task.task_name)
                        Divider().background(Color.whYellowBorder)
                        detailRow(title: "Project", value: task.project_title)
                        Divider().background(Color.whYellowBorder)
                        detailRow(title: "Employee", value: task.employee_name)
                        Divider().background(Color.whYellowBorder)
                        detailRow(title: "Submitted On", value: task.displayDate)
                        Divider().background(Color.whYellowBorder)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(Color.whTextMuted)
                            Text(task.description)
                                .font(.body)
                                .foregroundColor(Color.whText)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .whCardStyle(cornerRadius: 12)
                    
                    // Review Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Manager Review")
                            .font(.headline)
                            .foregroundColor(Color.whText)
                        
                        TextEditor(text: $comments)
                            .scrollContentBackground(.hidden)
                            .foregroundColor(Color.whText)
                            .frame(height: 100)
                            .padding(8)
                            .whInputStyle(cornerRadius: 8)
                        
                        HStack(spacing: 16) {
                            // Reject Button
                            Button {
                                updateTaskStatus(status: "rejected")
                            } label: {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: Color.whText))
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                } else {
                                    Text("Reject")
                                        .fontWeight(.semibold)
                                        .foregroundColor(Color.whText)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.whWhite)
                                        .cornerRadius(10)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(Color.whText, lineWidth: 1.5)
                                        )
                                }
                            }
                            .disabled(isLoading)

                            // Approve Button
                            Button {
                                updateTaskStatus(status: "approved")
                            } label: {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: Color.whText))
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                } else {
                                    Text("Approve")
                                        .fontWeight(.bold)
                                        .foregroundColor(Color.whText)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                }
                            }
                            .buttonStyle(WHPrimaryButtonStyle(cornerRadius: 10))
                            .disabled(isLoading)
                        }
                    }
                    .padding()
                    .whCardStyle(cornerRadius: 12)
                }
                .padding()
            }
        }
        .background(Color.whWhite)
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Status"),
                message: Text(alertMessage),
                dismissButton: .default(Text("OK")) {
                    if alertMessage.contains("successfully") {
                        path.removeLast()
                    }
                }
            )
        }
    }

    // MARK: - Helper Views
    private func detailRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(Color.whTextMuted)
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Color.whText)
        }
    }

    // MARK: - Action
    private func updateTaskStatus(status: String) {
        guard let url = URL(string: ServiceApi.managerReviewTask) else { return }
        
        isLoading = true
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        // Encode parameters
        let bodyParameters = [
            "task_id": "\(task.id)",
            "status": status,
            "comment": comments,
            "manager_id": managerId
        ]
        
        let bodyString = bodyParameters.map { "\($0.key)=\($0.value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")" }.joined(separator: "&")
        
        request.httpBody = bodyString.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            DispatchQueue.main.async {
                self.isLoading = false
                
                if let error = error {
                    self.alertMessage = error.localizedDescription
                    self.showAlert = true
                    return
                }
                
                guard let data = data else {
                    self.alertMessage = "No response from server"
                    self.showAlert = true
                    return
                }
                
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let success = json["success"] as? Bool, success {
                        self.alertMessage = "Task \(status) successfully."
                    } else {
                        self.alertMessage = "Failed to update task status."
                    }
                } catch {
                    self.alertMessage = "Server error: \(error.localizedDescription)"
                }
                self.showAlert = true
            }
        }.resume()
    }
}

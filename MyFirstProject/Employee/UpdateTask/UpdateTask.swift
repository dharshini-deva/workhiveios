import SwiftUI

struct UpdateTodayTaskView: View {

    @Binding var path: NavigationPath
    @StateObject private var viewModel = UpdateTaskViewModel()

    var body: some View {
        VStack(spacing: 0) {

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {

                    // MARK: - Header
                    HStack(spacing: 10) {
                        whHeadingAccentBar()
                        Text("Update Today’s Task")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color.whText)
                    }
                    .padding(.top)
                        
                    // MARK: - Select Project
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Select Project")
                            .font(.headline)
                            .foregroundColor(Color.whText)
                            
                        Menu {
                            ForEach(viewModel.projects) { project in
                                Button(project.title) {
                                    viewModel.selectedProjectId = project.id
                                }
                            }
                        } label: {
                            HStack {
                                Text(
                                    viewModel.projects.first(where: { $0.id == viewModel.selectedProjectId })?.title ?? "Select Project"
                                )
                                .foregroundColor(viewModel.selectedProjectId.isEmpty ? Color.whTextMuted : Color.whText)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.down")
                                    .foregroundColor(Color.whYellow)
                                    .fontWeight(.semibold)
                            }
                            .padding()
                            .whInputStyle()
                        }
                    }

                    // MARK: - Task Name
                    inputField(
                        title: "Task Name",
                        text: $viewModel.taskName
                    )

                    // MARK: - Status
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Status")
                            .font(.headline)
                            .foregroundColor(Color.whText)
                            
                        Menu {
                            Button("In Progress") { viewModel.status = "In Progress" }
                            Button("Completed") { viewModel.status = "Completed" }
                            Button("Pending") { viewModel.status = "Pending" }
                        } label: {
                            HStack {
                                Text(viewModel.status.isEmpty ? "Select Status" : viewModel.status)
                                    .foregroundColor(viewModel.status.isEmpty ? Color.whTextMuted : Color.whText)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(Color.whYellow)
                                    .fontWeight(.semibold)
                            }
                            .padding()
                            .whInputStyle()
                        }
                    }

                    // MARK: - Description
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Description")
                            .font(.headline)
                            .foregroundColor(Color.whText)

                        TextEditor(text: $viewModel.description)
                            .scrollContentBackground(.hidden)
                            .foregroundColor(Color.whText)
                            .frame(height: 180)
                            .padding(10)
                            .whInputStyle()
                    }

                    Spacer(minLength: 40)
                }
                .padding()
            }
            .onAppear {
                viewModel.fetchProjects()
            }

            // MARK: - Update Button
            Button {
                viewModel.submitTask()
            } label: {
                Text(viewModel.isLoading ? "Updating..." : "Update Task")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(WHPrimaryButtonStyle(cornerRadius: 12))
            .opacity(viewModel.isLoading ? 0.6 : 1.0)
            .disabled(viewModel.isLoading)
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
        .background(Color.whWhite)
        .alert(viewModel.alertMessage, isPresented: $viewModel.showAlert) {
            Button("OK") {
                if viewModel.alertMessage.contains("successfully") {
                    path.removeLast()
                }
            }
        }
    }
}

// MARK: - Reusable Input Field
private extension UpdateTodayTaskView {

    func inputField(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
                .foregroundColor(Color.whText)

            TextField("", text: text, prompt: Text("Enter \(title)").foregroundColor(Color.whTextMuted.opacity(0.75)))
                .foregroundColor(Color.whText)
                .padding()
                .whInputStyle()
        }
    }
}

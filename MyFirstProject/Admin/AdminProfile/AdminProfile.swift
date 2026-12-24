import SwiftUI

struct AdminProfileView: View {

    @Binding var path: NavigationPath
    @State private var showLogoutAlert = false

    // Edit State
    @State private var isEditing = false
    @State private var editedName = ""
    @State private var editedEmail = ""
    @State private var editedPhone = ""
    @State private var editedDob = Date()
    @State private var showValidationError = false
    @State private var validationMessage = ""
    
    @StateObject private var viewModel = adminProfileViewModel()

    var body: some View {
        VStack(spacing: 0) {

            // MARK: - Header
            HStack {
                Text("Profile")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)
                    .padding(.leading)
                
                Spacer()
                
                Button(action: {
                    if isEditing {
                        saveProfile()
                    } else {
                         startEditing()
                    }
                }) {
                    Text(isEditing ? "Save" : "Edit")
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(isEditing ? Color.whYellow : Color.whWhite)
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.whYellow, lineWidth: 1.5)
                        )
                }
                .padding(.trailing)
            }
            .padding()
            .whHeaderStyle()

            ScrollView(showsIndicators: false) {

                if viewModel.isLoading {
                    ProgressView("Loading...")
                        .tint(Color.whYellow)
                        .foregroundColor(Color.whTextMuted)
                        .padding(.top, 40)
                }

                if let user = viewModel.userData {
                  
                    VStack(spacing: 28) {

                        // MARK: - Profile Photo
                        VStack(spacing: 12) {
                            AsyncImage(url: URL(string: ServiceApi.BaseUrl+"\(user.profileImage)")) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()
                                        .tint(Color.whYellow)
                                        .frame(width: 110, height: 110)

                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 110, height: 110)
                                        .clipShape(Circle())
                                        .overlay(Circle().stroke(Color.whYellow, lineWidth: 2))

                                case .failure:
                                    Image(systemName: "person.circle.fill")
                                        .resizable()
                                        .frame(width: 110, height: 110)
                                        .foregroundColor(Color.whYellow)

                                @unknown default:
                                    EmptyView()
                                }
                            }

                           // Text(user.fullName)
                             //   .font(.headline)
                        }


                        // MARK: - Profile Details
                        VStack(alignment: .leading, spacing: 22) {
                            
                            EditableProfileField(
                                title: "Full Name",
                                text: $editedName,
                                isEditing: isEditing,
                                date: .constant(Date())
                            )
                            
                            EditableProfileField(
                                title: "Role",
                                text: .constant(user.role),
                                isEditing: false, 
                                date: .constant(Date())
                            )
                            
                            EditableProfileField(
                                title: "Date of Birth",
                                text: .constant(""),
                                isEditing: isEditing,
                                isDate: true,
                                date: $editedDob
                            )
                            
                            EditableProfileField(
                                title: "Phone Number",
                                text: $editedPhone,
                                isEditing: isEditing,
                                keyboardType: .numberPad,
                                date: .constant(Date())
                            )
                            
                            EditableProfileField(
                                title: "Email Address",
                                text: $editedEmail,
                                isEditing: isEditing,
                                keyboardType: .emailAddress,
                                date: .constant(Date())
                            )
                        }

                        // MARK: - Logout
                        Button {
                            showLogoutAlert = true
                        } label: {
                            Text("Logout")
                                .fontWeight(.bold)
                                .foregroundColor(Color.whText)
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                        .buttonStyle(WHPrimaryButtonStyle(cornerRadius: 14))
                        .alert("Logout", isPresented: $showLogoutAlert) {
                            Button("Cancel", role: .cancel) {}
                            Button("Logout", role: .destructive) {
                                path.append(AppRoute.login)
                            }
                        } message: {
                            Text("Are you sure want to logout?")
                        }
                    }
                    .padding()
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(Color.whText)
                        .fontWeight(.medium)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .whCardStyle(cornerRadius: 12, highlighted: true)
                        .padding(.horizontal)
                }
            }
        }
        .background(Color.whWhite)
        .onAppear {
            viewModel.getProfile()
        }
        .onChange(of: viewModel.userData?.id) { _ in
            if let user = viewModel.userData {
                editedName = user.fullName
                editedEmail = user.email
                editedPhone = user.phone
                
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd"
                if let date = formatter.date(from: user.dob) {
                    editedDob = date
                }
            }
        }
        .alert("Validation Error", isPresented: $showValidationError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(validationMessage)
        }
    }
    
    private func startEditing() {
        guard let user = viewModel.userData else { return }
        editedName = user.fullName
        editedEmail = user.email
        editedPhone = user.phone
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: user.dob) {
            editedDob = date
        }
        isEditing = true
    }
    
    private func saveProfile() {
        if editedName.isEmpty {
            validationMessage = "Name cannot be empty"
            showValidationError = true
            return
        }
        if !editedEmail.isValidEmail {
            validationMessage = "Please enter a valid email address"
            showValidationError = true
            return
        }
        if !editedPhone.isValidPhone {
            validationMessage = "Please enter a valid 10-digit phone number"
            showValidationError = true
            return
        }
        
        viewModel.updateProfile(
            fullName: editedName,
            email: editedEmail,
            phone: editedPhone,
            dob: editedDob
        ) { success, message in
            DispatchQueue.main.async {
                if success {
                    isEditing = false
                } else {
                    validationMessage = message
                    showValidationError = true
                }
            }
        }
    }
}

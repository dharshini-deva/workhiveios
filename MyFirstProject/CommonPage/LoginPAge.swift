//
//  LoginPage.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.
//

import SwiftUI


enum UserRole: String, CaseIterable {
    case Admin = "Admin"
    case Director = "Director"
    case Manager = "Manager"
    case HR = "HR"
    case Employee = "Employee"
    
  
}


   

struct LoginView: View {

   
    @Binding var path:NavigationPath
    

    @State var alert:Bool = false

    private let roles = ["Admin", "Director", "Manager", "HR", "Employee"]
    
    @StateObject var viewModel = LoginViewModel()
    
    @AppStorage("managerId") var managerId: String = "" //manager
    
    @AppStorage("DirectorId") var DirectorId: String = "" //director
    
    @AppStorage("employeeId") var employeeId: String = ""
// employee profile
    
    @AppStorage("hrId") var hrId: String = ""//hr profilr
    
    @AppStorage("AdminId") var AdminId: String = ""
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {

                Spacer(minLength: 30)

                // MARK: - App Icon + Title
                VStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.whYellow)
                            .frame(width: 58, height: 58)
                            .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)

                        Image(systemName: "cube.box.fill")
                            .foregroundColor(Color.whText)
                            .font(.system(size: 28))
                    }

                    Text("Welcome to WorkHive")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)

                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.whYellow)
                        .frame(width: 48, height: 3)

                    Text("Select your role to continue")
                        .font(.subheadline)
                        .foregroundColor(Color.whTextMuted)
                }

                // MARK: - Role Selection
                VStack(alignment: .leading, spacing: 8) {
                    Text("Role Selection")
                        .font(.headline)
                        .foregroundColor(Color.whText)

                    Menu {
                        ForEach(UserRole.allCases, id: \.self) { role in
                            
                            Button("\(role)") {
                                viewModel.selectedRole = "\(role)"
                                viewModel.selectedRoles = role
                            }
                        }
                    } label: {
                        HStack {
                            Text(viewModel.selectedRole.isEmpty ? "Select Role to Continue" : viewModel.selectedRole)
                                .foregroundColor(viewModel.selectedRole.isEmpty ? Color.whTextMuted : Color.whText)

                            Spacer()

                            Image(systemName: "chevron.down")
                                .foregroundColor(Color.whYellow)
                                .fontWeight(.semibold)
                        }
                        .padding()
                        .whInputStyle()
                    }
                }

                // MARK: - Email
                inputField(
                    icon: "envelope",
                    placeholder: "Email address",
                    text: $viewModel.email
                )

                // MARK: - Password
                inputField(
                    icon: "lock",
                    placeholder: "Password",
                    text: $viewModel.password,
                    isSecure: true
                )

                // MARK: - Login Button
                Button(action: {
      
                    viewModel.login { success, message in
//                        userID = viewModel.userData?.id ?? "" // Common
                        if success {
                            
                            switch viewModel.selectedRoles {
                            case .Admin:
                                AdminId = viewModel.userData?.id ?? ""
                                path.append(AppRoute.adminlogin)
                                
                            case .Employee:
                                employeeId = viewModel.userData?.id ?? ""
                                path.append(AppRoute.emplogin)

                            case .HR:
                                hrId = viewModel.userData?.id ?? ""
                                path.append(AppRoute.hrlogin)

                                
                            case .Director:
                                DirectorId = viewModel.userData?.id ?? ""
                                path.append(AppRoute.dirlogin)
                                
                            case .Manager:
                                managerId = viewModel.userData?.id ?? ""
                                path.append(AppRoute.manlogin)
                                
                            default:
                            print("1")
                            }
                            
                        }else {
                            alert = true
                        }
                    }
                    
                }) {
                    Text("Login")
                        .font(.headline)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.whYellow)
                        .foregroundColor(Color.whText)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                }
                .padding(.top, 6)


                // MARK: - Terms
                VStack(spacing: 4) {
                    Text("By continuing, you agree to our")
                        .font(.caption)
                        .foregroundColor(Color.whTextMuted)

                    HStack(spacing: 4) {
                        Text("Terms of Service")
                            .underline(color: Color.whYellow)
                            .fontWeight(.semibold)
                        Text("and")
                            .foregroundColor(Color.whTextMuted)
                        Text("Privacy Policy")
                            .underline(color: Color.whYellow)
                            .fontWeight(.semibold)
                    }
                    .font(.caption)
                    .foregroundColor(Color.whText)
                }
                .padding(.top, 10)

                Spacer(minLength: 30)
            }
            .padding()
            
            .alert("Alert", isPresented: $alert) {
                Button("Ok", role: .cancel) {}
            }message: {
                Text(viewModel.errorMessage ?? "")
            }
            
        }
        .background(Color.whWhite)
    }
}

// MARK: - Reusable Input Field
private extension LoginView {

    func inputField(
        icon: String,
        placeholder: String,
        text: Binding<String>,
        isSecure: Bool = false
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(Color.whYellow)
                .frame(width: 20)

            if isSecure {
                SecureField(placeholder, text: text, prompt: Text(placeholder).foregroundColor(Color.whTextMuted.opacity(0.75)))
                    .foregroundColor(Color.whText)
            } else {
                TextField(placeholder, text: text, prompt: Text(placeholder).foregroundColor(Color.whTextMuted.opacity(0.75)))
                    .foregroundColor(Color.whText)
                    .autocapitalization(.none)
            }
        }
        .padding()
        .whInputStyle()
    }
}


//
//  DirCreateNoti.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.
//

//
//  ManCreateNoti.swift
//  WorkHive
//
//  Created by SAIL01 on 15/12/25.
//

import SwiftUI

struct DirCreateNotificationView: View {
    
    @Binding var path: NavigationPath

    // MARK: - State
    @State private var title: String = ""
    @State private var description: String = ""

    var body: some View {
        VStack(spacing: 0) {

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - Title
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Title")
                            .font(.headline)
                            .foregroundColor(Color.whText)

                        TextField("Enter Project Title", text: $title, prompt: Text("Enter Project Title").foregroundColor(Color.whTextMuted.opacity(0.75)))
                            .foregroundColor(Color.whText)
                            .padding()
                            .whInputStyle()
                    }

                    // MARK: - Description
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Description")
                            .font(.headline)
                            .foregroundColor(Color.whText)

                        TextEditor(text: $description)
                            .scrollContentBackground(.hidden)
                            .foregroundColor(Color.whText)
                            .frame(height: 200)
                            .padding(10)
                            .whInputStyle()
                            .overlay(
                                Group {
                                    if description.isEmpty {
                                        Text("Enter Project Description")
                                            .foregroundColor(Color.whTextMuted.opacity(0.75))
                                            .padding(.top, 18)
                                            .padding(.leading, 16)
                                    }
                                },
                                alignment: .topLeading
                            )
                    }

                    // MARK: - Upload Files
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Upload Files")
                            .font(.headline)
                            .foregroundColor(Color.whText)

                        VStack(spacing: 12) {
                            Image(systemName: "icloud.and.arrow.up")
                                .font(.system(size: 40))
                                .foregroundColor(Color.whYellow)

                            Text("Click here to Upload Files")
                                .foregroundColor(Color.whTextMuted)
                        }
                        .frame(maxWidth: .infinity, minHeight: 140)
                        .whCardStyle(cornerRadius: 16, highlighted: true)
                    }

                    // MARK: - Send Notification Button
                    Button(action: {
                        // send notification action
                    }) {
                        Text("Send Notification")
                            .fontWeight(.bold)
                            .foregroundColor(Color.whText)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(WHPrimaryButtonStyle(cornerRadius: 14))
                    .padding(.top, 12)

                    Spacer(minLength: 20)
                }
                .padding()
            }
        }
        .background(Color.whWhite)
    }
}



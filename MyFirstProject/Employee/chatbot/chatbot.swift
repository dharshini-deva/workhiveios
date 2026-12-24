//
//  chatbot.swift
//  WorkHive
//
//  Created by SAIL on 23/01/26.
//

import SwiftUI

struct EmpChatbotView: View {

    @Binding var path: NavigationPath
    
    @StateObject private var vm = EmpChatbotViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {

            // HEADER
            HStack {
                Text("WorkHive Assistant")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.body.weight(.bold))
                        .foregroundColor(Color.whText)
                        .padding(6)
                }
            }
            .padding()
            .background(Color.whYellow)

            // MESSAGES
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 4) {
                        ForEach(vm.messages) { message in
                            ChatBubble(message: message)
                                .id(message.id)
                        }
                    }
                    .padding(.vertical, 10)
                }
                .background(Color.whWhite)
                .onChange(of: vm.messages.count) { _ in
                    if let lastId = vm.messages.last?.id {
                        proxy.scrollTo(lastId, anchor: .bottom)
                    }
                }
            }

            Divider()
                .background(Color.whYellowBorder)

            // INPUT BAR
            HStack(spacing: 12) {

                TextField("Ask something…", text: $vm.inputText, prompt: Text("Ask something…").foregroundColor(Color.whTextMuted.opacity(0.75)))
                    .foregroundColor(Color.whText)
                    .padding(12)
                    .whInputStyle(cornerRadius: 20)

                Button {
                    vm.sendMessage()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(Color.whText)
                        .padding(12)
                        .background(
                            vm.inputText.isEmpty ? Color.whYellowSoft : Color.whYellow
                        )
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.whYellow, lineWidth: 1)
                        )
                }
                .disabled(vm.inputText.isEmpty)
            }
            .padding()
            .background(Color.whWhite)
        }
        .background(Color.whWhite)
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

import SwiftUI

struct ChatBubble: View {

    let message: ChatMessage

    var body: some View {
        HStack {
            if message.isUser { Spacer() }

            Text(message.text)
                .padding(14)
                .foregroundColor(Color.whText)
                .background(
                    message.isUser ? Color.whYellow : Color.whYellowSoft
                )
                .cornerRadius(18)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(message.isUser ? Color.whYellow : Color.whYellowBorder, lineWidth: 1)
                )
                .frame(maxWidth: 260, alignment: message.isUser ? .trailing : .leading)

            if !message.isUser { Spacer() }
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
}

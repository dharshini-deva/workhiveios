//
//  EmpDashboardView.swift
//  WorkHive
//
//  FINAL – Dashboard with TODAY’S REMINDERS (COUNT ONLY)
//

import SwiftUI

struct EmpDashboardView: View {

    @Binding var path: NavigationPath

    @StateObject private var taskViewModel = EmpTaskViewModel()
    @StateObject private var reminderViewModel = ReminderViewModel()

    @AppStorage("employeeId") private var employeeId: String = ""

    // MARK: - TODAY’S REMINDERS ONLY
    private var todaysReminders: [ReminderItem] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let todayStr = formatter.string(from: Date())
        
        return reminderViewModel.reminders.filter { reminder in
            if reminder.repeat_everyday == 1 {
                return true
            }
            // Logic: Start Date <= Today <= End Date
            // Simple string comparison works for yyyy-MM-dd format
            let start = reminder.start_date
            let end = reminder.end_date ?? reminder.start_date
            
            return todayStr >= start && todayStr <= end
        }
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 18) {

                    headerView
                    summaryCards
                    todaysTasksSection
                    todaysReportSection
                }
                .padding(.bottom, 80) // only for scroll content
            }
            .background(Color.whWhite)
            .onAppear {
                taskViewModel.fetchEmployeeProjects()
                taskViewModel.fetchDailyTasks() // ✅ Fetch Updates
                reminderViewModel.fetchReminders()
            }

            chatbotButton
        }
        .background(Color.whWhite)
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 1)
        }
    }


}

// MARK: - HEADER
private extension EmpDashboardView {

    var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    whHeadingAccentBar()
                    Text("Dashboard")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.whText)
                }

                Text("Welcome back")
                    .font(.subheadline)
                    .foregroundColor(Color.whTextMuted)
            }

            Spacer()

            HStack(spacing: 14) {
                Button {
                    path.append(AppRoute.empleave)
                } label: {
                    Image(systemName: "briefcase")
                        .font(.title3)
                        .foregroundColor(Color.whText)
                        .padding(10)
                        .background(Color.whYellowSoft)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.whYellow, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    path.append(AppRoute.empnotifi)
                } label: {
                    Image(systemName: "bell")
                        .font(.title3)
                        .foregroundColor(Color.whText)
                        .padding(10)
                        .background(Color.whYellowSoft)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.whYellow, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
        .padding(.top)
    }
}

// MARK: - SUMMARY CARDS
private extension EmpDashboardView {

    var summaryCards: some View {
        HStack(spacing: 14) {

            // TASKS COUNT
            EmpSummaryCard(
                icon: "checkmark.circle",
                iconColor: Color.whYellow,
                title: "Projects",
                value: "\(taskViewModel.projects.count)",
                subtitle: "Assigned"
            )

            // HOURS → REMINDER COUNT (AS REQUESTED)
            EmpSummaryCard(
                icon: "clock",
                iconColor: Color.whYellow,
                title: "Schedule",
                value: "\(todaysReminders.count)",
                subtitle: "Logged today"
            )
        }
        .padding(.horizontal)
    }
}

// MARK: - TODAY’S TASKS LIST (REMINDERS)
private extension EmpDashboardView {

    var todaysTasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack(spacing: 8) {
                whHeadingAccentBar()
                Text("Today's Schedule")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)
            }

            if todaysReminders.isEmpty {
                Text("No reminders for today")
                    .font(.subheadline)
                    .foregroundColor(Color.whTextMuted)
                    .padding(.vertical, 8)
            } else {
                ForEach(todaysReminders) { reminder in
                    TaskRow(
                        title: reminder.title,
                        time: formatTime(reminder.start_time),
                        dotColor: Color.whYellow
                    )
                }
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - TODAY’S REPORT
private extension EmpDashboardView {

    var todaysReportSection: some View {
        VStack(alignment: .leading, spacing: 14) {

            HStack(spacing: 8) {
                whHeadingAccentBar()
                Text("Today's Report")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Color.whText)
            }

            VStack(spacing: 16) {
                HStack {
                    Text("Report Status :")
                        .font(.subheadline)
                        .foregroundColor(Color.whText)

                    Text(taskViewModel.dailyTasks.isEmpty ? "Not Updated" : "Updated")
                        .font(.caption.weight(.bold))
                        .foregroundColor(Color.whText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(taskViewModel.dailyTasks.isEmpty ? Color.whWhite : Color.whYellow)
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(taskViewModel.dailyTasks.isEmpty ? Color.whText : Color.whYellow, lineWidth: 1.2)
                        )

                    Spacer()
                }

                Button {
                    path.append(AppRoute.updatetask)
                } label: {
                    Text(taskViewModel.dailyTasks.isEmpty ? "Update Task" : "Edit Update")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(WHPrimaryButtonStyle(cornerRadius: 10))
            }
            .padding()
            .whCardStyle(cornerRadius: 12)
        }
        .padding(.horizontal)
    }
}

// MARK: - TIME FORMATTER
private extension EmpDashboardView {

    func formatTime(_ time: String) -> String {
        let input = DateFormatter()
        input.dateFormat = "HH:mm:ss"

        let output = DateFormatter()
        output.dateFormat = "hh:mm a"

        if let date = input.date(from: time) {
            return output.string(from: date)
        }
        return time
    }
}

private extension EmpDashboardView {

    var chatbotButton: some View {
        Button {
            path.append(AppRoute.empchatbot) // 👉 your chatbot screen
        } label: {
            Image(systemName: "message.fill")
                .font(.title2)
                .foregroundColor(Color.whText)
                .frame(width: 56, height: 56)
                .background(Color.whYellow)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 3)
        }
        .padding(.trailing, 16)
        .padding(.bottom, 16) // 👈 keeps it ABOVE tab bar
    }
}


// MARK: - REUSABLE COMPONENTS
struct EmpSummaryCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            Image(systemName: icon)
                .font(.title3.weight(.semibold))
                .foregroundColor(Color.whText)
                .padding(8)
                .background(Color.whYellowSoft)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(iconColor, lineWidth: 1)
                )

            Text(title)
                .font(.subheadline)
                .foregroundColor(Color.whTextMuted)

            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color.whText)

            Text(subtitle)
                .font(.caption)
                .foregroundColor(Color.whTextMuted)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .whCardStyle(cornerRadius: 12, highlighted: true)
    }
}

struct TaskRow: View {
    let title: String
    let time: String
    let dotColor: Color

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(dotColor)
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.whText)

                Text(time)
                    .font(.caption)
                    .foregroundColor(Color.whTextMuted)
            }

            Spacer()

//            Image(systemName: "chevron.right")
//                .foregroundColor(.gray)
        }
        .padding()
        .whCardStyle(cornerRadius: 10)
    }
}

import SwiftUI

struct EditableProfileField: View {
    let title: String
    @Binding var text: String
    var isEditing: Bool
    var keyboardType: UIKeyboardType = .default
    var isDate: Bool = false
    @Binding var date: Date
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(Color.whTextMuted)
            
            if isEditing {
                if isDate {
                    DatePicker("", selection: $date, displayedComponents: .date)
                        .labelsHidden()
                        .tint(Color.whYellow)
                        .id(Calendar.current) // Fix for some SwiftUI DatePicker glitches
                        .padding(8)
                        .whInputStyle()
                } else {
                    TextField(title, text: $text, prompt: Text(title).foregroundColor(Color.whTextMuted.opacity(0.75)))
                        .keyboardType(keyboardType)
                        .foregroundColor(Color.whText)
                        .padding(12)
                        .whInputStyle()
                        .autocapitalization(.none)
                }
            } else {
                Text(isDate ? formatDate(date) : text)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(Color.whText)
            }
            Divider()
                .background(Color.whYellowBorder)
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

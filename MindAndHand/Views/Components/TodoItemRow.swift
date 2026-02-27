import SwiftUI

struct TodoItemRow: View {
    let todo: TodoItem
    let onToggle: () -> Void
    let onDelete: () -> Void

    private var categoryColor: Color {
        todo.category == "work" ? AppTheme.workColor : AppTheme.lifeColor
    }

    private var categoryLabel: String {
        todo.category == "work" ? "工作" : "生活"
    }

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            // Completion toggle
            Button(action: onToggle) {
                Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(todo.isCompleted ? .green : .gray)
            }
            .buttonStyle(.plain)

            // Title and info
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(todo.title)
                    .font(.body)
                    .strikethrough(todo.isCompleted)
                    .foregroundStyle(todo.isCompleted ? .secondary : .primary)

                HStack(spacing: AppTheme.Spacing.sm) {
                    // Category badge
                    Text(categoryLabel)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(categoryColor.opacity(0.15))
                        .foregroundStyle(categoryColor)
                        .clipShape(Capsule())

                    // Reminder indicator
                    if todo.reminderEnabled {
                        HStack(spacing: 2) {
                            Image(systemName: "bell.fill")
                                .font(.caption2)
                            if let date = todo.reminderDateTime {
                                Text(date, style: .date)
                                    .font(.caption2)
                            }
                        }
                        .foregroundStyle(.orange)
                    }
                }
            }

            Spacer()
        }
        .padding(.vertical, AppTheme.Spacing.sm)
        .padding(.horizontal, AppTheme.Spacing.md)
        .background(Color(.systemBackground))
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive, action: onDelete) {
                Label("删除", systemImage: "trash")
            }
        }
    }
}

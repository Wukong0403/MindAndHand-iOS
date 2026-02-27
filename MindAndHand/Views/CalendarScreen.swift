import SwiftUI

struct CalendarScreen: View {
    @Environment(AppViewModel.self) private var viewModel

    @State private var currentMonth = Date()
    @State private var selectedDate: Date? = nil

    private let calendar = Calendar.current
    private let weekdays = ["日", "一", "二", "三", "四", "五", "六"]

    private var year: Int { calendar.component(.year, from: currentMonth) }
    private var month: Int { calendar.component(.month, from: currentMonth) }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月"
        return formatter.string(from: currentMonth)
    }

    private var daysInMonth: [Date?] {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1

        guard let firstDay = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: firstDay) else {
            return []
        }

        let firstWeekday = calendar.component(.weekday, from: firstDay) - 1 // 0-indexed
        var days: [Date?] = Array(repeating: nil, count: firstWeekday)

        for day in range {
            var comps = DateComponents()
            comps.year = year
            comps.month = month
            comps.day = day
            if let date = calendar.date(from: comps) {
                days.append(date)
            }
        }

        return days
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.lg) {
                    // Month navigation
                    HStack {
                        Button(action: previousMonth) {
                            Image(systemName: "chevron.left")
                                .font(.title3.bold())
                        }

                        Spacer()

                        Text(monthTitle)
                            .font(.title2.bold())

                        Spacer()

                        Button(action: nextMonth) {
                            Image(systemName: "chevron.right")
                                .font(.title3.bold())
                        }
                    }
                    .padding(.horizontal, AppTheme.Padding.page)

                    // Weekday headers
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 0) {
                        ForEach(weekdays, id: \.self) { day in
                            Text(day)
                                .font(.caption.bold())
                                .foregroundStyle(.secondary)
                                .frame(height: 30)
                        }
                    }
                    .padding(.horizontal, AppTheme.Padding.page)

                    // Calendar grid
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 4) {
                        ForEach(0..<daysInMonth.count, id: \.self) { index in
                            if let date = daysInMonth[index] {
                                dayCell(date: date)
                            } else {
                                Color.clear
                                    .frame(height: 44)
                            }
                        }
                    }
                    .padding(.horizontal, AppTheme.Padding.page)

                    // Selected date tasks
                    if let selected = selectedDate {
                        selectedDateDetail(date: selected)
                    }
                }
                .padding(.vertical, AppTheme.Spacing.md)
            }
            .navigationTitle("日历")
        }
    }

    // MARK: - Day Cell
    private func dayCell(date: Date) -> some View {
        let day = calendar.component(.day, from: date)
        let isToday = calendar.isDateInToday(date)
        let isSelected = selectedDate.map { calendar.isDate($0, inSameDayAs: date) } ?? false
        let hasTasks = viewModel.hasTasksOnDate(date)

        return Button {
            selectedDate = date
        } label: {
            VStack(spacing: 2) {
                Text("\(day)")
                    .font(.body)
                    .fontWeight(isToday ? .bold : .regular)
                    .foregroundStyle(isSelected ? .white : (isToday ? AppTheme.primary : .primary))

                // Task indicator dot
                Circle()
                    .fill(hasTasks ? Color.red : Color.clear)
                    .frame(width: 6, height: 6)
            }
            .frame(height: 44)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.Radius.medium)
                    .fill(isSelected ? AppTheme.primary : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.medium)
                    .stroke(isToday && !isSelected ? AppTheme.primary : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Selected Date Detail
    private func selectedDateDetail(date: Date) -> some View {
        let tasks = viewModel.tasksForDate(date)
        let dateFormatter: DateFormatter = {
            let f = DateFormatter()
            f.dateFormat = "MM月dd日"
            return f
        }()

        return VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack {
                Text(dateFormatter.string(from: date))
                    .font(.headline)
                Spacer()
                Text("\(tasks.count) 个任务")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if tasks.isEmpty {
                Text("当天暂无任务")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, AppTheme.Spacing.xl)
            } else {
                ForEach(tasks, id: \.id) { task in
                    HStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(task.isCompleted ? .green : .gray)

                        Text(task.title)
                            .strikethrough(task.isCompleted)
                            .foregroundStyle(task.isCompleted ? .secondary : .primary)

                        Spacer()

                        Text(task.category == "work" ? "工作" : "生活")
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background((task.category == "work" ? AppTheme.workColor : AppTheme.lifeColor).opacity(0.15))
                            .clipShape(Capsule())
                    }
                    .padding(.vertical, AppTheme.Spacing.xs)
                }
            }
        }
        .padding(AppTheme.Padding.card)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.large))
        .padding(.horizontal, AppTheme.Padding.page)
    }

    // MARK: - Navigation
    private func previousMonth() {
        currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
        selectedDate = nil
    }

    private func nextMonth() {
        currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
        selectedDate = nil
    }
}

import SwiftUI

struct StatisticsScreen: View {
    @Environment(AppViewModel.self) private var viewModel

    @State private var currentMonth = Date()

    private let calendar = Calendar.current
    private let weekdays = ["日", "一", "二", "三", "四", "五", "六"]

    private var year: Int { calendar.component(.year, from: currentMonth) }
    private var month: Int { calendar.component(.month, from: currentMonth) }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月"
        return formatter.string(from: currentMonth)
    }

    private var monthRecords: [WaterRecord] {
        viewModel.waterRecordsForMonth(year: year, month: month)
    }

    private var totalCups: Int {
        monthRecords.reduce(0) { $0 + $1.completedCount }
    }

    private var completedDays: Int {
        monthRecords.filter { $0.completedCount >= $0.target }.count
    }

    private var daysInMonthCount: Int {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1
        guard let date = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: date) else { return 30 }
        return range.count
    }

    private var averageCups: Double {
        guard !monthRecords.isEmpty else { return 0 }
        return Double(totalCups) / Double(monthRecords.count)
    }

    private var completionRate: Double {
        guard daysInMonthCount > 0 else { return 0 }
        return Double(completedDays) / Double(daysInMonthCount) * 100
    }

    // Calendar dates for heatmap
    private var daysInMonth: [Date?] {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1

        guard let firstDay = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: firstDay) else {
            return []
        }

        let firstWeekday = calendar.component(.weekday, from: firstDay) - 1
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

                    // Stats cards
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: AppTheme.Spacing.md) {
                        statCard(title: "本月总杯数", value: "\(totalCups)", icon: "drop.fill", color: .blue)
                        statCard(
                            title: "完成率",
                            value: String(format: "%.0f%%", completionRate),
                            icon: "chart.pie.fill",
                            color: completionRate >= 80 ? AppTheme.primary : .orange
                        )
                        statCard(
                            title: "日均杯数",
                            value: String(format: "%.1f", averageCups),
                            icon: "chart.bar.fill",
                            color: .purple
                        )
                        statCard(title: "完成天数", value: "\(completedDays)", icon: "calendar.badge.checkmark", color: .green)
                    }
                    .padding(.horizontal, AppTheme.Padding.page)

                    // Heatmap calendar
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                        Text("喝水热力图")
                            .font(.headline)
                            .padding(.horizontal, AppTheme.Padding.page)

                        // Weekday headers
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 0) {
                            ForEach(weekdays, id: \.self) { day in
                                Text(day)
                                    .font(.caption2.bold())
                                    .foregroundStyle(.secondary)
                                    .frame(height: 24)
                            }
                        }
                        .padding(.horizontal, AppTheme.Padding.page)

                        // Heatmap grid
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 4) {
                            ForEach(0..<daysInMonth.count, id: \.self) { index in
                                if let date = daysInMonth[index] {
                                    heatmapCell(date: date)
                                } else {
                                    Color.clear
                                        .frame(height: 36)
                                }
                            }
                        }
                        .padding(.horizontal, AppTheme.Padding.page)

                        // Legend
                        HStack(spacing: AppTheme.Spacing.lg) {
                            Spacer()
                            legendItem(color: .green, label: "完成")
                            legendItem(color: .yellow, label: "部分")
                            legendItem(color: Color(.systemGray5), label: "未完成")
                        }
                        .padding(.horizontal, AppTheme.Padding.page)
                    }
                }
                .padding(.vertical, AppTheme.Spacing.md)
            }
            .navigationTitle("统计")
        }
    }

    // MARK: - Stat Card
    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.title.bold())
                .foregroundStyle(.primary)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(AppTheme.Padding.card)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.large))
    }

    // MARK: - Heatmap Cell
    private func heatmapCell(date: Date) -> some View {
        let day = calendar.component(.day, from: date)
        let dateStr = AppViewModel.dateFormatter.string(from: date)
        let record = viewModel.waterRecord(for: dateStr)

        let color: Color = {
            guard let r = record, r.completedCount > 0 else {
                return Color(.systemGray5)
            }
            if r.completedCount >= r.target {
                return .green
            }
            return .yellow
        }()

        return VStack(spacing: 0) {
            Text("\(day)")
                .font(.caption2)
                .foregroundStyle(.primary)

            if let r = record, r.completedCount > 0 {
                Text("\(r.completedCount)")
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(height: 36)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(color.opacity(0.6))
        )
    }

    // MARK: - Legend
    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color.opacity(0.6))
                .frame(width: 12, height: 12)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Navigation
    private func previousMonth() {
        currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
    }

    private func nextMonth() {
        currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
    }
}

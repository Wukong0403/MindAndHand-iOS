import SwiftUI

struct WaterTaskCard: View {
    let todo: TodoItem
    let onTap: () -> Void
    let onReset: () -> Void

    private var progress: Double {
        guard todo.dailyTarget > 0 else { return 0 }
        return Double(todo.todayCompletedCount) / Double(todo.dailyTarget)
    }

    private var completionPercent: Int {
        Int(progress * 100)
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                HStack {
                    Image(systemName: "drop.fill")
                        .font(.title2)
                        .foregroundStyle(.white)

                    Text("每日喝水")
                        .font(.headline)
                        .foregroundStyle(.white)

                    Spacer()

                    if todo.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.white)
                    }
                }

                // Large count display
                HStack(alignment: .firstTextBaseline, spacing: AppTheme.Spacing.xs) {
                    Text("\(todo.todayCompletedCount)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text("/ \(todo.dailyTarget) 杯")
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.8))

                    Spacer()

                    Text("\(completionPercent)%")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                }

                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(.white.opacity(0.3))
                            .frame(height: 12)

                        RoundedRectangle(cornerRadius: 6)
                            .fill(.white)
                            .frame(
                                width: geometry.size.width * min(progress, 1.0),
                                height: 12
                            )
                            .animation(.easeInOut(duration: 0.3), value: progress)
                    }
                }
                .frame(height: 12)
            }
            .padding(AppTheme.Padding.card + 2)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.Radius.large)
                    .fill(
                        LinearGradient(
                            colors: [Color.blue, Color.blue.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) {
                onReset()
            } label: {
                Label("重置今日喝水", systemImage: "arrow.counterclockwise")
            }
        }
    }
}

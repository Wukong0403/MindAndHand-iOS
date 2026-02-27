import SwiftUI

struct TodoScreen: View {
    @Environment(AppViewModel.self) private var viewModel

    @State private var selectedFilter = 0
    @State private var showAddSheet = false

    private let filters = ["全部", "生活", "工作", "已完成"]

    private var waterTask: TodoItem? {
        viewModel.todos.first { $0.title.contains("喝水") && $0.dailyTarget > 0 }
    }

    private var filteredTodos: [TodoItem] {
        let nonWater = viewModel.todos.filter { !($0.title.contains("喝水") && $0.dailyTarget > 0) }

        switch selectedFilter {
        case 1: return nonWater.filter { $0.category == "life" && !$0.isCompleted }
        case 2: return nonWater.filter { $0.category == "work" && !$0.isCompleted }
        case 3: return nonWater.filter { $0.isCompleted }
        default: return nonWater.filter { !$0.isCompleted }
        }
    }

    private var lifeTodos: [TodoItem] {
        filteredTodos.filter { $0.category == "life" }
    }

    private var workTodos: [TodoItem] {
        filteredTodos.filter { $0.category == "work" }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.lg) {
                        // Filter tabs
                        Picker("筛选", selection: $selectedFilter) {
                            ForEach(0..<filters.count, id: \.self) { index in
                                Text(filters[index]).tag(index)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, AppTheme.Padding.page)

                        // Water task card (always visible unless on completed tab)
                        if selectedFilter != 3, let water = waterTask {
                            WaterTaskCard(
                                todo: water,
                                onTap: { viewModel.toggleTodo(water) },
                                onReset: { viewModel.resetWater(water) }
                            )
                            .padding(.horizontal, AppTheme.Padding.page)
                        }

                        // Task list
                        if selectedFilter == 0 {
                            // "All" tab: grouped by category
                            if !lifeTodos.isEmpty {
                                sectionView(title: "生活", todos: lifeTodos, color: AppTheme.lifeColor)
                            }
                            if !workTodos.isEmpty {
                                sectionView(title: "工作", todos: workTodos, color: AppTheme.workColor)
                            }
                            if lifeTodos.isEmpty && workTodos.isEmpty {
                                emptyStateView
                            }
                        } else {
                            if filteredTodos.isEmpty {
                                emptyStateView
                            } else {
                                taskListView(todos: filteredTodos)
                            }
                        }
                    }
                    .padding(.vertical, AppTheme.Spacing.md)
                    .padding(.bottom, 80) // space for FAB
                }

                // FAB
                Button(action: { showAddSheet = true }) {
                    Image(systemName: "plus")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(AppTheme.primary)
                        .clipShape(Circle())
                        .shadow(color: AppTheme.primary.opacity(0.4), radius: 8, y: 4)
                }
                .padding(.trailing, AppTheme.Padding.page + 4)
                .padding(.bottom, AppTheme.Padding.page + 4)
            }
            .navigationTitle("知行合一")
            .sheet(isPresented: $showAddSheet) {
                AddTodoSheet()
            }
        }
    }

    // MARK: - Section View
    private func sectionView(title: String, todos: [TodoItem], color: Color) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text(title)
                .font(.subheadline.bold())
                .foregroundStyle(color)
                .padding(.horizontal, AppTheme.Padding.page)

            LazyVStack(spacing: 1) {
                ForEach(todos, id: \.id) { todo in
                    TodoItemRow(
                        todo: todo,
                        onToggle: { viewModel.toggleTodo(todo) },
                        onDelete: { viewModel.deleteTodo(todo) }
                    )
                }
            }
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.medium))
            .padding(.horizontal, AppTheme.Padding.page)
        }
    }

    // MARK: - Task List View
    private func taskListView(todos: [TodoItem]) -> some View {
        LazyVStack(spacing: 1) {
            ForEach(todos, id: \.id) { todo in
                TodoItemRow(
                    todo: todo,
                    onToggle: { viewModel.toggleTodo(todo) },
                    onDelete: { viewModel.deleteTodo(todo) }
                )
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.medium))
        .padding(.horizontal, AppTheme.Padding.page)
    }

    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("暂无任务")
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}

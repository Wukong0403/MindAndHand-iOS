import SwiftUI

struct AddTodoSheet: View {
    @Environment(AppViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var category = "life"
    @State private var enableReminder = false
    @State private var reminderDate = Date().addingTimeInterval(3600) // default: 1 hour from now

    var body: some View {
        NavigationStack {
            Form {
                Section("任务信息") {
                    TextField("任务标题", text: $title)

                    Picker("分类", selection: $category) {
                        Text("生活").tag("life")
                        Text("工作").tag("work")
                    }
                    .pickerStyle(.segmented)
                }

                Section("提醒") {
                    Toggle("开启提醒", isOn: $enableReminder)

                    if enableReminder {
                        DatePicker(
                            "提醒时间",
                            selection: $reminderDate,
                            in: Date()...,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                    }
                }
            }
            .navigationTitle("新增任务")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("添加") {
                        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        viewModel.addTodo(
                            title: title.trimmingCharacters(in: .whitespaces),
                            category: category,
                            reminderDateTime: enableReminder ? reminderDate : nil
                        )
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

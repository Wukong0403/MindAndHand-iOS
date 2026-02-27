import SwiftUI

struct DebtScreen: View {
    @Environment(AppViewModel.self) private var viewModel

    @State private var selectedCategory = "wife"
    @State private var showAddSheet = false

    private var filteredDebts: [DebtItem] {
        viewModel.debts.filter { $0.category == selectedCategory }
    }

    private var totalDebt: Double {
        viewModel.totalDebt(for: selectedCategory)
    }

    private var categoryTitle: String {
        selectedCategory == "wife" ? "欠老婆" : "欠父母"
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.lg) {
                        // Category tabs
                        Picker("分类", selection: $selectedCategory) {
                            Text("欠老婆").tag("wife")
                            Text("欠父母").tag("parents")
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, AppTheme.Padding.page)

                        // Summary card
                        summaryCard

                        // Debt list
                        if filteredDebts.isEmpty {
                            emptyState
                        } else {
                            debtList
                        }
                    }
                    .padding(.vertical, AppTheme.Spacing.md)
                    .padding(.bottom, 80)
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
            .navigationTitle("铭记")
            .sheet(isPresented: $showAddSheet) {
                AddDebtSheet(category: selectedCategory)
            }
        }
    }

    // MARK: - Summary Card
    private var summaryCard: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            HStack {
                Text(categoryTitle)
                    .font(.headline)

                Spacer()

                Text(totalDebt > 0 ? "待还" : "已清")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(totalDebt > 0 ? Color.red.opacity(0.15) : Color.green.opacity(0.15))
                    .foregroundStyle(totalDebt > 0 ? .red : .green)
                    .clipShape(Capsule())
            }

            Text(String(format: "¥%.2f", abs(totalDebt)))
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(totalDebt > 0 ? .red : .green)
        }
        .padding(AppTheme.Padding.card)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Radius.large)
                .fill(totalDebt > 0 ? AppTheme.debtRed : AppTheme.debtGreen)
        )
        .padding(.horizontal, AppTheme.Padding.page)
    }

    // MARK: - Debt List
    private var debtList: some View {
        LazyVStack(spacing: 1) {
            ForEach(filteredDebts, id: \.id) { debt in
                debtRow(debt)
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.medium))
        .padding(.horizontal, AppTheme.Padding.page)
    }

    private func debtRow(_ debt: DebtItem) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(debt.itemDescription.isEmpty ? (debt.amount > 0 ? "欠款" : "还款") : debt.itemDescription)
                    .font(.body)

                Text(debt.date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(String(format: "%@¥%.2f", debt.amount > 0 ? "+" : "-", abs(debt.amount)))
                .font(.body.bold())
                .foregroundStyle(debt.amount > 0 ? .red : .green)
        }
        .padding(.vertical, AppTheme.Spacing.sm)
        .padding(.horizontal, AppTheme.Spacing.md)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                viewModel.deleteDebt(debt)
            } label: {
                Label("删除", systemImage: "trash")
            }
        }
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: "doc.text")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("暂无记录")
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}

// MARK: - Add Debt Sheet
struct AddDebtSheet: View {
    @Environment(AppViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    let category: String

    @State private var amountText = ""
    @State private var description = ""
    @State private var isRepayment = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("金额") {
                    TextField("输入金额", text: $amountText)
                        .keyboardType(.decimalPad)

                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }

                Section("详情") {
                    TextField("描述（可选）", text: $description)

                    Toggle(isRepayment ? "还钱" : "欠钱", isOn: $isRepayment)
                }
            }
            .navigationTitle("新增记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("添加") {
                        addDebt()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func addDebt() {
        guard let amount = Double(amountText), amount > 0 else {
            errorMessage = "请输入有效金额"
            return
        }

        let finalAmount = isRepayment ? -amount : amount
        let today = AppViewModel.dateFormatter.string(from: Date())

        viewModel.addDebt(
            category: category,
            amount: finalAmount,
            description: description,
            date: today
        )
        dismiss()
    }
}

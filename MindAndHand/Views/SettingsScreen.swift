import SwiftUI
import UniformTypeIdentifiers

struct SettingsScreen: View {
    @Environment(AppViewModel.self) private var viewModel

    @State private var showExportSuccess = false
    @State private var showImportPicker = false
    @State private var showImportConfirm = false
    @State private var importURL: URL? = nil
    @State private var exportFileURL: URL? = nil
    @State private var showShareSheet = false
    @State private var storageSize: Double = 0
    @State private var showClearConfirm = false
    @State private var isClearing = false
    @State private var backupList: [URL] = []

    var body: some View {
        NavigationStack {
            List {
                // Backup section
                Section("数据备份") {
                    // Export
                    Button {
                        exportBackup()
                    } label: {
                        Label("导出备份", systemImage: "square.and.arrow.up")
                    }

                    // Import
                    Button {
                        showImportPicker = true
                    } label: {
                        Label("导入备份", systemImage: "square.and.arrow.down")
                    }
                }

                // Recent backups
                if !backupList.isEmpty {
                    Section("最近备份") {
                        ForEach(backupList, id: \.absoluteString) { url in
                            HStack {
                                Image(systemName: "doc.text")
                                    .foregroundStyle(.secondary)
                                VStack(alignment: .leading) {
                                    Text(url.lastPathComponent)
                                        .font(.caption)
                                        .lineLimit(1)
                                    if let date = fileDate(url) {
                                        Text(date, style: .relative)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }

                // Media storage
                Section("媒体存储") {
                    HStack {
                        Label("已用空间", systemImage: "internaldrive")
                        Spacer()
                        Text(String(format: "%.1f MB", storageSize))
                            .foregroundStyle(.secondary)
                    }

                    Button(role: .destructive) {
                        showClearConfirm = true
                    } label: {
                        if isClearing {
                            HStack {
                                ProgressView()
                                    .padding(.trailing, 4)
                                Text("清理中...")
                            }
                        } else {
                            Label("清理所有媒体", systemImage: "trash")
                        }
                    }
                    .disabled(isClearing || storageSize == 0)
                }

                // Notifications
                Section("通知") {
                    Button {
                        NotificationManager.shared.sendTestNotification()
                    } label: {
                        Label("发送测试通知", systemImage: "bell.badge")
                    }
                }

                // About
                Section("关于") {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("应用名称")
                        Spacer()
                        Text("知行合一")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("设置")
            .onAppear {
                updateStorageSize()
                updateBackupList()
            }
            .alert("导出成功", isPresented: $showExportSuccess) {
                Button("分享") {
                    showShareSheet = true
                }
                Button("好的", role: .cancel) {}
            } message: {
                Text("备份文件已保存")
            }
            .alert("导入备份", isPresented: $showImportConfirm) {
                Button("合并") {
                    performImport(replace: false)
                }
                Button("替换", role: .destructive) {
                    performImport(replace: true)
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("选择导入方式：\n合并 - 保留现有数据并添加\n替换 - 删除现有数据后导入")
            }
            .confirmationDialog("确认清理", isPresented: $showClearConfirm) {
                Button("清理所有媒体文件", role: .destructive) {
                    clearMedia()
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("将删除所有本地保存的图片和视频，此操作不可恢复")
            }
            .fileImporter(
                isPresented: $showImportPicker,
                allowedContentTypes: [UTType.json],
                allowsMultipleSelection: false
            ) { result in
                if case .success(let urls) = result, let url = urls.first {
                    importURL = url
                    showImportConfirm = true
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let url = exportFileURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }

    // MARK: - Actions
    private func exportBackup() {
        let data = viewModel.getAllDataForBackup()
        if let url = BackupManager.shared.exportToFile(
            todos: data.todos,
            waterRecords: data.waterRecords,
            debts: data.debts,
            mediaItems: data.mediaItems
        ) {
            exportFileURL = url
            showExportSuccess = true
            updateBackupList()
        }
    }

    private func performImport(replace: Bool) {
        guard let url = importURL else { return }

        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }

        if let backup = BackupManager.shared.importFromURL(url) {
            let converted = BackupManager.shared.convertBackup(backup)
            viewModel.importData(
                todos: converted.todos,
                waterRecords: converted.waterRecords,
                debts: converted.debts,
                mediaItems: converted.mediaItems,
                replace: replace
            )
        }
    }

    private func clearMedia() {
        isClearing = true
        DispatchQueue.global(qos: .userInitiated).async {
            MediaManager.clearAllMedia()
            DispatchQueue.main.async {
                isClearing = false
                updateStorageSize()
            }
        }
    }

    private func updateStorageSize() {
        storageSize = MediaManager.getMediaStorageSize()
    }

    private func updateBackupList() {
        backupList = BackupManager.shared.getAllBackups()
    }

    private func fileDate(_ url: URL) -> Date? {
        try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

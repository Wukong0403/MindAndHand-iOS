import SwiftUI

struct ContentView: View {
    @Environment(AppViewModel.self) private var viewModel

    var body: some View {
        @Bindable var vm = viewModel
        TabView(selection: $vm.selectedTab) {
            TodoScreen()
                .tabItem {
                    Label("知行合一", systemImage: "checkmark.circle.fill")
                }
                .tag(0)

            CalendarScreen()
                .tabItem {
                    Label("日历", systemImage: "calendar")
                }
                .tag(1)

            StatisticsScreen()
                .tabItem {
                    Label("统计", systemImage: "chart.bar.fill")
                }
                .tag(2)

            DebtScreen()
                .tabItem {
                    Label("铭记", systemImage: "star.fill")
                }
                .tag(3)

            MediaScreen()
                .tabItem {
                    Label("媒体", systemImage: "photo.on.rectangle.angled")
                }
                .tag(4)

            SettingsScreen()
                .tabItem {
                    Label("设置", systemImage: "gearshape.fill")
                }
                .tag(5)
        }
        .tint(AppTheme.primary)
    }
}

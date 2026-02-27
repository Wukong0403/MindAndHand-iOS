import SwiftUI

struct WheelTimePicker: View {
    @Binding var selectedDate: Date

    var body: some View {
        DatePicker(
            "",
            selection: $selectedDate,
            displayedComponents: [.hourAndMinute]
        )
        .datePickerStyle(.wheel)
        .labelsHidden()
    }
}

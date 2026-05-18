import SwiftUI

struct ContentView: View {
    @Bindable var store: AppStore
    let onToggleReverse: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("鼠标滚轮反转")
                .font(.title2)
                .fontWeight(.semibold)

            Toggle(
                "反转上下滚动",
                isOn: Binding(
                    get: { store.isReversed },
                    set: { onToggleReverse($0) }
                )
            )

            Text(store.statusText)
                .font(.headline)

            Text(store.hintText)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .padding(20)
        .frame(width: 420, height: 180)
    }
}

import SwiftUI

struct ContentView: View {
    @Bindable var model: AppModel
    let onToggleReverse: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("鼠标滚轮反转")
                .font(.title2)
                .fontWeight(.semibold)

            Toggle(
                "反转上下滚动",
                isOn: Binding(
                    get: { model.isReversed },
                    set: { onToggleReverse($0) }
                )
            )

            Toggle(
                "开机自动启动",
                isOn: Binding(
                    get: { model.launchAtLoginEnabled },
                    set: { model.setLaunchAtLogin($0) }
                )
            )

            Text(model.statusText)
                .font(.headline)

            Text(model.hintText)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Text(model.launchAtLoginHint)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .padding(20)
        .frame(width: 420, height: 240)
    }
}

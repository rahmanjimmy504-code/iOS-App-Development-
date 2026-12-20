import SwiftUI
import SwiftData

/// Customizer sheet with a real-time preview that updates as you tweak.
struct CustomizeChronoView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var item: ChronoItem
    @State private var isNew: Bool

    init(item: ChronoItem? = nil) {
        let it = item ?? ChronoItem()
        _item = _Bindable(wrappedValue: it)
        _isNew = State(initialValue: item == nil)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                        MeshBackground(colors: ThemePreset.named(item.themePreset).colors)
                        ChronoCardView(item: item).frame(height: 220)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .padding(.horizontal)

                    Group {
                        Picker("Mode", selection: $item.mode) {
                            ForEach(ChronoMode.allCases) { Text($0.label).tag($0) }
                        }.pickerStyle(.segmented)

                        if item.mode == .eventCountdown {
                            DatePicker("Target", selection: $item.targetDate)
                        } else {
                            Stepper("Duration: \(Int(item.totalDurationSeconds))s",
                                    value: $item.totalDurationSeconds, in: 5...86400, step: 5)
                            if item.mode == .intervalLoop {
                                Stepper("Rounds: \(item.repeatCount)", value: $item.repeatCount, in: 1...50)
                            }
                        }

                        Divider()
                        Text("Style & Theme").font(.headline)
                        Picker("Layout", selection: $item.visualStyle) {
                            ForEach(VisualStyle.allCases) { Text($0.label).tag($0) }
                        }.pickerStyle(.menu)
                        Picker("Theme", selection: $item.themePreset) {
                            ForEach(ThemePreset.all) { Text($0.name).tag($0.name) }
                        }.pickerStyle(.menu)
                        Picker("Font", selection: $item.fontDesign) {
                            ForEach(FontDesignOption.allCases) { Text($0.label).tag($0) }
                        }.pickerStyle(.menu)
                        Picker("Units", selection: $item.displayUnits) {
                            ForEach(DisplayUnits.allCases) { Text($0.label).tag($0) }
                        }.pickerStyle(.menu)
                        Toggle("Pinned", isOn: $item.isPinned)
                        TextField("Accent Hex (e.g. #5EEAD4)", text: $item.accentHex)
                    }.padding(.horizontal)
                }
            }
            .navigationTitle(isNew ? "New Chrono" : "Customize")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) { Button("Save") { save() } }
            }
        }
    }

    private func save() {
        if isNew { modelContext.insert(item) }
        try? modelContext.save()
        dismiss()
    }
}

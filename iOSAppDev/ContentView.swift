import SwiftUI
import UIKit

struct ContentView: View {
    @AppStorage("selectedCategory") private var selectedCategory = 0
    @AppStorage("fromUnit") private var fromUnit = 0
    @AppStorage("toUnit") private var toUnit = 1

    @State private var inputText = "1"
    @State private var justCopied = false
    @FocusState private var inputFocused: Bool

    private var category: Category {
        categories[min(selectedCategory, categories.count - 1)]
    }
    private var from: Unit { category.units[min(fromUnit, category.units.count - 1)] }
    private var to: Unit { category.units[min(toUnit, category.units.count - 1)] }

    private var resultValue: Double? {
        guard let raw = Double(inputText.replacingOccurrences(of: ",", with: "")),
              !inputText.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
        return convert(raw, from: from, to: to, in: category)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    categoryPicker
                    fromCard
                    swapButton
                    toCard
                }
                .padding()
            }
            .navigationTitle("Convertly")
            .background(Color(.systemGroupedBackground))
            .toolbar { KeyboardToolbar(inputFocused: _inputFocused) }
        }
        .tint(.indigo)
        .onChange(of: selectedCategory) { _, _ in
            fromUnit = 0
            toUnit = 1
        }
    }

    // MARK: - Category chips
    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(categories.enumerated()), id: \.element.id) { index, cat in
                    Button {
                        selectedCategory = index
                    } label: {
                        Label(cat.name, systemImage: cat.systemImage)
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(index == selectedCategory ? Color.indigo : Color(.secondarySystemBackground))
                            )
                            .foregroundStyle(index == selectedCategory ? Color.white : Color.primary)
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }

    // MARK: - From card
    private var fromCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(from.name).font(.callout).foregroundStyle(.secondary)
                Spacer()
                Text(from.symbol).font(.callout.monospaced()).foregroundStyle(.secondary)
            }
            TextField("0", text: $inputText)
                .font(.system(size: 40, weight: .semibold, design: .rounded))
                .keyboardType(.decimalPad)
                .focused($inputFocused)
            unitPicker(selection: $fromUnit)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }

    // MARK: - Swap
    private var swapButton: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                let tmp = fromUnit
                fromUnit = toUnit
                toUnit = tmp
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down.circle.fill")
                .font(.system(size: 36))
                .symbolRenderingMode(.palette)
                .foregroundStyle(Color.white, Color.indigo)
                .background(Circle().fill(Color(.systemGroupedBackground)).padding(4))
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .offset(y: -9)
    }

    // MARK: - To card
    private var toCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(to.name).font(.callout).foregroundStyle(.secondary)
                Spacer()
                Text(to.symbol).font(.callout.monospaced()).foregroundStyle(.secondary)
            }
            HStack(alignment: .firstTextBaseline) {
                Text(resultValue.map { formatNumber($0) } ?? "0")
                    .font(.system(size: 40, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Spacer()
                Button {
                    if let r = resultValue {
                        UIPasteboard.general.string = formatNumber(r)
                        justCopied = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { justCopied = false }
                    }
                } label: {
                    Image(systemName: justCopied ? "checkmark.circle.fill" : "doc.on.doc")
                        .font(.title3)
                        .foregroundStyle(justCopied ? Color.green : Color.indigo)
                }
                .accessibilityLabel("Copy result")
            }
            unitPicker(selection: $toUnit)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.indigo.opacity(0.08))
        )
    }

    private func unitPicker(selection: Binding<Int>) -> some View {
        Picker("Unit", selection: selection) {
            ForEach(Array(category.units.enumerated()), id: \.element.id) { index, unit in
                Text("\(unit.name) (\(unit.symbol))").tag(index)
            }
        }
        .pickerStyle(.menu)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.tertiarySystemBackground))
        )
    }
}

/// A small toolbar above the numeric keyboard with Done + Swap.
struct KeyboardToolbar: ToolbarContent {
    var inputFocused: FocusState<Bool>.Binding
    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button("Done") { inputFocused.wrappedValue = false }
        }
    }
}

#Preview {
    ContentView()
}

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ChronoItem.createdAt, order: .reverse) private var items: [ChronoItem]
    @State private var showCustomize = false
    @State private var editing: ChronoItem?
    @State private var fullScreen: ChronoItem?
    @State private var didSeed = false

    var body: some View {
        NavigationStack {
            List {
                Section("Pinned") { ForEach(items.filter { $0.isPinned }) { row($0) } }
                Section("Live Timers") { ForEach(items.filter { $0.isRunning }) { row($0) } }
                Section("Event Countdowns") { ForEach(items.filter { !$0.isRunning && $0.mode == .eventCountdown }) { row($0) } }
                Section("Timers") { ForEach(items.filter { $0.mode != .eventCountdown && !$0.isRunning }) { row($0) } }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("ChronoCraft")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showCustomize = true } label: { Image(systemName: "plus") }
                }
                #if DEBUG
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Button("Seed 5 Showcase Cards") { seed() }
                        Button("Run 10-Second Demo Timer") { runDemo() }
                        Button("Reset All Data", role: .destructive) { resetAll() }
                    } label: { Image(systemName: "ellipsis.circle") }
                }
                #endif
            }
            .sheet(isPresented: $showCustomize) { CustomizeChronoView() }
            .sheet(item: $editing) { item in CustomizeChronoView(item: item) }
            .fullScreenCover(item: $fullScreen) { item in FullScreenClockView(item: item) }
        }
        .onAppear { maybeSeed() }
    }

    private func row(_ item: ChronoItem) -> some View {
        HStack(spacing: 12) {
            Button {
                toggle(item)
            } label: {
                Image(systemName: item.isRunning ? "pause.circle.fill" : "play.circle.fill").font(.title)
            }
            .buttonStyle(.borderless)
            Button { fullScreen = item } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title).font(.headline)
                    HStack {
                        Text(item.emojiOrSymbol)
                        Text(item.mode.label).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            Spacer()
            Button { editing = item } label: { Image(systemName: "slider.horizontal.3") }
            Button { item.isPinned.toggle(); try? modelContext.save() } label: {
                Image(systemName: item.isPinned ? "pin.fill" : "pin")
            }
        }
        .contentShape(Rectangle())
    }

    private func toggle(_ item: ChronoItem) {
        if item.isRunning {
            item.pause()
            NotificationManager.shared.cancel(for: item)
        } else {
            item.start()
            NotificationManager.shared.scheduleCompletion(for: item)
            if item.mode == .eventCountdown {
                NotificationManager.shared.scheduleReminder(for: item, offset: 86400, label: "1 day left")
                NotificationManager.shared.scheduleReminder(for: item, offset: 3600, label: "1 hour left")
            }
        }
        try? modelContext.save()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    private func maybeSeed() {
        guard !didSeed else { return }
        let count = (try? modelContext.fetch(FetchDescriptor<ChronoItem>()))?.count ?? 0
        if count == 0 { seed() }
        didSeed = true
    }

    private func seed() {
        let samples: [(String, String, VisualStyle, ChronoMode, TimeInterval)] = [
            ("New Year", "🎉", .circularRing, .eventCountdown, 0),
            ("Focus Block", "🎯", .flipClock, .durationTimer, 1500),
            ("Workout Loop", "💪", .liquidProgress, .intervalLoop, 45),
            ("Coffee", "☕", .minimalCard, .durationTimer, 300),
            ("Stretch", "🧘", .dotMatrix, .durationTimer, 600)
        ]
        for (i, s) in samples.enumerated() {
            let it = ChronoItem(title: s.0, emojiOrSymbol: s.1, mode: s.3,
                               targetDate: Date().addingTimeInterval(Double(i + 1) * 86400),
                               totalDurationSeconds: s.4, remainingSeconds: s.4,
                               repeatCount: 4, visualStyle: s.2, isPinned: i < 2)
            modelContext.insert(it)
        }
        try? modelContext.save()
    }

    private func runDemo() {
        let it = ChronoItem(title: "Demo 10s", emojiOrSymbol: "⚡", mode: .durationTimer,
                            totalDurationSeconds: 10, remainingSeconds: 10,
                            visualStyle: .circularRing, isPinned: true)
        modelContext.insert(it)
        try? modelContext.save()
        it.start()
        try? modelContext.save()
    }

    private func resetAll() {
        for it in items { modelContext.delete(it) }
        try? modelContext.save()
    }
}

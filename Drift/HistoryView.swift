import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var appModel: AppModel

    private var dayFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateStyle = .full
        return f
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DriftBackground()
                if appModel.groupedByDay.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "clock")
                            .font(.system(size: 34))
                            .foregroundStyle(.secondary)
                        Text("No history yet")
                            .font(.subheadline.weight(.medium))
                    }
                } else {
                    List {
                        ForEach(appModel.groupedByDay) { group in
                            Section {
                                ForEach(group.expenses) { expense in
                                    ExpenseRow(expense: expense)
                                        .listRowSeparator(.hidden)
                                        .listRowBackground(Color.clear)
                                }
                                .onDelete { offsets in
                                    appModel.delete(at: offsets, in: group)
                                }
                            } header: {
                                HStack {
                                    Text(headerTitle(for: group.date))
                                    Spacer()
                                    Text(CurrencyFormat.string(group.total))
                                        .monospacedDigit()
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("History")
        }
    }

    private func headerTitle(for date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return "Today" }
        if Calendar.current.isDateInYesterday(date) { return "Yesterday" }
        return dayFormatter.string(from: date)
    }
}

import Foundation
import Combine

@MainActor
final class Store: ObservableObject {
    @Published private(set) var items: [SeatNote] = []
    @Published var isProUnlocked: Bool = false

    /// Free tier item cap. Deliberately kept above the seed data count
    /// so a fresh install never opens directly into the paywall.
    static let freeLimit = 8

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.fileURL = dir.appendingPathComponent("seatnotes_items.json")
        load()
    }

    var canAddMore: Bool {
        isProUnlocked || items.count < Store.freeLimit
    }

    func add(_ item: SeatNote) {
        guard canAddMore else { return }
        items.append(item)
        save()
    }

    func update(_ item: SeatNote) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[idx] = item
        save()
    }

    func delete(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        save()
    }

    func delete(_ item: SeatNote) {
        items.removeAll { $0.id == item.id }
        save()
    }

    private func load() {
        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode([SeatNote].self, from: data) {
            items = decoded
        } else {
            items = [
        SeatNote(airline: "Sample Airline 1", flightNumber: "Sample Flightnumber 1", seatNumber: "Sample Seatnumber 1", rating: 3, notes: "Sample Notes 1", date: Date().addingTimeInterval(-259200)),
        SeatNote(airline: "Sample Airline 2", flightNumber: "Sample Flightnumber 2", seatNumber: "Sample Seatnumber 2", rating: 4, notes: "Sample Notes 2", date: Date().addingTimeInterval(-518400)),
        SeatNote(airline: "Sample Airline 3", flightNumber: "Sample Flightnumber 3", seatNumber: "Sample Seatnumber 3", rating: 5, notes: "Sample Notes 3", date: Date().addingTimeInterval(-777600))
            ]
            save()
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(items) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }
}

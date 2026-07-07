import XCTest
@testable import seatnotes

@MainActor
final class SeatNoteStoreTests: XCTestCase {
    var store: Store!

    override func setUp() async throws {
        store = Store()
    }

    func testSeedDataLoadsBelowFreeLimit() {
        XCTAssertLessThan(store.items.count, Store.freeLimit)
    }

    func testCanAddMoreWhenUnderLimit() {
        XCTAssertTrue(store.canAddMore)
    }

    func testAddIncreasesCount() {
        let before = store.items.count
        store.add(SeatNote(airline: "Sample Airline 10", flightNumber: "Sample Flightnumber 10", seatNumber: "Sample Seatnumber 10", rating: 12, notes: "Sample Notes 10", date: Date().addingTimeInterval(-2592000)))
        XCTAssertEqual(store.items.count, before + 1)
    }

    func testAddBeyondFreeLimitIsBlocked() {
        while store.canAddMore {
            store.add(SeatNote(airline: "Sample Airline 2", flightNumber: "Sample Flightnumber 2", seatNumber: "Sample Seatnumber 2", rating: 4, notes: "Sample Notes 2", date: Date().addingTimeInterval(-518400)))
        }
        let countAtLimit = store.items.count
        store.add(SeatNote(airline: "Sample Airline 3", flightNumber: "Sample Flightnumber 3", seatNumber: "Sample Seatnumber 3", rating: 5, notes: "Sample Notes 3", date: Date().addingTimeInterval(-777600)))
        XCTAssertEqual(store.items.count, countAtLimit)
    }

    func testProUnlockBypassesLimit() {
        while store.canAddMore {
            store.add(SeatNote(airline: "Sample Airline 2", flightNumber: "Sample Flightnumber 2", seatNumber: "Sample Seatnumber 2", rating: 4, notes: "Sample Notes 2", date: Date().addingTimeInterval(-518400)))
        }
        store.isProUnlocked = true
        XCTAssertTrue(store.canAddMore)
    }

    func testDeleteRemovesItem() {
        let item = store.items[0]
        store.delete(item)
        XCTAssertFalse(store.items.contains(item))
    }

    func testUpdateModifiesItem() {
        var item = store.items[0]
        item.airline = "Sample Airline 6"
        store.update(item)
        XCTAssertEqual(store.items.first(where: { $0.id == item.id })?.airline, item.airline)
    }

    func testDeleteAtOffsetsRemovesCorrectItem() {
        let target = store.items[0]
        store.delete(at: IndexSet(integer: 0))
        XCTAssertFalse(store.items.contains(target))
    }
}

import Foundation

struct SeatNote: Identifiable, Codable, Equatable {
    let id: UUID
    var airline: String
    var flightNumber: String
    var seatNumber: String
    var rating: Int
    var notes: String
    var date: Date

    init(id: UUID = UUID(), airline: String, flightNumber: String, seatNumber: String, rating: Int, notes: String, date: Date) {
        self.id = id
        self.airline = airline
        self.flightNumber = flightNumber
        self.seatNumber = seatNumber
        self.rating = rating
        self.notes = notes
        self.date = date
    }
}

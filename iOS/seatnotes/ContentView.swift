import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var purchases: PurchaseManager
    @State private var showAddSheet = false
    @State private var showSettings = false
    @State private var showPaywall = false
    @State private var editingItem: SeatNote?

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.items) { item in
                    Button {
                        editingItem = item
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(item.airline)")
                                .font(Theme.headingFont)
                                .foregroundStyle(Theme.ink)
                            Text("\(item.flightNumber)")
                                .font(Theme.captionFont)
                                .foregroundStyle(Theme.secondaryInk)
                        }
                        .padding(.vertical, 4)
                    }
                    .accessibilityIdentifier("itemRow_\(item.id)")
                }
                .onDelete { offsets in
                    store.delete(at: offsets)
                }
                .listRowBackground(Theme.cardBackground)
            }
            .scrollContentBackground(.hidden)
            .themedBackground()
            .navigationTitle("Seatmap Notes")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                    .accessibilityIdentifier("settingsButton")
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        if store.canAddMore {
                            showAddSheet = true
                        } else {
                            showPaywall = true
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityIdentifier("addButton")
                }
            }
            .sheet(isPresented: $showAddSheet) {
                EntryEditorView(mode: .add)
            }
            .sheet(item: $editingItem) { item in
                EntryEditorView(mode: .edit(item))
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}

enum EditorMode: Identifiable, Equatable {
    case add
    case edit(SeatNote)

    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let item): return item.id.uuidString
        }
    }
}

struct EntryEditorView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let mode: EditorMode

    @State private var draftAirline: String = ""
    @State private var draftFlightnumber: String = ""
    @State private var draftSeatnumber: String = ""
    @State private var draftRating: Int = 0
    @State private var draftNotes: String = ""
    @State private var draftDate: Date = Date()

    init(mode: EditorMode) {
        self.mode = mode
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("SeatNote Details") {
                TextField("Airline", text: $draftAirline)
                    .accessibilityIdentifier("field_airline")
                TextField("Flightnumber", text: $draftFlightnumber)
                    .accessibilityIdentifier("field_flightNumber")
                TextField("Seatnumber", text: $draftSeatnumber)
                    .accessibilityIdentifier("field_seatNumber")
                Stepper("Rating: \(draftRating)", value: $draftRating, in: 0...9999)
                    .accessibilityIdentifier("field_rating")
                TextField("Notes", text: $draftNotes)
                    .accessibilityIdentifier("field_notes")
                DatePicker("Date", selection: $draftDate, displayedComponents: .date)
                    .accessibilityIdentifier("field_date")
                }

                if case .edit(let item) = mode {
                    Section {
                        Button("Delete", role: .destructive) {
                            store.delete(item)
                            dismiss()
                        }
                        .accessibilityIdentifier("deleteButton")
                    }
                }
            }
            .onTapGesture {
                hideKeyboard()
            }
            .themedBackground()
            .scrollContentBackground(.hidden)
            .navigationTitle(isEditing ? "Edit" : "New Entry")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .accessibilityIdentifier("cancelButton")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                        dismiss()
                    }
                    .accessibilityIdentifier("saveButton")
                }
            }
            .onAppear { loadIfEditing() }
        }
    }

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    private func loadIfEditing() {
        if case .edit(let item) = mode {
        draftAirline = item.airline
        draftFlightnumber = item.flightNumber
        draftSeatnumber = item.seatNumber
        draftRating = item.rating
        draftNotes = item.notes
        draftDate = item.date
        } else {
        draftAirline = ""
        draftFlightnumber = ""
        draftSeatnumber = ""
        draftRating = 0
        draftNotes = ""
        draftDate = Date()
        }
    }

    private func save() {
        switch mode {
        case .add:
            store.add(SeatNote(airline: draftAirline, flightNumber: draftFlightnumber, seatNumber: draftSeatnumber, rating: draftRating, notes: draftNotes, date: draftDate))
        case .edit(let item):
            var updated = item
            updated.airline = draftAirline
            updated.flightNumber = draftFlightnumber
            updated.seatNumber = draftSeatnumber
            updated.rating = draftRating
            updated.notes = draftNotes
            updated.date = draftDate
            store.update(updated)
        }
    }
}

#if canImport(UIKit)
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
#endif

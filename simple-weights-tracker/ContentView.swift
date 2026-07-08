//
//  ContentView.swift
//  simple-weights-tracker
//
//  Home screen: lists routines and allows adding new ones.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Routine.name) private var routines: [Routine]

    @State private var isAddingRoutine = false
    @State private var newRoutineName = ""

    var body: some View {
        NavigationStack {
            List {
                ForEach(routines) { routine in
                    NavigationLink(value: routine) {
                        Text(routine.name)
                    }
                }
                .onDelete(perform: deleteRoutines)
            }
            .navigationTitle("Routines")
            .navigationDestination(for: Routine.self) { routine in
                RoutineDetailView(routine: routine)
            }
            .overlay {
                if routines.isEmpty {
                    ContentUnavailableView(
                        "No Routines",
                        systemImage: "dumbbell",
                        description: Text("Add a routine to get started.")
                    )
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add Routine", systemImage: "plus") {
                        newRoutineName = ""
                        isAddingRoutine = true
                    }
                }
            }
            .alert("New Routine", isPresented: $isAddingRoutine) {
                TextField("Name", text: $newRoutineName)
                Button("Cancel", role: .cancel) { }
                Button("Add", action: addRoutine)
            } message: {
                Text("Enter a name for this routine.")
            }
        }
    }

    private func addRoutine() {
        let trimmed = newRoutineName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        modelContext.insert(Routine(name: trimmed))
    }

    private func deleteRoutines(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(routines[index])
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Routine.self, inMemory: true)
}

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
    @State private var isShowingSettings = false
    @AppStorage(SettingsKeys.themeColor) private var themeColor: ThemeColor = .flame

    var body: some View {
        NavigationStack {
            List {
                ForEach(routines) { routine in
                    NavigationLink(value: routine) {
                        RoutineRow(routine: routine)
                    }
                }
                .onDelete(perform: deleteRoutines)
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Routines")
            .navigationDestination(for: Routine.self) { routine in
                RoutineDetailView(routine: routine)
            }
            .overlay {
                if routines.isEmpty {
                    ContentUnavailableView {
                        Label {
                            Text("No Routines")
                        } icon: {
                            Image(systemName: "dumbbell.fill")
                                .foregroundStyle(themeColor.gradient)
                        }
                    } description: {
                        Text("Add a routine like “Push Day” to get started.")
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Settings", systemImage: "gearshape") {
                        isShowingSettings = true
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Add Routine", systemImage: "plus") {
                        newRoutineName = ""
                        isAddingRoutine = true
                    }
                }
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsView()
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

/// A routine row with a gradient icon badge, name, and exercise count.
private struct RoutineRow: View {
    let routine: Routine

    var body: some View {
        HStack(spacing: 14) {
            IconBadge(systemImage: "dumbbell.fill")
            VStack(alignment: .leading, spacing: 2) {
                Text(routine.name)
                    .font(.headline)
                Text("^[\(routine.exercises.count) exercise](inflect: true)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Routine.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    for name in ["Push Day", "Pull Day", "Legs"] {
        container.mainContext.insert(Routine(name: name))
    }
    return ContentView()
        .modelContainer(container)
}

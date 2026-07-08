//
//  RoutineDetailView.swift
//  simple-weights-tracker
//
//  Shows a routine's exercises with editable weights, and lets you add or delete them.
//

import SwiftUI
import SwiftData

struct RoutineDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var routine: Routine

    @State private var isAddingExercise = false

    /// Exercises sorted by name for a stable display order.
    private var sortedExercises: [Exercise] {
        routine.exercises.sorted { $0.name < $1.name }
    }

    var body: some View {
        List {
            ForEach(sortedExercises) { exercise in
                ExerciseRow(exercise: exercise)
            }
            .onDelete(perform: deleteExercises)
        }
        .navigationTitle(routine.name)
        .overlay {
            if routine.exercises.isEmpty {
                ContentUnavailableView(
                    "No Exercises",
                    systemImage: "figure.strengthtraining.traditional",
                    description: Text("Add an exercise to track its weight.")
                )
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add Exercise", systemImage: "plus") {
                    isAddingExercise = true
                }
            }
        }
        .sheet(isPresented: $isAddingExercise) {
            AddExerciseView(routine: routine)
        }
    }

    private func deleteExercises(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(sortedExercises[index])
        }
    }
}

/// A single row showing the exercise name and an inline-editable weight.
private struct ExerciseRow: View {
    @Bindable var exercise: Exercise

    var body: some View {
        HStack {
            Text(exercise.name)
            Spacer()
            TextField("Weight", value: $exercise.weight, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
            Text("kg")
                .foregroundStyle(.secondary)
        }
    }
}

/// A simple form for adding a new exercise (name + weight) to a routine.
private struct AddExerciseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let routine: Routine

    @State private var name = ""
    @State private var weight: Double?

    var body: some View {
        NavigationStack {
            Form {
                TextField("Exercise name", text: $name)
                TextField("Weight", value: $weight, format: .number)
                    .keyboardType(.decimalPad)
            }
            .navigationTitle("New Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", action: addExercise)
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func addExercise() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let exercise = Exercise(name: trimmed, weight: weight ?? 0)
        exercise.routine = routine
        modelContext.insert(exercise)
        dismiss()
    }
}

#Preview {
    NavigationStack {
        RoutineDetailView(routine: Routine(name: "Push Day"))
    }
    .modelContainer(for: Routine.self, inMemory: true)
}

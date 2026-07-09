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
    @AppStorage(SettingsKeys.themeColor) private var themeColor: ThemeColor = .flame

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
        .listStyle(.insetGrouped)
        .navigationTitle(routine.name)
        .overlay {
            if routine.exercises.isEmpty {
                ContentUnavailableView {
                    Label {
                        Text("No Exercises")
                    } icon: {
                        Image(systemName: "figure.strengthtraining.traditional")
                            .foregroundStyle(themeColor.gradient)
                    }
                } description: {
                    Text("Add an exercise to track its weight.")
                }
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

/// A single row showing the exercise name and an inline-editable weight
/// displayed prominently in a rounded pill.
private struct ExerciseRow: View {
    @Bindable var exercise: Exercise
    @FocusState private var isWeightFocused: Bool
    @AppStorage(SettingsKeys.weightUnit) private var weightUnit: WeightUnit = .kilograms

    var body: some View {
        HStack(spacing: 14) {
            IconBadge(systemImage: "figure.strengthtraining.traditional")
            Text(exercise.name)
                .font(.headline)
            Spacer()
            HStack(spacing: 4) {
                TextField("0", value: $exercise.weight, format: .number)
                    .keyboardType(.decimalPad)
                    .focused($isWeightFocused)
                    .multilineTextAlignment(.trailing)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .monospacedDigit()
                    .fixedSize()
                Text(weightUnit.symbol)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.fill.tertiary, in: .capsule)
            .onTapGesture { isWeightFocused = true }
        }
        .padding(.vertical, 4)
    }
}

/// A simple form for adding a new exercise (name + weight) to a routine.
private struct AddExerciseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let routine: Routine

    @State private var name = ""
    @State private var weight: Double?
    @AppStorage(SettingsKeys.weightUnit) private var weightUnit: WeightUnit = .kilograms

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Exercise") {
                    TextField("Name (e.g. Bench Press)", text: $name)
                }
                Section("Current Weight") {
                    HStack {
                        TextField("0", value: $weight, format: .number)
                            .keyboardType(.decimalPad)
                            .font(.system(.title2, design: .rounded, weight: .bold))
                            .monospacedDigit()
                        Text(weightUnit.symbol)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("New Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", action: addExercise)
                        .disabled(trimmedName.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func addExercise() {
        guard !trimmedName.isEmpty else { return }
        let exercise = Exercise(name: trimmedName, weight: weight ?? 0)
        exercise.routine = routine
        modelContext.insert(exercise)
        dismiss()
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Routine.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let routine = Routine(name: "Push Day")
    container.mainContext.insert(routine)
    for (name, weight) in [("Bench Press", 80.0), ("Overhead Press", 45.0), ("Incline Dumbbell Press", 30.0)] {
        let exercise = Exercise(name: name, weight: weight)
        exercise.routine = routine
        container.mainContext.insert(exercise)
    }
    return NavigationStack {
        RoutineDetailView(routine: routine)
    }
    .modelContainer(container)
}

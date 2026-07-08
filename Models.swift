//
//  Models.swift
//  simple-weights-tracker
//
//  SwiftData models for routines and their exercises.
//

import Foundation
import SwiftData

/// A workout routine (e.g. "Push Day") containing a list of exercises.
@Model
final class Routine {
    var name: String
    /// Exercises belonging to this routine. Deleting the routine deletes them too.
    @Relationship(deleteRule: .cascade, inverse: \Exercise.routine)
    var exercises: [Exercise] = []

    init(name: String) {
        self.name = name
    }
}

/// A single exercise with just a name and the current weight being lifted.
@Model
final class Exercise {
    var name: String
    var weight: Double
    var routine: Routine?

    init(name: String, weight: Double) {
        self.name = name
        self.weight = weight
    }
}

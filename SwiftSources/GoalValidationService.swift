import Foundation

enum GoalValidationError: String, LocalizedError, Identifiable {
    case missingTitle
    case missingDeadline
    case missingLifeArea
    case missingTaskTemplate
    case missingScheduleDays

    var id: String { rawValue }

    var errorDescription: String? {
        switch self {
        case .missingTitle:
            return "Add a goal name before saving."
        case .missingDeadline:
            return "Choose a deadline before saving."
        case .missingLifeArea:
            return "Choose a life area before saving."
        case .missingTaskTemplate:
            return "Add at least one task before generating the plan."
        case .missingScheduleDays:
            return "Choose at least one day for repeated tasks."
        }
    }
}

struct GoalValidationService {
    func validateGoalDraft(
        title: String,
        category: String,
        deadline: Date?,
        milestones: [Milestone]
    ) -> [GoalValidationError] {
        var errors: [GoalValidationError] = []

        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.missingTitle)
        }

        if category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.missingLifeArea)
        }

        if deadline == nil {
            errors.append(.missingDeadline)
        }

        if milestones.isEmpty {
            errors.append(.missingTaskTemplate)
        }

        let hasInvalidRepeatingTask = milestones.contains { milestone in
            milestone.repeatsDaily == false &&
            milestone.dueDate == nil &&
            milestone.repeatWeekdays.isEmpty
        }
        if hasInvalidRepeatingTask {
            errors.append(.missingScheduleDays)
        }

        return Array(Set(errors)).sorted { $0.rawValue < $1.rawValue }
    }
}


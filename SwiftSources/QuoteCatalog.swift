import Foundation

enum QuoteCatalog {
    static let quotes = [
        "Small actions repeated daily create extraordinary lives.",
        "You do not need a perfect day. You need one honest step.",
        "Discipline is choosing the future you asked for.",
        "The person you become is built in ordinary moments.",
        "A tiny promise kept is still proof.",
        "Progress counts even when it is quiet.",
        "Today does not need to be dramatic to matter.",
        "Start smaller than your resistance.",
        "Momentum begins where perfection ends.",
        "Your future self is shaped by what you repeat.",
        "One step is enough to change the direction of the day.",
        "Consistency is self-trust in motion.",
        "Make the next step so clear it feels possible.",
        "The goal is built by the task you do today.",
        "Return gently. Continue anyway.",
        "You are allowed to restart without starting over.",
        "A clear plan protects motivation.",
        "Energy follows action more often than action follows energy.",
        "You build identity by keeping small promises.",
        "The future gets closer through repeated evidence.",
        "Do the version you can do today.",
        "Your streak is a relationship with your plan.",
        "The work counts before it looks impressive.",
        "Tiny actions are how big changes enter real life.",
        "Choose the step that keeps the door open.",
        "Progress is easier to repeat when it feels kind.",
        "You are closer than a blank page.",
        "Let today be simple and real.",
        "A small win is still a vote for your future.",
        "Begin again before the old story hardens."
    ]

    static func quote(for date: Date = Date()) -> String {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return quotes[day % quotes.count]
    }
}


import Foundation

#if canImport(FirebaseStorage)
import FirebaseStorage
#endif

struct DailyQuote: Identifiable, Codable, Equatable {
    var id: String
    var text: String
    var author: String?
    var active: Bool?
}

enum QuoteCatalog {
    static let defaultQuotes = [
        DailyQuote(id: "quote_001", text: "Begin with one step.", author: "Lucy", active: true),
        DailyQuote(id: "quote_002", text: "Small wins still count.", author: "Lucy", active: true),
        DailyQuote(id: "quote_003", text: "Keep the promise small.", author: "Lucy", active: true),
        DailyQuote(id: "quote_004", text: "Progress can be quiet.", author: "Lucy", active: true),
        DailyQuote(id: "quote_005", text: "Today only needs one move.", author: "Lucy", active: true),
        DailyQuote(id: "quote_006", text: "Return gently. Continue.", author: "Lucy", active: true),
        DailyQuote(id: "quote_007", text: "Make it easy to start.", author: "Lucy", active: true),
        DailyQuote(id: "quote_008", text: "Do the next clear thing.", author: "Lucy", active: true),
        DailyQuote(id: "quote_009", text: "Your effort is evidence.", author: "Lucy", active: true),
        DailyQuote(id: "quote_010", text: "Start before it feels perfect.", author: "Lucy", active: true),
        DailyQuote(id: "quote_011", text: "Tiny actions build trust.", author: "Lucy", active: true),
        DailyQuote(id: "quote_012", text: "Choose steady over dramatic.", author: "Lucy", active: true),
        DailyQuote(id: "quote_013", text: "One honest step is enough.", author: "Lucy", active: true),
        DailyQuote(id: "quote_014", text: "Momentum loves simple plans.", author: "Lucy", active: true),
        DailyQuote(id: "quote_015", text: "The small version counts.", author: "Lucy", active: true),
        DailyQuote(id: "quote_016", text: "Keep the door open.", author: "Lucy", active: true),
        DailyQuote(id: "quote_017", text: "You can restart softly.", author: "Lucy", active: true),
        DailyQuote(id: "quote_018", text: "Let today be real.", author: "Lucy", active: true),
        DailyQuote(id: "quote_019", text: "Action makes clarity easier.", author: "Lucy", active: true),
        DailyQuote(id: "quote_020", text: "Build proof, not pressure.", author: "Lucy", active: true),
        DailyQuote(id: "quote_021", text: "Consistency is self-trust.", author: "Lucy", active: true),
        DailyQuote(id: "quote_022", text: "Make future you visible.", author: "Lucy", active: true),
        DailyQuote(id: "quote_023", text: "Less friction. More follow-through.", author: "Lucy", active: true),
        DailyQuote(id: "quote_024", text: "Protect your next step.", author: "Lucy", active: true),
        DailyQuote(id: "quote_025", text: "Your pace is allowed.", author: "Lucy", active: true),
        DailyQuote(id: "quote_026", text: "Begin again today.", author: "Lucy", active: true),
        DailyQuote(id: "quote_027", text: "One task can shift the day.", author: "Lucy", active: true),
        DailyQuote(id: "quote_028", text: "Quiet progress is progress.", author: "Lucy", active: true),
        DailyQuote(id: "quote_029", text: "Your plan needs kindness.", author: "Lucy", active: true),
        DailyQuote(id: "quote_030", text: "Keep going, lightly.", author: "Lucy", active: true)
    ]

    static func quote(for date: Date = Date(), from quotes: [DailyQuote] = defaultQuotes) -> String {
        guard let quote = selectedQuote(for: date, from: quotes) else { return "" }
        return quote.text
    }

    static func selectedQuote(for date: Date = Date(), from quotes: [DailyQuote] = defaultQuotes) -> DailyQuote? {
        let activeQuotes = quotes.filter { $0.active != false && $0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false }
        guard activeQuotes.isEmpty == false else { return nil }

        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return activeQuotes[day % activeQuotes.count]
    }
}

final class FirebaseQuoteService {
    private let quotesPath = "assets/quotes/quotes.json"
    private let maxQuotesFileSize: Int64 = 512 * 1024

    func quoteOfTheDay(for date: Date = Date()) async -> String {
        guard let quotes = try? await fetchQuotes(), quotes.isEmpty == false else {
            return QuoteCatalog.quote(for: date)
        }

        return QuoteCatalog.quote(for: date, from: quotes)
    }

    private func fetchQuotes() async throws -> [DailyQuote] {
        #if canImport(FirebaseStorage)
        let reference = Storage.storage().reference(withPath: quotesPath)
        let data = try await fetchData(from: reference)
        let payload = try JSONDecoder().decode(DailyQuotePayload.self, from: data)
        return payload.quotes
        #else
        return QuoteCatalog.defaultQuotes
        #endif
    }

#if canImport(FirebaseStorage)
    private func fetchData(from reference: StorageReference) async throws -> Data {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Data, Error>) in
            reference.getData(maxSize: maxQuotesFileSize) { data, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let data {
                    continuation.resume(returning: data)
                } else {
                    continuation.resume(throwing: URLError(.badServerResponse))
                }
            }
        }
    }
#endif
}

private struct DailyQuotePayload: Codable {
    var quotes: [DailyQuote]
}

import Foundation

struct AiTaskPlanRequest: Codable {
    var goalTitle: String
    var category: String
    var deadline: Date
    var daysPerWeek: Int
    var minutesPerSession: Int
    var preferredWeekdays: [Int]
}

struct AiTaskPlanResult: Codable {
    var tasks: [Milestone]
    var note: String
}

struct AiFutureImageRequest: Codable {
    var sourceImageBase64: String
    var sourceImageMimeType: String
    var vision: String
    var areaVisions: [String: String]
}

struct AiFutureImageResult: Codable {
    var imageUrl: String
}

final class AiService {
    private let baseUrl: URL?
    private let session: URLSession
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(baseUrl: String = LevelUpAppConfig.aiBaseUrl, session: URLSession = .shared) {
        self.baseUrl = URL(string: baseUrl.trimmingCharacters(in: .whitespacesAndNewlines))
        self.session = session
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    var hasBackend: Bool { baseUrl != nil }

    func generateTaskPlan(_ request: AiTaskPlanRequest) async -> AiTaskPlanResult {
        if let backend = try? await generateTaskPlanFromBackend(request) {
            return backend
        }
        return generateLocalTaskPlan(request)
    }

    func generateFutureImage(sourceImageData: Data, mimeType: String, vision: String, areaVisions: [String: String]) async throws -> AiFutureImageResult? {
        guard let baseUrl else { return nil }
        var urlRequest = URLRequest(url: baseUrl.appendingPathComponent("futureImage"))
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let request = AiFutureImageRequest(
            sourceImageBase64: sourceImageData.base64EncodedString(),
            sourceImageMimeType: mimeType,
            vision: vision,
            areaVisions: areaVisions
        )
        urlRequest.httpBody = try encoder.encode(request)
        let (data, response) = try await session.data(for: urlRequest)
        guard (response as? HTTPURLResponse)?.statusCode ?? 500 < 300 else { return nil }
        return try decoder.decode(AiFutureImageResult.self, from: data)
    }

    private func generateTaskPlanFromBackend(_ request: AiTaskPlanRequest) async throws -> AiTaskPlanResult? {
        guard let baseUrl else { return nil }
        var urlRequest = URLRequest(url: baseUrl.appendingPathComponent("taskPlan"))
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try encoder.encode(request)
        let (data, response) = try await session.data(for: urlRequest)
        guard (response as? HTTPURLResponse)?.statusCode ?? 500 < 300 else { return nil }
        let result = try decoder.decode(AiTaskPlanResult.self, from: data)
        return result.tasks.isEmpty ? nil : result
    }

    private func generateLocalTaskPlan(_ request: AiTaskPlanRequest) -> AiTaskPlanResult {
        let title = request.goalTitle.lowercased()
        if title.contains("book") || title.contains("knih") {
            return bookPlan(request)
        }
        if title.contains("run") || title.contains("jog") || title.contains("running") || title.contains("10k") || title.contains("10 km") {
            return runningPlan(request)
        }
        return habitPlan(request)
    }

    private func bookPlan(_ request: AiTaskPlanRequest) -> AiTaskPlanResult {
        let calendar = Calendar.current
        let now = Date()
        let monthCount = max(1, min(12, calendar.dateComponents([.month], from: now, to: request.deadline).month ?? 1))
        let tasks = (0..<monthCount).map { index in
            let dueDate = calendar.date(byAdding: .month, value: index + 1, to: now) ?? request.deadline
            return Milestone(
                id: "ai_book_\(index)",
                title: "Finish book \(index + 1)",
                subtitle: "One book this month",
                completed: false,
                dueDate: min(dueDate, request.deadline),
                repeatsDaily: false,
                repeatWeekdays: []
            )
        }
        return AiTaskPlanResult(tasks: tasks, note: "Drafted a monthly reading plan. Review titles and dates before saving.")
    }

    private func runningPlan(_ request: AiTaskPlanRequest) -> AiTaskPlanResult {
        let days = request.preferredWeekdays.isEmpty ? defaultWeekdays(request.daysPerWeek) : request.preferredWeekdays
        return AiTaskPlanResult(
            tasks: [
                Milestone(id: "ai_run_easy", title: "Easy run", subtitle: "\(request.minutesPerSession) min base run", completed: false, dueDate: nil, repeatsDaily: false, repeatWeekdays: days),
                Milestone(id: "ai_run_progress", title: "Progressive run", subtitle: "Increase distance gradually each week", completed: false, dueDate: nil, repeatsDaily: false, repeatWeekdays: Array(days.prefix(1))),
                Milestone(id: "ai_run_goal", title: "Run 10 km", subtitle: "Goal check", completed: false, dueDate: request.deadline, repeatsDaily: false, repeatWeekdays: [])
            ],
            note: "Drafted a progressive running plan. Adjust intensity to your real level."
        )
    }

    private func habitPlan(_ request: AiTaskPlanRequest) -> AiTaskPlanResult {
        let days = request.preferredWeekdays.isEmpty ? defaultWeekdays(request.daysPerWeek) : request.preferredWeekdays
        return AiTaskPlanResult(
            tasks: [
                Milestone(id: "ai_habit_repeat", title: "Practice \(request.goalTitle)", subtitle: "\(request.minutesPerSession) min session", completed: false, dueDate: nil, repeatsDaily: false, repeatWeekdays: days),
                Milestone(id: "ai_habit_review", title: "Review progress", subtitle: "Adjust the plan before the deadline", completed: false, dueDate: request.deadline, repeatsDaily: false, repeatWeekdays: [])
            ],
            note: "Drafted a simple recurring plan. Review frequency before saving."
        )
    }

    private func defaultWeekdays(_ count: Int) -> [Int] {
        Array([1, 3, 5, 2, 4, 6, 7].prefix(max(1, min(7, count))))
    }
}

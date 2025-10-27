//
//  Task.swift
//

import UIKit

struct Task: Codable, Equatable, Hashable {

    var title: String
    var note: String?
    var dueDate: Date

    // Flags + Internal State
    var isComplete: Bool = false {
        didSet { completedDate = isComplete ? Date() : nil }
    }

    private(set) var createdDate: Date = Date()
    private(set) var completedDate: Date?
    private(set) var id: String = UUID().uuidString

    // Init (same default behavior)
    init(title: String, note: String? = nil, dueDate: Date = Date()) {
        self.title = title
        self.note = note
        self.dueDate = dueDate
    }
}

extension Task {

    private static let storageKey = "com.ahmad.taskmate.tasks"  // unique to you ✅

    // Save/update the entire task list
    static func save(_ tasks: [Task]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        guard let data = try? encoder.encode(tasks) else {
            print("❌ [Task] save failed to encode")
            return
        }

        UserDefaults.standard.set(data, forKey: storageKey)
        print("💾 [Task] save -> \(tasks.count) item(s)")
    }

    // Read current tasks (empty if none)
    static func getTasks() -> [Task] {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            print("📭 [Task] getTasks -> none")
            return []
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let tasks = (try? decoder.decode([Task].self, from: data)) ?? []
        print("📬 [Task] getTasks -> \(tasks.count) item(s)")
        return tasks
    }

    // Insert or update this task
    func save() {
        var all = Task.getTasks()

        if let index = all.firstIndex(where: { $0.id == self.id }) {
            all[index] = self
            print("✏️ [Task] updated: \(title)")
        } else {
            all.append(self)
            print("🆕 [Task] added: \(title)")
        }

        Task.save(all)
    }
}

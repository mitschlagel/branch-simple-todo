//
//  TodoItem.swift
//  SimpleTodo
//
//  Created by Spencer Jones on 12/14/25.
//

import Foundation

struct TodoItem: Identifiable, Codable {
    let id: UUID
    let title: String
    var isCompleted: Bool
    let createdAt: Date
    
    init(id: UUID, title: String, isCompleted: Bool = false, createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }
    
    // For handling API response
    enum CodingKeys: String, CodingKey {
        case id, title
        case isCompleted = "completed"
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        // API returns integer ID, convert to deterministic UUID
        let apiId = try container.decode(Int.self, forKey: .id)
        // Create a deterministic UUID from the integer ID
        let uuidString = String(format: "00000000-0000-0000-0000-%012d", apiId)
        id = UUID(uuidString: uuidString) ?? UUID()
        title = try container.decode(String.self, forKey: .title)
        isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
        createdAt = Date()
    }
}

extension TodoEntity {
    func toTodoItem() -> TodoItem {
        return TodoItem(
            id: self.id ?? UUID(),
            title: self.title ?? "",
            isCompleted: self.isCompleted,
            createdAt: self.createdAt ?? Date()
        )
    }
    
    func update(from item: TodoItem) {
        self.id = item.id
        self.title = item.title
        self.isCompleted = item.isCompleted
        self.createdAt = item.createdAt
    }
}

//
//  TodoItem.swift
//  SimpleTodo
//
//  Created by Spencer Jones on 12/14/25.
//

import Foundation

struct TodoItem: Identifiable, Codable {
    let id: Int
    let title: String
    var isCompleted: Bool
    let createdAt: Date
    
    init(id: Int, title: String, isCompleted: Bool = false, createdAt: Date = Date()) {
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
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
        createdAt = Date()
    }
}

extension TodoEntity {
    func toTodoItem() -> TodoItem {
        return TodoItem(
            id: Int(self.id),
            title: self.title ?? "",
            isCompleted: self.isCompleted,
            createdAt: self.createdAt ?? Date()
        )
    }
    
    func update(from item: TodoItem) {
        self.id = Int32(item.id)
        self.title = item.title
        self.isCompleted = item.isCompleted
        self.createdAt = item.createdAt
    }
}

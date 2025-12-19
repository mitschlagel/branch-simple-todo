//
//  TodoService.swift
//  SimpleTodo
//
//  Created by Spencer Jones on 12/14/25.
//

import Foundation
import SwiftUI

class TodoService: TodoServiceProtocol {
    
    private let urlString = "https://jsonplaceholder.typicode.com/todos"
    
    func fetchTodos() async throws -> [TodoItem] {
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let toDos = try JSONDecoder().decode([TodoItem].self, from: data)
        
        return toDos
    }
}

protocol TodoServiceProtocol {
    func fetchTodos() async throws -> [TodoItem]
}



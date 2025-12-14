//
//  ToDoService.swift
//  SimpleToDo
//
//  Created by Spencer Jones on 12/14/25.
//

import Foundation

class ToDoService {
    static let shared = ToDoService()
    private init() {}
    
    private let urlString = "https://jsonplaceholder.typicode.com/todos"
    
    func fetchToDos() async throws -> [ToDoItem] {
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let toDos = try JSONDecoder().decode([ToDoItem].self, from: data)
        
        return toDos
    }
    
}

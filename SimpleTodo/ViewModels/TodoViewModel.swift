//
//  TodoViewModel.swift
//  SimpleTodo
//
//  Created by Spencer Jones on 12/14/25.
//

import Foundation
import CoreData
import SwiftUI

@MainActor
class TodoViewModel: ObservableObject {
    
    private let coreDataManager: CoreDataManagerProtocol
    private let toDoService: TodoServiceProtocol
    
    @Published var todos: [TodoItem] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    init(coreDataManager: CoreDataManagerProtocol, toDoService: TodoServiceProtocol) {
        self.coreDataManager = coreDataManager
        self.toDoService = toDoService
        self.loadTodos()
    }
    
    func loadTodos() {
        let request: NSFetchRequest<TodoEntity> = TodoEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \TodoEntity.createdAt, ascending: false)]
        
        do {
            let entities = try coreDataManager.context.fetch(request)
            self.todos = entities.map { $0.toTodoItem() }
        } catch {
            errorMessage = "Failed to load Todos: \(error.localizedDescription)"
        }
    }
    
    func addTodo(title: String) {
        let newId = (todos.max(by: { $0.id < $1.id })?.id ?? 0) + 1
        let newTodo = TodoItem(id: newId, title: title)
        
        // save to core data
        let entity = TodoEntity(context: coreDataManager.context)
        entity.update(from: newTodo)
        
        do {
            try coreDataManager.save()
            loadTodos()
        } catch {
            errorMessage = "Failed to save Todo: \(error.localizedDescription)"
        }
    }
    
    func deleteTodo(_ toDo: TodoItem) {
        let request: NSFetchRequest<TodoEntity> = TodoEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", toDo.id)
        
        do {
            let entities = try coreDataManager.context.fetch(request)
            entities.forEach { coreDataManager.context.delete($0) }
            try coreDataManager.save()
            loadTodos()
        } catch {
            errorMessage = "Failed to delete Todo: \(error.localizedDescription)"
        }
    }
        
    func toggleComplete(_ todo: TodoItem) {
        let request: NSFetchRequest<TodoEntity> = TodoEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", todo.id)
        
        do {
            let entities = try coreDataManager.context.fetch(request)
            if let entity = entities.first {
                entity.isCompleted.toggle()
                try coreDataManager.save()
                loadTodos()
            }
        } catch {
            errorMessage = "Failed to update Todo: \(error.localizedDescription)"
        }
    }
    
    func fetchDemoTodos() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let demoTodos = try await toDoService.fetchTodos()
            
            for todo in demoTodos {
                let entity = TodoEntity(context: coreDataManager.context)
                entity.update(from: todo)
            }
            
            try coreDataManager.save()
            loadTodos()
        } catch {
            errorMessage = "Failed to fetch demo Todos: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func clearAllTodos() {
        let request: NSFetchRequest<NSFetchRequestResult> = TodoEntity.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        
        do {
            try coreDataManager.context.execute(deleteRequest)
            try coreDataManager.save()
            loadTodos()
        } catch {
            errorMessage = "Failed to clear Todos: \(error.localizedDescription)"
        }
    }
}

//
//  ToDoViewModel.swift
//  SimpleToDo
//
//  Created by Spencer Jones on 12/14/25.
//

import Foundation
import CoreData
import SwiftUI

@MainActor
class ToDoViewModel: ObservableObject {
    
    private let coreDataManager: CoreDataManagerProtocol
    private let toDoService: ToDoServiceProtocol
    
    @Published var todos: [ToDoItem] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    init(coreDataManager: CoreDataManagerProtocol, toDoService: ToDoServiceProtocol) {
        self.coreDataManager = coreDataManager
        self.toDoService = toDoService
        self.loadToDos()
    }
    
    func loadToDos() {
        let request: NSFetchRequest<ToDoEntity> = ToDoEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ToDoEntity.createdAt, ascending: false)]
        
        do {
            let entities = try coreDataManager.context.fetch(request)
            self.todos = entities.map { $0.toToDoItem() }
        } catch {
            errorMessage = "Failed to load ToDos: \(error.localizedDescription)"
        }
    }
    
    func addToDo(title: String) {
        let newId = (todos.max(by: { $0.id < $1.id })?.id ?? 0) + 1
        let newToDo = ToDoItem(id: newId, title: title)
        
        // save to core data
        let entity = ToDoEntity(context: coreDataManager.context)
        entity.update(from: newToDo)
        
        do {
            try coreDataManager.save()
            loadToDos()
        } catch {
            errorMessage = "Failed to save ToDo: \(error.localizedDescription)"
        }
    }
    
    func deleteToDo(_ toDo: ToDoItem) {
        let request: NSFetchRequest<ToDoEntity> = ToDoEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", toDo.id)
        
        do {
            let entities = try coreDataManager.context.fetch(request)
            entities.forEach { coreDataManager.context.delete($0) }
            try coreDataManager.save()
            loadToDos()
        } catch {
            errorMessage = "Failed to delete ToDo: \(error.localizedDescription)"
        }
    }
        
    func toggleComplete(_ toDo: ToDoItem) {
        let request: NSFetchRequest<ToDoEntity> = ToDoEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", toDo.id)
        
        do {
            let entities = try coreDataManager.context.fetch(request)
            if let entity = entities.first {
                entity.isCompleted.toggle()
                try coreDataManager.save()
                loadToDos()
            }
        } catch {
            errorMessage = "Failed to update ToDo: \(error.localizedDescription)"
        }
    }
    
    func fetchDemoToDos() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let demoToDos = try await toDoService.fetchToDos()
            
            for toDo in demoToDos {
                let entity = ToDoEntity(context: coreDataManager.context)
                entity.update(from: toDo)
            }
            
            try coreDataManager.save()
            loadToDos()
        } catch {
            errorMessage = "Failed to fetch demo ToDos: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func clearAllToDos() {
        let request: NSFetchRequest<NSFetchRequestResult> = ToDoEntity.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        
        do {
            try coreDataManager.context.execute(deleteRequest)
            try coreDataManager.save()
            loadToDos()
        } catch {
            errorMessage = "Failed to clear ToDos: \(error.localizedDescription)"
        }
    }
}

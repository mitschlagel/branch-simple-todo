//
//  ToDoViewModel.swift
//  SimpleToDo
//
//  Created by Spencer Jones on 12/14/25.
//

import Foundation
import CoreData
import Combine

@MainActor
class ToDoViewModel: ObservableObject {
    @Published var todos: [ToDoItem]
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private let coreDataManager: CoreDataManager
    private let toDoService: ToDoService
    
    init() {
        loadToDos()
    }
    
    func loadToDos() {
        let request: NSFetchRequest<ToDoEntity> = ToDoEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ToDoEntity.createdAt, ascending: false)]
        
        do {
            let entities = try CoreDataManager.shared.context.fetch(request)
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
        
        coreDataManager.save()
        loadToDos()
    }
}

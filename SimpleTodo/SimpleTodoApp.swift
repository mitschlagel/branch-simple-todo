//
//  SimpleTodoApp.swift
//  SimpleTodo
//
//  Created by Spencer Jones on 12/14/25.
//

import SwiftUI

@main
struct SimpleTodoApp: App {
    let viewModel = TodoViewModel(
        coreDataManager: CoreDataManager(),
        todoService: TodoService()
    )
    
    var body: some Scene {
        WindowGroup {
            TodoListView()
                .environmentObject(viewModel)
        }
    }
}

//
//  SimpleToDoApp.swift
//  SimpleToDo
//
//  Created by Spencer Jones on 12/14/25.
//

import SwiftUI

@main
struct SimpleToDoApp: App {
    let viewModel = ToDoViewModel(
        coreDataManager: CoreDataManager(),
        toDoService: ToDoService()
    )
    
    var body: some Scene {
        WindowGroup {
            ToDoListView()
                .environmentObject(viewModel)
        }
    }
}

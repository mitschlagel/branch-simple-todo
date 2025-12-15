//
//  SimpleToDoApp.swift
//  SimpleToDo
//
//  Created by Spencer Jones on 12/14/25.
//

import SwiftUI

@main
struct SimpleToDoApp: App {
    let persistenceController = CoreDataManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.context)
        }
    }
}

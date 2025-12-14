//
//  SimpleToDoApp.swift
//  SimpleToDo
//
//  Created by Spencer Jones on 12/14/25.
//

import SwiftUI

@main
struct SimpleToDoApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

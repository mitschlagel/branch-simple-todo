//
//  CoreDataManager.swift
//  SimpleToDo
//
//  Created by Spencer Jones on 12/14/25.
//

import CoreData
import Foundation

class CoreDataManager: CoreDataManagerProtocol {
    
    private var initializationError: Error?
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "SimpleToDo")
        container.loadPersistentStores { _, error in
            if let error = error {
                self.initializationError = error
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func save() throws {
        // Check if Core Data failed to initialize
        if let error = initializationError {
            throw error
        }
        
        if context.hasChanges {
            try context.save()
        }
    }
}

protocol CoreDataManagerProtocol {
    var context: NSManagedObjectContext { get }
    func save() throws
}

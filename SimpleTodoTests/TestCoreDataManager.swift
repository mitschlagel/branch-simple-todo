//
//  TestCoreDataManager.swift
//  SimpleTodoTests
//
//  Created by Spencer Jones on 12/19/25.
//

import CoreData
import Foundation
@testable import SimpleTodo

class TestCoreDataManager: CoreDataManagerProtocol {
    
    private var initializationError: Error?
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "SimpleTodo")
        
        // Use in-memory store for tests
        let storeDescription = NSPersistentStoreDescription()
        storeDescription.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [storeDescription]
        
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
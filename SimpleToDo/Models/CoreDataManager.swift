//
//  CoreDataManager.swift
//  SimpleToDo
//
//  Created by Spencer Jones on 12/14/25.
//

import CoreData
import Foundation
import SwiftUI

class CoreDataManager: CoreDataManagerProtocol, ObservableObject {
    static let shared = CoreDataManager()
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "SimpleToDo")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data error: \(error)")
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func save() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Save error: \(error)")
            }
        }
    }
}

protocol CoreDataManagerProtocol {
    var context: NSManagedObjectContext { get }
    func save()
}

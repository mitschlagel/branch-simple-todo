//
//  SimpleToDoTests.swift
//  SimpleToDoTests
//
//  Created by Spencer Jones on 12/14/25.
//

import XCTest
import CoreData
@testable import SimpleToDo

@MainActor
final class TodoViewModelTests: XCTestCase {
    var viewModel: ToDoViewModel!
    var mockCoreDataManager: CoreDataManagerProtocol!
    var mockToDoService: ToDoServiceProtocol!
    
    override func setUp() async throws {
        mockCoreDataManager = CoreDataManager()
        mockToDoService = ToDoService()
        viewModel = ToDoViewModel(coreDataManager: mockCoreDataManager, toDoService: mockToDoService)
    }
    
    override func tearDown() async throws {
        viewModel = nil
        mockCoreDataManager = nil
        mockToDoService = nil
    }
    
    func testAddTodo() {
        // Given
        let initialCount = viewModel.todos.count
        let title = "Make Foo"
        
        // When
        viewModel.addToDo(title: title)
        
        // Then
        XCTAssertEqual(viewModel.todos.count, initialCount + 1)
        XCTAssertEqual(viewModel.todos.first?.title, title)
        XCTAssertFalse(viewModel.todos.first?.isCompleted ?? true)
    }
    
    func testDeleteTodo() {
        // Given
        viewModel.addToDo(title: "Order Foo")
        let initialCount = viewModel.todos.count
        let todoToDelete = viewModel.todos.first!
        
        // When
        viewModel.deleteToDo(todoToDelete)
        
        // Then
        XCTAssertEqual(viewModel.todos.count, initialCount - 1)
        XCTAssertFalse(viewModel.todos.contains { $0.id == todoToDelete.id })
    }
    
    func testToggleComplete() {
        // Given
        viewModel.addToDo(title: "Eat Foo")
        let todo = viewModel.todos.first!
        let initialState = todo.isCompleted
        
        // When
        viewModel.toggleComplete(todo)
        
        // Then
        let updatedTodo = viewModel.todos.first { $0.id == todo.id }
        XCTAssertNotEqual(updatedTodo?.isCompleted, initialState)
    }
    
    func testClearAllTodos() {
        // Given
        viewModel.addToDo(title: "Call Bob")
        viewModel.addToDo(title: "Call Alice")
        XCTAssertFalse(viewModel.todos.isEmpty)
        
        // When
        viewModel.clearAllToDos()
        
        // Then
        XCTAssertTrue(viewModel.todos.isEmpty)
    }
}

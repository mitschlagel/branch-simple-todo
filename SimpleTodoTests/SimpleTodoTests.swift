//
//  SimpleTodoTests.swift
//  SimpleTodoTests
//
//  Created by Spencer Jones on 12/14/25.
//

import XCTest
import CoreData
@testable import SimpleTodo

@MainActor
final class TodoViewModelTests: XCTestCase {
    var viewModel: TodoViewModel!
    var mockCoreDataManager: CoreDataManagerProtocol!
    var mockTodoService: TodoServiceProtocol!
    
    override func setUp() async throws {
        mockCoreDataManager = TestCoreDataManager()
        mockTodoService = TodoService()
        viewModel = TodoViewModel(coreDataManager: mockCoreDataManager, todoService: mockTodoService)
    }
    
    override func tearDown() async throws {
        viewModel = nil
        mockCoreDataManager = nil
        mockTodoService = nil
    }
    
    func testAddTodo() {
        // Given
        let initialCount = viewModel.todos.count
        let title = "Make Foo"
        
        // When
        viewModel.addTodo(title: title)
        
        // Then
        XCTAssertEqual(viewModel.todos.count, initialCount + 1)
        XCTAssertEqual(viewModel.todos.first?.title, title)
        XCTAssertFalse(viewModel.todos.first?.isCompleted ?? true)
    }
    
    func testDeleteTodo() {
        // Given
        viewModel.addTodo(title: "Order Foo")
        let initialCount = viewModel.todos.count
        let todoToDelete = viewModel.todos.first!
        
        // When
        viewModel.deleteTodo(todoToDelete)
        
        // Then
        XCTAssertEqual(viewModel.todos.count, initialCount - 1)
        XCTAssertFalse(viewModel.todos.contains { $0.id == todoToDelete.id })
    }
    
    func testToggleComplete() {
        // Given
        viewModel.addTodo(title: "Eat Foo")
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
        viewModel.addTodo(title: "Call Bob")
        viewModel.addTodo(title: "Call Alice")
        XCTAssertFalse(viewModel.todos.isEmpty)
        
        // When
        viewModel.clearAllTodos()
        
        // Then
        XCTAssertTrue(viewModel.todos.isEmpty)
    }
}

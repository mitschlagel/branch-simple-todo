# iOS Todo App - Step by Step Guide

## Project Setup

### 1. Create New Xcode Project
1. Open Xcode
2. Create new project → iOS → App
3. Product Name: `TodoApp`
4. Interface: SwiftUI
5. Language: Swift
6. Use Core Data: ✅
7. Include Tests: ✅
8. Deployment Target: iOS 18.0 (latest)

## Project Structure

```
TodoApp/
├── Models/
│   ├── TodoItem.swift
│   ├── CoreDataManager.swift
│   └── TodoApp.xcdatamodeld
├── ViewModels/
│   └── TodoViewModel.swift
├── Views/
│   ├── ContentView.swift
│   ├── TodoListView.swift
│   ├── AddTodoView.swift
│   └── TodoRowView.swift
├── Services/
│   └── TodoService.swift
└── TodoAppTests/
    └── TodoViewModelTests.swift
```

## Step 1: Core Data Model Setup

### 1.1 Configure Core Data Entity
1. Open `TodoApp.xcdatamodeld`
2. Create entity named `TodoEntity`
3. Add attributes:
   - `id`: Integer 32
   - `title`: String
   - `isCompleted`: Boolean
   - `createdAt`: Date

### 1.2 Create CoreDataManager
Create `Models/CoreDataManager.swift`:

```swift
import CoreData
import Foundation

class CoreDataManager: ObservableObject {
    static let shared = CoreDataManager()
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "TodoApp")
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
```

## Step 2: Data Models

### 2.1 Create TodoItem Model
Create `Models/TodoItem.swift`:

```swift
import Foundation

struct TodoItem: Identifiable, Codable {
    let id: Int
    let title: String
    var isCompleted: Bool
    let createdAt: Date
    
    init(id: Int, title: String, isCompleted: Bool = false, createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }
    
    // For API response
    enum CodingKeys: String, CodingKey {
        case id, title
        case isCompleted = "completed"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
        createdAt = Date()
    }
}

// Core Data extension
extension TodoEntity {
    func toTodoItem() -> TodoItem {
        return TodoItem(
            id: Int(self.id),
            title: self.title ?? "",
            isCompleted: self.isCompleted,
            createdAt: self.createdAt ?? Date()
        )
    }
    
    func update(from item: TodoItem) {
        self.id = Int32(item.id)
        self.title = item.title
        self.isCompleted = item.isCompleted
        self.createdAt = item.createdAt
    }
}
```

## Step 3: Network Service

### 3.1 Create TodoService
Create `Services/TodoService.swift`:

```swift
import Foundation

class TodoService {
    static let shared = TodoService()
    private init() {}
    
    private let baseURL = "https://jsonplaceholder.typicode.com/todos"
    
    func fetchTodos() async throws -> [TodoItem] {
        guard let url = URL(string: baseURL) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let todos = try JSONDecoder().decode([TodoItem].self, from: data)
        
        // Limit to first 10 for demo
        return Array(todos.prefix(10))
    }
}
```

## Step 4: ViewModel (MVVM Pattern)

### 4.1 Create TodoViewModel
Create `ViewModels/TodoViewModel.swift`:

```swift
import Foundation
import CoreData
import Combine

@MainActor
class TodoViewModel: ObservableObject {
    @Published var todos: [TodoItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let coreDataManager = CoreDataManager.shared
    private let todoService = TodoService.shared
    
    init() {
        loadTodos()
    }
    
    // MARK: - Core Data Operations
    
    func loadTodos() {
        let request: NSFetchRequest<TodoEntity> = TodoEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \TodoEntity.createdAt, ascending: false)]
        
        do {
            let entities = try coreDataManager.context.fetch(request)
            todos = entities.map { $0.toTodoItem() }
        } catch {
            errorMessage = "Failed to load todos: \(error.localizedDescription)"
        }
    }
    
    func addTodo(title: String) {
        let newId = (todos.max(by: { $0.id < $1.id })?.id ?? 0) + 1
        let newTodo = TodoItem(id: newId, title: title)
        
        // Save to Core Data
        let entity = TodoEntity(context: coreDataManager.context)
        entity.update(from: newTodo)
        
        coreDataManager.save()
        loadTodos()
    }
    
    func deleteTodo(_ todo: TodoItem) {
        let request: NSFetchRequest<TodoEntity> = TodoEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", todo.id)
        
        do {
            let entities = try coreDataManager.context.fetch(request)
            entities.forEach { coreDataManager.context.delete($0) }
            coreDataManager.save()
            loadTodos()
        } catch {
            errorMessage = "Failed to delete todo: \(error.localizedDescription)"
        }
    }
    
    func toggleComplete(_ todo: TodoItem) {
        let request: NSFetchRequest<TodoEntity> = TodoEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", todo.id)
        
        do {
            let entities = try coreDataManager.context.fetch(request)
            if let entity = entities.first {
                entity.isCompleted.toggle()
                coreDataManager.save()
                loadTodos()
            }
        } catch {
            errorMessage = "Failed to update todo: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Network Operations
    
    func fetchDemoTodos() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let demoTodos = try await todoService.fetchTodos()
            
            // Save to Core Data
            for todo in demoTodos {
                let entity = TodoEntity(context: coreDataManager.context)
                entity.update(from: todo)
            }
            
            coreDataManager.save()
            loadTodos()
        } catch {
            errorMessage = "Failed to fetch demo todos: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func clearAllTodos() {
        let request: NSFetchRequest<NSFetchRequestResult> = TodoEntity.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        
        do {
            try coreDataManager.context.execute(deleteRequest)
            coreDataManager.save()
            loadTodos()
        } catch {
            errorMessage = "Failed to clear todos: \(error.localizedDescription)"
        }
    }
}
```

## Step 5: SwiftUI Views

### 5.1 Create TodoRowView
Create `Views/TodoRowView.swift`:

```swift
import SwiftUI

struct TodoRowView: View {
    let todo: TodoItem
    let onToggle: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onToggle) {
                Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(todo.isCompleted ? .green : .gray)
                    .font(.title2)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(todo.title)
                    .font(.body)
                    .strikethrough(todo.isCompleted)
                    .foregroundColor(todo.isCompleted ? .gray : .primary)
                
                Text(todo.createdAt, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .contentShape(Rectangle())
        .swipeActions(edge: .trailing) {
            Button("Delete", role: .destructive, action: onDelete)
        }
    }
}
```

### 5.2 Create AddTodoView
Create `Views/AddTodoView.swift`:

```swift
import SwiftUI

struct AddTodoView: View {
    @Binding var isPresented: Bool
    let onAdd: (String) -> Void
    
    @State private var title = ""
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                TextField("Todo title", text: $title)
                    .textFieldStyle(.roundedBorder)
                    .focused($isTextFieldFocused)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Add Todo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        onAdd(title)
                        isPresented = false
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                isTextFieldFocused = true
            }
        }
    }
}
```

### 5.3 Create TodoListView
Create `Views/TodoListView.swift`:

```swift
import SwiftUI

struct TodoListView: View {
    @StateObject private var viewModel = TodoViewModel()
    @State private var showingAddTodo = false
    
    var body: some View {
        NavigationView {
            VStack {
                if viewModel.todos.isEmpty && !viewModel.isLoading {
                    EmptyStateView()
                } else {
                    List {
                        ForEach(viewModel.todos) { todo in
                            TodoRowView(
                                todo: todo,
                                onToggle: { viewModel.toggleComplete(todo) },
                                onDelete: { viewModel.deleteTodo(todo) }
                            )
                        }
                    }
                }
            }
            .navigationTitle("Todo List")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add", systemImage: "plus") {
                        showingAddTodo = true
                    }
                }
                
                ToolbarItem(placement: .secondaryAction) {
                    Menu {
                        Button("Fetch Demo Todos") {
                            Task { await viewModel.fetchDemoTodos() }
                        }
                        
                        Button("Clear All", role: .destructive) {
                            viewModel.clearAllTodos()
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .overlay {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(.ultraThinMaterial)
                }
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .sheet(isPresented: $showingAddTodo) {
                AddTodoView(isPresented: $showingAddTodo) { title in
                    viewModel.addTodo(title: title)
                }
            }
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checklist")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No todos yet")
                .font(.title2)
                .foregroundColor(.gray)
            
            Text("Tap + to add a new todo or fetch demo todos from the menu")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
```

### 5.4 Update ContentView
Update `Views/ContentView.swift`:

```swift
import SwiftUI

struct ContentView: View {
    var body: some View {
        TodoListView()
    }
}

#Preview {
    ContentView()
}
```

### 5.5 Update App Entry Point
Update `TodoApp.swift`:

```swift
import SwiftUI

@main
struct TodoAppApp: App {
    let persistenceController = CoreDataManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.context)
        }
    }
}
```

## Step 6: Unit Tests

### 6.1 Create TodoViewModelTests
Create `TodoAppTests/TodoViewModelTests.swift`:

```swift
import XCTest
import CoreData
@testable import TodoApp

@MainActor
final class TodoViewModelTests: XCTestCase {
    var viewModel: TodoViewModel!
    var mockContext: NSManagedObjectContext!
    
    override func setUp() async throws {
        // Create in-memory Core Data stack for testing
        let persistentContainer = NSPersistentContainer(name: "TodoApp")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        persistentContainer.persistentStoreDescriptions = [description]
        
        persistentContainer.loadPersistentStores { _, error in
            XCTAssertNil(error)
        }
        
        mockContext = persistentContainer.viewContext
        
        // Override CoreDataManager for testing
        let mockCoreDataManager = CoreDataManager.shared
        mockCoreDataManager.persistentContainer = persistentContainer
        
        viewModel = TodoViewModel()
    }
    
    override func tearDown() async throws {
        viewModel = nil
        mockContext = nil
    }
    
    func testAddTodo() {
        // Given
        let initialCount = viewModel.todos.count
        let title = "Test Todo"
        
        // When
        viewModel.addTodo(title: title)
        
        // Then
        XCTAssertEqual(viewModel.todos.count, initialCount + 1)
        XCTAssertEqual(viewModel.todos.first?.title, title)
        XCTAssertFalse(viewModel.todos.first?.isCompleted ?? true)
    }
    
    func testDeleteTodo() {
        // Given
        viewModel.addTodo(title: "Test Todo")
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
        viewModel.addTodo(title: "Test Todo")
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
        viewModel.addTodo(title: "Test Todo 1")
        viewModel.addTodo(title: "Test Todo 2")
        XCTAssertFalse(viewModel.todos.isEmpty)
        
        // When
        viewModel.clearAllTodos()
        
        // Then
        XCTAssertTrue(viewModel.todos.isEmpty)
    }
}
```

## Step 7: Final Configuration

### 7.1 Update Info.plist (if needed)
Add network permissions for API calls:
```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

### 7.2 Test Your App
1. Build and run the app (⌘+R)
2. Test adding todos manually
3. Test fetching demo todos from the menu
4. Test deleting todos with swipe gestures
5. Test toggling completion status
6. Run unit tests (⌘+U)

## Key Features Implemented

✅ **MVVM Architecture**: Clear separation with TodoViewModel  
✅ **iPhone Compatibility**: SwiftUI with standard iOS components  
✅ **Add Todos**: Custom AddTodoView with text input  
✅ **Delete Todos**: Swipe-to-delete functionality  
✅ **Async API**: Fetches demo todos from JSONPlaceholder  
✅ **Core Data**: Persistent storage with TodoEntity  
✅ **SwiftUI**: 100% SwiftUI implementation  
✅ **Unit Tests**: Comprehensive ViewModel testing  
✅ **iOS 18**: Targets latest iOS version  

## Additional Features
- Empty state view for better UX
- Loading indicators during API calls
- Error handling with alerts
- Completion status toggle
- Date display for todos
- Menu for additional actions

Your todo app is now complete with all required functionality!
//
//  TodoListView.swift
//  SimpleTodo
//
//  Created by Spencer Jones on 12/15/25.
//

import SwiftUI

struct TodoListView: View {
    @EnvironmentObject private var viewModel: TodoViewModel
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
                ToolbarItemGroup(placement: .secondaryAction) {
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

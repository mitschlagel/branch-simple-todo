//
//  AddTodoView.swift
//  SimpleTodo
//
//  Created by Spencer Jones on 12/15/25.
//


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

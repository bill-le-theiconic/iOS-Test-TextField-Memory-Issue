//
//  ContentView.swift
//  Reproduce TextField issue
//
//  Created by Sang Le on 21/11/25.
//

import SwiftUI

class ContentViewModel: ObservableObject {
    @Published var presentedViewModel: PresentedViewModel?
    init() {
        
    }
    
    func createPresentedViewModel() {
        presentedViewModel = PresentedViewModel()
    }
}

struct ContentView: View {
    
    @State private var presented: Bool = false
    @StateObject private var viewModel: ContentViewModel = .init()
    
    
    var body: some View {
        Button("Present full Screen Cover") {
            viewModel.createPresentedViewModel()
        }
        .fullScreenCover(item: $viewModel.presentedViewModel, onDismiss: {
            viewModel.presentedViewModel = nil
        }) { vm in
            PresentedView(viewModel: vm)
        }
    }
}

class PresentedViewModel: ObservableObject, Identifiable {
    @Published var title: String = "Presented View"
    @Published var testVM: MyTestViewModel?
    
    let id: String = UUID().uuidString
    
    deinit {
        print("[Check] - PresentedViewModel deinit")
    }
    
    init() {
        
    }
    
    func createMyViewModel() {
        testVM = MyTestViewModel()
    }
}

struct PresentedView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: PresentedViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            Button("Present text field container view") {
                viewModel.createMyViewModel()
            }
            
            Button("Dismiss") {
             dismiss()
            }
        }
        .sheet(item: $viewModel.testVM, content: { vm in
            TextFieldContainerField(viewModel: vm)
                .presentationDetents([.medium])
        })
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.yellow.opacity(0.3))
    }
}



struct TextFieldContainerField: View {
    @State private var text: String = ""
    @ObservedObject var viewModel: MyTestViewModel
    @FocusState var isTextFieldFocused: Bool
    
    var body: some View {
        TextField("Test-Text-Field", text: $viewModel.testValue, onCommit: {
            isTextFieldFocused = false
        })
            .focused($isTextFieldFocused)
            .onDisappear {
                isTextFieldFocused = false
            }
    }
}

class MyTestViewModel: ObservableObject, Identifiable {
    deinit {
        print("[Check] - MyTestViewModel deinit")
    }
    @Published var testValue: String = ""
    let id = UUID().uuidString
    
    init() { }
}

extension MyTestViewModel: Equatable {
    static func == (lhs: MyTestViewModel, rhs: MyTestViewModel) -> Bool {
        return lhs.id == rhs.id
    }
}

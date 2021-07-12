//
//  SelectFoundView.swift
//  Plates
//
//  Created by Trevor Piltch on 6/24/21.
//

import SwiftUI

struct SelectFoundView: View {
    @Environment(\.presentationMode) var presentationMode

    var passedAll: [String]
    @State var passedFound: Set<String> = Set<String>()
    @Binding var found: [String]
    
    var body: some View {
            List(passedAll, id: \.self, selection: $passedFound) { item in
                Text(item)
            }
            .navigationBarItems(leading: EditButton(), trailing: Button {
                found.removeAll()
                for item in passedFound {
                    found.append(item)
                }
                
                presentationMode.wrappedValue.dismiss()
            } label: {
                Text(passedFound.count == 1 ? "Add \(passedFound.count) item" : "Add \(passedFound.count) items")
            }
            )
            .listStyle(.plain)
            .navigationTitle("Found Plates")
    }
}

struct SelectFoundView_Previews: PreviewProvider {
    static var previews: some View {
        SelectFoundView(passedAll: ["Maine", "New York"], found: .constant([]))
    }
}

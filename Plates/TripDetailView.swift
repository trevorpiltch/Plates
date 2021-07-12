//
//  TripDetailView.swift
//  Plates
//
//  Created by Trevor Piltch on 6/28/21.
//

import SwiftUI

struct TripDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @State var showEditFound = false
    @State var found: [String] = []
    
    var selectedTrip: Trip
    
    var body: some View {
        List {
            HStack {
                RoundedRectImageView(imageName: "calendar.circle.fill", color: .purple, size: 36)
                
                Text("Start date: \(dateFormatter.string(from: selectedTrip.beginDate!))")
            }
            
            if !selectedTrip.ongoing {
                HStack {
                    RoundedRectImageView(imageName: "calendar.circle.fill", color: .red, size: 36)
                    
                    Text("End date: \(dateFormatter.string(from: selectedTrip.finishDate!))")
                }
            }
            
            VStack(alignment: .leading) {
                HStack {
                    RoundedRectImageView(imageName: "checkmark.circle.fill", color: .orange, size: 36)
                    
                    Text("Found Plates (\(selectedTrip.found!.count))")
                    
                    Button {
                        showEditFound.toggle()
                    } label: {
                        Image(systemName: "plus.circle")
                    }
                }
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(selectedTrip.found!.indices, id: \.self) { index in
                            Text((selectedTrip.found?[index])! as String)
                                .frame(width: CGFloat((selectedTrip.found?[index].length)! * 13), height: 32)
                                .foregroundColor(.white)
                                .background(Color.accentColor)
                                .cornerRadius(10)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showEditFound, onDismiss: {
            if found.count > selectedTrip.found!.count {
                print("Updated")
                selectedTrip.found = found as [NSString]
                
                do {
                    try viewContext.save()
                }
                catch {
                    print(error.localizedDescription)
                }
            }
        }) {
            let urlSet = selectedTrip.found!.reduce(into: Set<String>(), { (urls, object) in
                urls.insert(object as String)
            })
            
            NavigationView {
            SelectFoundView(passedAll: allStates, passedFound: urlSet, found: $found)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(selectedTrip.title!)
        .toolbar {
            ToolbarItemGroup(placement: .bottomBar) {
                EditButton()
                
                
                Spacer()
               
                Button {
                    print("Delete")
                } label: {
                    Text("Delete")
                        .foregroundColor(.red)
                }
            }

        }
    }
}

//struct TripDetailView_Previews: PreviewProvider {
//    static var previews: some View {
//        TripDetailView(selectedTrip: )
//    }
//}

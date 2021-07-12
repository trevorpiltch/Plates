//
//  ContentView.swift
//  Plates
//
//  Created by Trevor Piltch on 6/14/21.
//

import SwiftUI
import CoreData


struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(sortDescriptors: [], animation: .default)
    private var trips: FetchedResults<Trip>
    
    @State var expanded = false
    @State var searchText = ""
    @State var showAddTrip = false
    
    var body: some View {
        NavigationView {
            List {
                Section(header:Text("In Progress")) {
                    ForEach(trips.filter( {
                        $0.ongoing
                    }), id: \.id) { trip in
                        NavigationLink(destination:
                                        TripDetailView(selectedTrip: trip)                .environment(\.managedObjectContext, viewContext)
) {
                            HStack {
                                RoundedRectImageView(imageName: trip.image!, color: convertCoreDataToColor(color: trip.color!), size: 36)
                                
                                VStack(alignment: .leading) {
                                    Text(trip.found!.count == 1 ? "\(trip.title!) – \(trip.found!.count) Plate Found" : "\(trip.title!) – \(trip.found!.count) Plates Found")
                                    
                                    Text(dateFormatter.string(from: trip.beginDate!))
                                        .font(.footnote)
                                        .opacity(0.8)
                                        .onTapGesture {
                                            print(trip.title!)
                                        }
                                }
                            }
                            
                        }
                        
                    }
                    .onDelete(perform: deleteItems)
                }
                Section(header:Text("Finished")) {
                    ForEach(trips.filter( {
                        !$0.ongoing
                    }), id: \.id) { trip in
                        NavigationLink(destination: TripDetailView(selectedTrip: trip).environment(\.managedObjectContext, viewContext)) {
                            HStack {
                                RoundedRectImageView(imageName: trip.image!, color: convertCoreDataToColor(color: trip.color!), size: 36)
                                
                                VStack(alignment: .leading) {
                                    Text(trip.found!.count == 1 ? "\(trip.title!) – \(trip.found!.count) Plate Found" : "\(trip.title!) – \(trip.found!.count) Plates Found")
                                    
                                    Text(dateFormatter.string(from: trip.beginDate!))
                                        .font(.footnote)
                                        .opacity(0.8)
                                        .onTapGesture {
                                            print(trip.title!)
                                        }
                                }
                            }
                        }
                    }
                    .onDelete(perform: deleteItems)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Plates")
            .navigationBarItems(
                trailing:
                    Button(action: {
                showAddTrip.toggle()
            }) {
                Image(systemName: "plus")
            }
            )
        }
        //            .searchable(text: $searchText)
        .sheet(isPresented: $showAddTrip) {
            AddTripView()
        }
        
    }
    
    private func addItem() {
        withAnimation {
            let newTrip = Trip(context: viewContext)
            newTrip.title = "Testing"
            
            do {
                try viewContext.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            offsets.map { trips[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
}



struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}

private let itemFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .medium
    return formatter
}()


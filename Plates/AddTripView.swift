//
//  AddTripView.swift
//  Plates
//
//  Created by Trevor Piltch on 6/17/21.
//

import SwiftUI

struct AddTripView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    @State var title = ""
    @State var startDate = Date()
    @State var endDate = Date()
    @State var isOngoing = true
    @State var found: [String] = []
    @State var tripIcon = allSymbols[0]
    @State var tripColor = Color.red
    
    var gridItemLayout = [GridItem(), GridItem(), GridItem()]
    
    var body: some View {
        NavigationView {
            List {
                HStack {
                    RoundedRectImageView(imageName: "calendar.circle.fill", color: .green, size: 36)
                    
                    Toggle(isOn: $isOngoing) {
                        Text("Currently Ongoing")
                    }
                }
                
                HStack {
                    RoundedRectImageView(imageName: "calendar.circle.fill", color: .purple, size: 36)
                    
                    DatePicker("Trip Start Date", selection: $startDate, displayedComponents: .date)
                }
                
                if !isOngoing {
                    HStack {
                        RoundedRectImageView(imageName: "calendar.circle.fill", color: .red, size: 36)
                        
                        DatePicker("Trip End Date", selection: $endDate, displayedComponents: .date)
                    }
                }
                
                if #available(iOS 15.0, *) {
                    NavigationLink(destination: {
                        if !found.isEmpty {
                            let urlSet = found.reduce(into: Set<String>(), { (urls, object) in
                                urls.insert(object)
                            })
                            
                            SelectFoundView(passedAll: allStates, passedFound: urlSet, found: $found)
                        }
                        else {
                            SelectFoundView(passedAll: allStates, found: $found)
                        }
                    }) {
                        foundItems
                    }
                } else {
                    if !found.isEmpty {
                        let urlSet = found.reduce(into: Set<String>(), { (urls, object) in
                            urls.insert(object)
                        })
                        
                        NavigationLink(destination:
                                        SelectFoundView(passedAll: allStates, passedFound: urlSet, found: $found)) {
                            foundItems
                        }
                    }
                    else {
                        NavigationLink(destination:
                                        SelectFoundView(passedAll: allStates, found: $found)) {
                            foundItems
                        }
                    }
                }
                
                HStack {
                    RoundedRectImageView(imageName: "wake.circle.fill", color: .blue, size: 36)
                    
                    TextField("Trip Title", text: $title)
                }
                
                VStack(alignment: .leading) {
                    HStack {
                        RoundedRectImageView(imageName: "rectangle.on.rectangle.circle.fill", color: .black, size: 36)
                        
                        Text("Trip Color")
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(colors, id: \.self) { color in
                                ZStack {
                                    if tripColor == color {
                                        RoundedRectangle(cornerRadius: 17)
                                            .frame(width: 50, height: 50)
                                            .foregroundColor(.black)
                                    }
                                    
                                    RoundedRectangle(cornerRadius: 15)
                                        .frame(width: 44, height: 44)
                                        .foregroundColor(color)
                                        .opacity(tripColor == color ? 1 : 0.7)
                                        .onTapGesture {
                                            tripColor = color
                                        }
                                }
                            }
                        }
                    }
                }
                
                VStack(alignment: .leading) {
                    HStack {
                        RoundedRectImageView(imageName: "pencil.circle.fill", color: .yellow, size: 36)
                        
                        Text("Trip Icon")
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(allSymbols, id: \.self) { symbol in
                                ZStack {
                                    if tripIcon == symbol {
                                        RoundedRectangle(cornerRadius: 13)
                                            .frame(width: 50, height: 50)
                                            .foregroundColor(.black)
                                    }
                                    
                                    RoundedRectImageView(imageName: symbol, color: tripColor, size: 44)
                                        .opacity(tripIcon == symbol ? 1 : 0.7)
                                        .onTapGesture {
                                            tripIcon = symbol
                                        }
                                }
                            }
                        }
                    }
                }
                
            }
            .listStyle(.plain)
            .navigationTitle("Add Trip")
            .navigationBarItems(leading: Button(action: {
                presentationMode.wrappedValue.dismiss()
                resetData()
            }) {
                Text("Cancel")
                    .foregroundColor(.red)
            }, trailing: Button(action: {
                let NSFound = found as [NSString]
                
                let newTrip = Trip(context: viewContext)
                newTrip.beginDate = startDate
                newTrip.ongoing = isOngoing
                newTrip.title = title
                newTrip.image = tripIcon
                newTrip.color = "\(tripColor)"
                newTrip.found = NSFound
                newTrip.id = UUID()

                if isOngoing {
                    newTrip.finishDate = nil
                }
                else {
                    newTrip.finishDate = endDate
                }

                print("Attempting to save")

                do {
                    try viewContext.save()
                    print("Save complete")
                    presentationMode.wrappedValue.dismiss()
                    resetData()
                }
                catch {
                    print(error.localizedDescription)
                    print("Save Failed")
                }
                

            }) {
                Text("Add")
            }
            )
        }
    }
    
    var foundItems: some View {
        VStack(alignment: .leading) {
            HStack {
                RoundedRectImageView(imageName: "checkmark.circle.fill", color: .orange, size: 36)
                
                Text("Found Plates")
            }
            
            if !found.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(found.indices, id: \.self) { i in
                            Text(found[i])
                                .frame(width: CGFloat(found[i].count * 13), height: 32)
                                .foregroundColor(.white)
                                .background(Color.accentColor)
                                .cornerRadius(10)
                        }
                    }
                }
            }
            
        }
    }
    
    func resetData() {
        title = ""
        startDate = Date()
        endDate = Date()
        isOngoing = true
        found.removeAll()
        tripIcon = allSymbols[0]
        tripColor = Color.red
    }
}


struct AddTripView_Previews: PreviewProvider {
    static var previews: some View {
        AddTripView(found: [])
    }
}

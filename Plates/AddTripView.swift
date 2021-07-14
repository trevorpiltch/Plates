//
//  AddTripView.swift
//  Plates
//
//  Created by Trevor Piltch on 6/17/21.
//

import SwiftUI

struct AddTripView: View {
    @Environment(\.presentationMode) var presentationMode
    
    @ObservedObject var trip: TripModel
    
    var gridItemLayout = [GridItem(), GridItem(), GridItem()]
    
    var body: some View {
        NavigationView {
            List {
                HStack {
                    RoundedRectImageView(imageName: "calendar.circle.fill", color: .green, size: 36)
                    
                    Toggle(isOn: $trip.ongoing) {
                        Text("Currently Ongoing")
                    }
                }
                
                HStack {
                    RoundedRectImageView(imageName: "calendar.circle.fill", color: .purple, size: 36)
                    
                    DatePicker("Trip Start Date", selection: $trip.beginDate, displayedComponents: .date)
                }
                
                if !trip.ongoing {
                    HStack {
                        RoundedRectImageView(imageName: "calendar.circle.fill", color: .red, size: 36)
                        
                        DatePicker("Trip End Date", selection: $trip.finishDate, displayedComponents: .date)
                    }
                }
                
                if #available(iOS 15.0, *) {
                    NavigationLink(destination: {
                        if !trip.found.isEmpty {
                            let urlSet = trip.found.reduce(into: Set<String>(), { (urls, object) in
                                urls.insert(object)
                            })
                            
                            SelectFoundView(passedAll: allStates, passedFound: urlSet, found: $trip.found)
                        }
                        else {
                            SelectFoundView(passedAll: allStates, found: $trip.found)
                        }
                    }) {
                        foundItems
                    }
                } else {
                    if !trip.found.isEmpty {
                        let urlSet = trip.found.reduce(into: Set<String>(), { (urls, object) in
                            urls.insert(object)
                        })
                        
                        NavigationLink(destination:
                                        SelectFoundView(passedAll: allStates, passedFound: urlSet, found: $trip.found)) {
                            foundItems
                        }
                    }
                    else {
                        NavigationLink(destination:
                                        SelectFoundView(passedAll: allStates, found: $trip.found)) {
                            foundItems
                        }
                    }
                }
                
                HStack {
                    RoundedRectImageView(imageName: "wake.circle.fill", color: .blue, size: 36)
                    
                    TextField("Trip Title", text: $trip.title)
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
                                    if trip.color == "\(color)" {
                                        RoundedRectangle(cornerRadius: 17)
                                            .frame(width: 50, height: 50)
                                            .foregroundColor(.black)
                                    }
                                    
                                    RoundedRectangle(cornerRadius: 15)
                                        .frame(width: 44, height: 44)
                                        .foregroundColor(color)
                                        .opacity(trip.color == "\(color)" ? 1 : 0.7)
                                        .onTapGesture {
                                            trip.color = "\(color)"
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
                                    if trip.image == symbol {
                                        RoundedRectangle(cornerRadius: 13)
                                            .frame(width: 50, height: 50)
                                            .foregroundColor(.black)
                                    }
                                    
                                    RoundedRectImageView(imageName: symbol, color: convertCoreDataToColor(color: trip.color), size: 44)
                                        .opacity(trip.image == symbol ? 1 : 0.7)
                                        .onTapGesture {
                                            trip.image = symbol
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
            }) {
                Text("Cancel")
                    .foregroundColor(.red)
            }, trailing: Button(action: {
                trip.write()
                
                presentationMode.wrappedValue.dismiss()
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
            
            if !trip.found.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(trip.found.indices, id: \.self) { i in
                            Text(trip.found[i])
                                .frame(width: CGFloat(trip.found[i].count * 13), height: 32)
                                .foregroundColor(.white)
                                .background(Color.accentColor)
                                .cornerRadius(10)
                        }
                    }
                }
            }
            
        }
    }
}

struct AddTripView_Previews: PreviewProvider {
    static var previews: some View {
        AddTripView(trip: TripModel())
    }
}

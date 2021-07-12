//
//  PlatesApp.swift
//  Plates
//
//  Created by Trevor Piltch on 6/14/21.
//

import SwiftUI

@main
struct PlatesApp: App {
    init() {
        dateFormatter.dateFormat = "MM/dd/yyyy"
    }
    
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}


func convertCoreDataToColor(color: String) -> Color {
    switch(color.lowercased()) {
    case "red": return .red
    case "orange": return .orange
    case "yellow": return .yellow
    case "green": return .green
    case "blue": return .blue
    case "purple": return .purple
    default: return .black
    }
}

let dateFormatter = DateFormatter()

let screen = UIScreen.main.bounds.size

let allStates = [
    "Alabama",
    "Alaska",
    "Arizona",
    "Arkansas",
    "California",
    "Colorado",
    "Connecticut",
    "Delaware",
    "Dist. of Columbia",
    "Florida",
    "Georgia",
    "Hawaii",
    "Idaho",
    "Illinois",
    "Indiana",
    "Iowa",
    "Kansas",
    "Kentucky",
    "Louisiana",
    "Maine",
    "Maryland",
    "Massachusetts",
    "Michigan",
    "Minnesota",
    "Mississippi",
    "Missouri",
    "Montana",
    "Nebraska",
    "Nevada",
    "New Hampshire",
    "New Jersey",
    "New Mexico",
    "New York",
    "North Carolina",
    "North Dakota",
    "Ohio",
    "Oklahoma",
    "Oregon",
    "Pennsylvania",
    "Rhode Island",
    "South Carolina",
    "South Dakota",
    "Tennessee",
    "Texas",
    "Utah",
    "Vermont",
    "Virginia",
    "Washington",
    "West Virginia",
    "Wisconsin",
    "Wyoming",
]

let allSymbols = [
    "archivebox.circle.fill",
    "bookmark.circle.fill",
    "bag.circle.fill",
    "briefcase.circle.fill",
    "house.circle.fill",
    "building.2.crop.circle.fill",
    "pin.circle.fill",
    "mappin.circle.fill",
    "map.circle.fill",
    "airplane.circle.fill",
    "car.circle.fill",
    "tram.circle.fill",
    "bicycle.circle.fill",
    "bed.double.circle.fill",
    "figure.walk.circle.fill"
]

let colors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .white, .black]

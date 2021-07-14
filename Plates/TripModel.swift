//
//  TripModel.swift
//  Plates
//
//  Created by Trevor Piltch on 7/12/21.
//

import SwiftUI
import CoreData

class TripModel: ObservableObject {
    let context = PersistenceController.shared.container.viewContext
    
    @Published var data: [NSManagedObject] = []
    
    @Published var beginDate = Date()
    @Published var finishDate = Date()
    @Published var found: [String] = []
    @Published var id = UUID()
    @Published var image = ""
    @Published var ongoing = true
    @Published var title = ""
    @Published var color = ""
    
    init() {
        read()
    }
    
    init(beginDate: Date, finishDate: Date, found: [String], id: UUID, image: String, ongoing: Bool, title: String, color: String) {
        self.beginDate = beginDate
        self.finishDate = finishDate
        self.found = found
        self.id = id
        self.image = image
        self.ongoing = ongoing
        self.title = title
        self.color = color
    }
    
    //Creates fetchrequest and adds results to data
    func read() {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "Trip")
        
        do {
            let results = try context.fetch(request)
            self.data = results as! [NSManagedObject]
        }
        catch {
            print(error.localizedDescription)
        }
    }
    
    //Creates a new trip entity with values from class
    func write() {
        let entity = NSEntityDescription.insertNewObject(forEntityName: "Trip", into: context)
        entity.setValue(beginDate, forKey: "beginDate")
        entity.setValue(finishDate, forKey: "finishDate")
        entity.setValue(found as [NSString], forKey: "found")
        entity.setValue(id, forKey: "id")
        entity.setValue(image, forKey: "image")
        entity.setValue(ongoing, forKey: "ongoing")
        entity.setValue(title, forKey: "title")
        entity.setValue(color, forKey: "color")
        
        do {
            try context.save()
            self.data.append(entity)
        }
        catch {
            print(error.localizedDescription)
        }
    }
    
    
    func update() {
        
    }
    
    func delete(id: UUID) {
        read()
        
        for trip in data {
            if getValue(obj: trip).id == id {
                do {
                    let index = data.firstIndex(of: trip)!
                    data.remove(at: index)
                    
                    context.delete(trip)
                    try context.save()
                }
                catch {
                    print(error.localizedDescription)
                }
            }
        }
        
        read()
    }
    
    func getValue(obj: NSManagedObject) -> TripModel {
        return TripModel(beginDate: obj.value(forKey: "beginDate") as? Date ?? Date(), finishDate: obj.value(forKey: "finishDate") as? Date ?? Date(), found: obj.value(forKey: "found") as? [String] ?? [], id: obj.value(forKey: "id") as? UUID ?? UUID(), image: obj.value(forKey: "image") as? String ?? "", ongoing: obj.value(forKey: "ongoing") as? Bool ?? true, title: obj.value(forKey: "title") as? String ?? "", color: obj.value(forKey: "color") as? String ?? "")
    }
}

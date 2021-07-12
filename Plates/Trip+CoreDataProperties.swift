//
//  Trip+CoreDataProperties.swift
//  Plates
//
//  Created by Trevor Piltch on 6/28/21.
//
//

import Foundation
import CoreData


extension Trip {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Trip> {
        return NSFetchRequest<Trip>(entityName: "Trip")
    }

    @NSManaged public var beginDate: Date?
    @NSManaged public var finishDate: Date?
    @NSManaged public var found: [NSString]?
    @NSManaged public var id: UUID?
    @NSManaged public var image: String?
    @NSManaged public var ongoing: Bool
    @NSManaged public var title: String?
    @NSManaged public var color: String?

}

extension Trip: Identifiable {
    
}

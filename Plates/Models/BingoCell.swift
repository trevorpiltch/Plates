//
//  BingoCell.swift
//  Plates
//
//  Created by Trevor Piltch on 12/9/26.
//


import Foundation
import SwiftData
import SwiftUI

struct BingoCell: Codable, Hashable, Identifiable {
	let code: String
	/// The center square: the home state, or the state you're in for realistic trips.
	var isFree = false
	var foundAt: Date?

	var id: String { code }
	var isMarked: Bool { isFree || foundAt != nil }
	var state: USState? { USState.byCode[code] }
	var displayName: String { state?.name ?? code }
}
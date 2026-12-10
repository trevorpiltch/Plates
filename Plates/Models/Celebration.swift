//
//  Celebration.swift
//  Plates
//
//  Created by Trevor Piltch on 12/9/26.
//


import Foundation
import SwiftData
import SwiftUI

enum Celebration: Equatable, Identifiable {
	case bingo(lines: Int)
	case blackout

	var id: String {
		switch self {
		case .bingo(let n): "bingo-\(n)"
		case .blackout: "blackout"
		}
	}
}
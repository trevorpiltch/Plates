//
//  RoundedRectImageItem.swift
//  Plates
//
//  Created by Trevor Piltch on 12/6/26.
//

import Foundation
import SwiftUI

struct RoundedRectImageItem: View {
	var imageName: String
	var color: Color
	var size: CGFloat
	var fontSize: CGFloat = 20
	
	var body: some View {
		ZStack {
			RoundedRectangle(cornerSize: CGSize(width: 10, height: 10))
				.frame(width: size, height: size)
				.foregroundColor(color.opacity(0.4))
			
			Image(systemName: imageName)
				.fontWeight(.light)
				.symbolVariant(.fill)
				.foregroundColor(color)
				.font(.system(size: fontSize, weight: .regular, design: .default))
		}
	}
}

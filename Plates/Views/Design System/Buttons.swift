//
//  Buttons.swift
//  Plates
//
//  Created by Trevor Piltch on 12/6/26.
//

import Foundation
import SwiftUI

struct PrimaryButton: View {
	let title: String
	let action: () -> Void
	
	var body: some View {
		Button(action: action) {
			Text(title)
				.font(.headline)
				.frame(maxWidth: .infinity)
		}
		.buttonStyle(.borderedProminent)
		.controlSize(.large)
		.padding(.horizontal, 16)
		.padding(.bottom, 12)
	}
}

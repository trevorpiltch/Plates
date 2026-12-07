import SwiftUI

struct RowItem<Content: View>: View {
	var size: Size = .medium
	var icon: String
	var label: String
	var color: Color
	
	@ViewBuilder var trailing: Content
	
	private var fontsize: CGFloat = 44
	
	init(size: Size, icon: String, label: String, color: Color, @ViewBuilder trailing: () -> Content?) {
		self.size = size
		self.icon = icon
		self.label = label
		self.color = color
		self.trailing = trailing() ?? EmptyView() as! Content
		
		switch size {
		case .small: fontsize = 36
		case .medium: fontsize = 44
		}
	}
	
	var body: some View {
		HStack {
			RoundedRectImageItem(imageName: icon, color: color, size: fontsize)
				.shadow(color: color.opacity(0.1), radius: 10, x: 0, y: 5)
			
			Text(label)
			
			Spacer()
			
			trailing
		}
		.padding(.vertical, 4)
	}
}

extension RowItem {
	enum Size {
		case small
		case medium
	}
}

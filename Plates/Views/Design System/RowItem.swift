import SwiftUI

/// A settings-style row: tinted icon, label, and optional trailing content.
struct RowItem<Trailing: View>: View {
	enum Size {
		case small
		case medium

		var iconSize: CGFloat {
			switch self {
			case .small: 36
			case .medium: 44
			}
		}
	}

	let size: Size
	let icon: String
	let label: LocalizedStringKey
	let color: Color
	@ViewBuilder let trailing: Trailing

	init(size: Size = .medium, icon: String, label: LocalizedStringKey, color: Color, @ViewBuilder trailing: () -> Trailing) {
		self.size = size
		self.icon = icon
		self.label = label
		self.color = color
		self.trailing = trailing()
	}

	var body: some View {
		HStack {
			RoundedRectImageItem(imageName: icon, color: color, size: size.iconSize)
				.shadow(color: color.opacity(0.1), radius: 10, x: 0, y: 5)

			Text(label)

			Spacer()

			trailing
		}
		.padding(.vertical, 4)
	}
}

extension RowItem where Trailing == EmptyView {
	/// A row with nothing on the trailing side.
	init(size: Size = .medium, icon: String, label: LocalizedStringKey, color: Color) {
		self.init(size: size, icon: icon, label: label, color: color) { EmptyView() }
	}
}

/// The trailing chevron used on rows that navigate or present something.
struct ChevronIndicator: View {
	var systemImage = "chevron.right"

	var body: some View {
		Image(systemName: systemImage)
			.foregroundStyle(.secondary)
	}
}

#Preview {
	VStack {
		RowItem(size: .small, icon: "house", label: "Home State", color: .green) {
			ChevronIndicator()
		}
		RowItem(size: .small, icon: "circle", label: "Color", color: .blue)
	}
	.section()
	.padding()
}

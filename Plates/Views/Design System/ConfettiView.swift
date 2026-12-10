//
//  ConfettiView.swift
//  Plates
//

import SwiftUI
import UIKit

/// A one-shot burst of confetti fired from the bottom corners of its frame.
/// It never blocks touches, and calls `onFinished` once the confetti has fallen away.
///
/// Built on `CAEmitterLayer`, so Core Animation animates the pieces outside the main thread:
/// the burst starts on the next frame even while SwiftUI is busy updating the board.
struct ConfettiView: View {
	enum Intensity {
		case bingo
		case blackout

		/// Pieces per wave, split between both corners.
		var piecesPerWave: Int {
			switch self {
			case .bingo: 90
			case .blackout: 80
			}
		}

		/// Blackouts fire three waves; a bingo fires one.
		var waveDelays: [Duration] {
			switch self {
			case .bingo: [.zero]
			case .blackout: [.zero, .milliseconds(450), .milliseconds(900)]
			}
		}

		/// Long enough for the last wave to fall off screen.
		var duration: Duration {
			switch self {
			case .bingo: .seconds(3.8)
			case .blackout: .seconds(4.8)
			}
		}
	}

	let intensity: Intensity
	var onFinished: () -> Void = {}

	var body: some View {
		ConfettiEmitter(intensity: intensity)
			.allowsHitTesting(false)
			.accessibilityHidden(true)
			.task {
				try? await Task.sleep(for: intensity.duration)
				onFinished()
			}
	}
}

private struct ConfettiEmitter: UIViewRepresentable {
	let intensity: ConfettiView.Intensity

	func makeUIView(context: Context) -> ConfettiEmitterView {
		ConfettiEmitterView(intensity: intensity)
	}

	func updateUIView(_ view: ConfettiEmitterView, context: Context) {}
}

/// Hosts one emitter per corner and fires them once the view has a size.
private final class ConfettiEmitterView: UIView {
	private static let burstLength: Duration = .milliseconds(100)
	private static let colors: [UIColor] = [
		.systemRed, .systemOrange, .systemYellow, .systemGreen, .systemMint, .systemTeal,
		.systemBlue, .systemIndigo, .systemPurple, .systemPink, UIColor(Color.platesGreen),
	]

	private let intensity: ConfettiView.Intensity
	private var emitters: [(layer: CAEmitterLayer, fromLeading: Bool)] = []
	private var hasFired = false

	init(intensity: ConfettiView.Intensity) {
		self.intensity = intensity
		super.init(frame: .zero)
		isUserInteractionEnabled = false
		backgroundColor = .clear
	}

	@available(*, unavailable)
	required init?(coder: NSCoder) {
		fatalError("init(coder:) is not supported")
	}

	override func layoutSubviews() {
		super.layoutSubviews()
		for emitter in emitters {
			emitter.layer.emitterPosition = CGPoint(x: emitter.fromLeading ? 0 : bounds.width, y: bounds.height)
		}
		guard !hasFired, bounds.width > 0, bounds.height > 0 else { return }
		hasFired = true
		fire()
	}

	private func fire() {
		let scale = traitCollection.displayScale
		let perCornerRate = Float(intensity.piecesPerWave / 2) / Float(Self.burstLength / .seconds(1))

		for fromLeading in [true, false] {
			let emitter = CAEmitterLayer()
			emitter.emitterShape = .point
			emitter.emitterPosition = CGPoint(x: fromLeading ? 0 : bounds.width, y: bounds.height)
			emitter.renderMode = .unordered
			emitter.birthRate = 0
			emitter.emitterCells = Self.cells(fromLeading: fromLeading, totalRate: perCornerRate, scale: scale)
			layer.addSublayer(emitter)
			emitters.append((emitter, fromLeading))
		}

		Task { @MainActor [emitters, intensity] in
			var elapsed: Duration = .zero
			for delay in intensity.waveDelays {
				try? await Task.sleep(for: delay - elapsed)
				// A fresh beginTime keeps the emitter from back-filling particles it "missed".
				let now = CACurrentMediaTime()
				for emitter in emitters {
					emitter.layer.beginTime = now
					emitter.layer.birthRate = 1
				}
				try? await Task.sleep(for: Self.burstLength)
				for emitter in emitters { emitter.layer.birthRate = 0 }
				elapsed = delay + Self.burstLength
			}
		}
	}

	/// One cell per color and shape. Cells tint a white image, so two images cover every color.
	private static func cells(fromLeading: Bool, totalRate: Float, scale: CGFloat) -> [CAEmitterCell] {
		let shapes = [ConfettiShape.strip, .circle]
		let rate = totalRate / Float(colors.count * shapes.count)
		let inward = 0.32

		return colors.flatMap { color in
			shapes.map { shape in
				let cell = CAEmitterCell()
				cell.contents = shape.image
				cell.contentsScale = scale
				cell.color = color.cgColor
				cell.birthRate = rate
				cell.lifetime = 5
				// Straight up is -π/2; lean each corner toward the middle of the screen.
				cell.emissionLongitude = -.pi / 2 + (fromLeading ? inward : -inward)
				cell.emissionRange = 0.28
				cell.velocity = 1_250
				cell.velocityRange = 380
				cell.yAcceleration = 950
				cell.spin = 3
				cell.spinRange = 9
				cell.scale = 1
				cell.scaleRange = 0.35
				return cell
			}
		}
	}
}

/// White confetti shapes, drawn once and tinted per cell.
private enum ConfettiShape {
	case strip
	case circle

	var image: CGImage? {
		switch self {
		case .strip: Self.stripImage
		case .circle: Self.circleImage
		}
	}

	private static let stripImage = render(CGSize(width: 8, height: 14)) { UIBezierPath(rect: $0) }
	private static let circleImage = render(CGSize(width: 9, height: 9)) { UIBezierPath(ovalIn: $0) }

	private static func render(_ size: CGSize, path: (CGRect) -> UIBezierPath) -> CGImage? {
		UIGraphicsImageRenderer(size: size).image { _ in
			UIColor.white.setFill()
			path(CGRect(origin: .zero, size: size)).fill()
		}.cgImage
	}
}

#Preview("Bingo") {
	@Previewable @State var burst = UUID()

	ZStack {
		Button("Fire") { burst = UUID() }
		ConfettiView(intensity: .bingo)
			.id(burst)
			.ignoresSafeArea()
	}
}

#Preview("Blackout") {
	@Previewable @State var burst = UUID()

	ZStack {
		Button("Fire") { burst = UUID() }
		ConfettiView(intensity: .blackout)
			.id(burst)
			.ignoresSafeArea()
	}
}

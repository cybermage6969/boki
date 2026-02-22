import SwiftUI
import AppKit

/// onSelect callback passes Quartz coordinates (Y-down, origin at main screen top-left)
struct RegionSelectorView: View {

    let onSelect: (CGRect) -> Void   // parameter: Quartz global screen coordinates
    let onCancel: () -> Void

    // SwiftUI coordinates (only for drawing the selection rect)
    @State private var startPoint:   CGPoint = .zero
    @State private var currentPoint: CGPoint = .zero
    @State private var isDragging = false

    // Real screen coordinates (NSEvent.mouseLocation, Y-up)
    @State private var startScreenPoint:   CGPoint = .zero
    @State private var currentScreenPoint: CGPoint = .zero

    private var selectionRect: CGRect {
        CGRect(
            x: min(startPoint.x, currentPoint.x),
            y: min(startPoint.y, currentPoint.y),
            width:  abs(currentPoint.x - startPoint.x),
            height: abs(currentPoint.y - startPoint.y)
        )
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()

            if isDragging && selectionRect.width > 2 && selectionRect.height > 2 {
                Rectangle()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: selectionRect.width, height: selectionRect.height)
                    .position(x: selectionRect.midX, y: selectionRect.midY)

                Rectangle()
                    .stroke(Color.white, lineWidth: 1.5)
                    .frame(width: selectionRect.width, height: selectionRect.height)
                    .position(x: selectionRect.midX, y: selectionRect.midY)

                CornerMarkers(rect: selectionRect)

                Text("\(Int(selectionRect.width)) × \(Int(selectionRect.height))")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color.black.opacity(0.65))
                    .cornerRadius(4)
                    .position(x: selectionRect.midX,
                              y: max(selectionRect.minY - 18, 16))
            }

            if !isDragging {
                VStack(spacing: 6) {
                    Text("Drag to select translation region")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                    Text("ESC to cancel")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.black.opacity(0.55))
                .cornerRadius(10)
            }
        }
        .ignoresSafeArea()
        .gesture(
            DragGesture(minimumDistance: 2, coordinateSpace: .local)
                .onChanged { value in
                    if !isDragging {
                        startPoint       = value.startLocation
                        startScreenPoint = NSEvent.mouseLocation
                        isDragging       = true
                    }
                    currentPoint       = value.location
                    currentScreenPoint = NSEvent.mouseLocation
                }
                .onEnded { _ in
                    isDragging = false
                    let w = abs(currentScreenPoint.x - startScreenPoint.x)
                    let h = abs(currentScreenPoint.y - startScreenPoint.y)
                    guard w > 10, h > 10 else { onCancel(); return }

                    // NSEvent.mouseLocation is Cocoa coords: origin at main screen bottom-left, Y-up
                    // SCScreenshotManager / CGDisplayBounds use Quartz coords: origin at main screen top-left, Y-down
                    // Conversion: quartz_y = mainScreenHeight - cocoa_maxY
                    let mainHeight = NSScreen.main?.frame.height ?? 0

                    let nsMinX = min(startScreenPoint.x, currentScreenPoint.x)
                    let nsMaxY = max(startScreenPoint.y, currentScreenPoint.y)

                    let cgRect = CGRect(
                        x: nsMinX,
                        y: mainHeight - nsMaxY,
                        width:  w,
                        height: h
                    )
                    onSelect(cgRect)
                }
        )
        .onHover { hovering in
            if hovering { NSCursor.crosshair.push() } else { NSCursor.pop() }
        }
    }
}

// MARK: - Corner markers

private struct CornerMarkers: View {
    let rect: CGRect
    let len: CGFloat = 12
    let thickness: CGFloat = 2

    var body: some View {
        ZStack {
            corner(x: rect.minX, y: rect.minY, dx:  1, dy:  1)
            corner(x: rect.maxX, y: rect.minY, dx: -1, dy:  1)
            corner(x: rect.minX, y: rect.maxY, dx:  1, dy: -1)
            corner(x: rect.maxX, y: rect.maxY, dx: -1, dy: -1)
        }
    }

    private func corner(x: CGFloat, y: CGFloat, dx: CGFloat, dy: CGFloat) -> some View {
        Path { p in
            p.move(to:    CGPoint(x: x + dx * len, y: y))
            p.addLine(to: CGPoint(x: x,             y: y))
            p.addLine(to: CGPoint(x: x,             y: y + dy * len))
        }
        .stroke(Color.white, lineWidth: thickness)
    }
}

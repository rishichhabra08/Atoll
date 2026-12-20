/*
 * Atoll (DynamicIsland)
 * Copyright (C) 2024-2026 Atoll Contributors
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 */

import SwiftUI

/// A pill-shaped (capsule-like) clip shape used for the Dynamic Island mode
/// on external and non-notched displays. Uses `.continuous` rounded corners
/// for an Apple-style squircle appearance, inspired by DynamicNotchKit's
/// floating style.
struct DynamicIslandPillShape: Shape {
    var cornerRadius: CGFloat

    var animatableData: CGFloat {
        get { cornerRadius }
        set { cornerRadius = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let resolvedRadius = min(cornerRadius, min(rect.width, rect.height) / 2)
        return Path(roundedRect: rect, cornerRadius: resolvedRadius, style: .continuous)
    }
}

/// The closed camera cutout used on notched displays: a compact capsule joined
/// to a narrow stem that reaches the display edge. The shape is intentionally
/// separate from the content clip so expanded content can keep using the
/// regular notch/pill clipping rules.
struct DynamicIslandCameraCutoutShape: Shape {
    var pillWidth: CGFloat
    var pillHeight: CGFloat
    var topInset: CGFloat
    var stemWidth: CGFloat
    var cutoutHeight: CGFloat
    var showsStem: Bool = true

    func path(in rect: CGRect) -> Path {
        let height = min(max(pillHeight, 1), max(rect.height - topInset, 1))
        let width = min(max(pillWidth, height), rect.width)
        let x = rect.midX - width / 2
        let pill = CGRect(x: x, y: rect.minY + topInset, width: width, height: height)
        guard showsStem else {
            return Path(roundedRect: pill, cornerRadius: height / 2, style: .continuous)
        }

        let stem = min(max(stemWidth, 1), width)
        let stemBottom = min(rect.maxY, rect.minY + max(cutoutHeight, topInset + height))
        let stemRect = CGRect(
            x: rect.midX - stem / 2,
            y: pill.midY,
            width: stem,
            height: max(0, stemBottom - pill.midY)
        )

        var path = Path()
        path.addRoundedRect(in: pill, cornerSize: CGSize(width: height / 2, height: height / 2), style: .continuous)
        path.addRect(stemRect)
        return path
    }
}

#Preview {
    VStack(spacing: 20) {
        DynamicIslandPillShape(cornerRadius: 16)
            .fill(.black)
            .frame(width: 185, height: 32)

        DynamicIslandPillShape(cornerRadius: 24)
            .fill(.black)
            .frame(width: 640, height: 200)
    }
    .padding(20)
}

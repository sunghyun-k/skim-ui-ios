import Foundation
import SwiftUI

extension View {
    /// 화면 가장자리에서 시스템이 정한 여백만큼 띄운다. 고정 여백(`Space.gutter`) 대신 쓴다.
    ///
    /// 여백은 기기·방향에 따라 16 또는 20이고, 접힌 iPhone Duo 에서는 막대 쪽이 0, 반대쪽이 20처럼 좌우가 다르다.
    /// 고정 여백은 안전 영역에서 재므로 이런 기기에서 어긋난다. iOS·macOS 27.1 전에는 16 으로 띄운다.
    ///
    /// 가로 여백을 주면 받은 폭을 채우고 내용은 앞쪽(leading)에 놓는다.
    @ViewBuilder
    public func systemMargins(_ edges: Edge.Set = .horizontal) -> some View {
        if SystemMargin.isReadable, #available(iOS 27.1, macOS 27.1, *) {
            let vertical = edges.intersection(.vertical)
            if vertical.isEmpty {
                modifier(HorizontalSystemMargins(edges: edges))
            } else {
                modifier(HorizontalSystemMargins(edges: edges.intersection(.horizontal)))
                    .contentMargins(for: .container, edges: vertical)
            }
        } else {
            padding(edges, SystemMargin.fallback)
        }
    }

    /// 스크롤 뷰의 내용 여백을 시스템 여백으로 준다(가로 캐러셀). 스크롤은 화면 끝까지 닿고 내용만 띄운다.
    ///
    /// 좌우 여백이 다를 수 있어 앞·뒤를 따로 읽는다. 27.1 전에는 16.
    public func systemScrollMargins(_ edges: Edge.Set = .horizontal) -> some View {
        modifier(SystemScrollMargins(edges: edges))
    }

    /// 화면 전체를 쓰는 화면(영상·사진 뷰어처럼 막대를 숨긴 화면)의 컨테이너. 안의 막대가
    /// `systemMarginsAvoidingOcclusion()` 으로 가로 여백을 정할 수 있게, 가로 안전 영역을 무시하고 안전 영역·시스템 여백·
    /// 가리는 영역(`ReservedRegion` `.occlusion`: 카메라, Dynamic Island)을 막대에 알린다.
    ///
    /// iPhone Duo 커버 화면은 시스템 막대 쪽 84pt 가 통째로 안전 영역이라(상태 막대를 숨겨도 남는다) 안전 영역을 따르면
    /// 세로 폭 466pt 중 362pt 만 쓴다. 실제로 가리는 것은 모서리 카메라(84×82pt) 하나다.
    public func occlusionAwareLayout() -> some View {
        modifier(OcclusionAwareLayout())
    }

    /// `occlusionAwareLayout()` 안의 막대 하나에 가로 시스템 여백을 준다. 안전 영역 띠 안에 가리는 영역이 있는 변은 안전 영역
    /// 대신 이 막대와 세로로 겹치는 영역만 피하고(+8pt), 겹치지 않으면 화면 가장자리에서 반대쪽 변의 시스템 여백만큼 띄운다.
    /// 가리는 영역이 없는 변(가로 iPhone 의 둥근 모서리 쪽)은 안전 영역 + 시스템 여백. 컨테이너 밖에서는 `systemMargins()`.
    public func systemMarginsAvoidingOcclusion() -> some View {
        modifier(OcclusionAvoidingMargins())
    }
}

extension GeometryProxy {
    /// 화면을 가리는 영역(카메라, Dynamic Island). 이 뷰의 좌표이고 27.1 전에는 `nil`(알 수 없음).
    public var occlusionFrames: [CGRect]? {
        guard SystemMargin.canReadOcclusions, #available(iOS 27.1, macOS 27.1, *) else { return nil }
        return reservedRegions(kind: .occlusion, layoutDirectionBehavior: .fixed)
            .filter(\.isActive)
            .map(\.frame)
    }

    /// 이 뷰가 놓인 컨테이너의 가로 시스템 여백(안전 영역 안쪽에서 잰다). 27.1 전에는 16.
    public var systemMargins: EdgeInsets {
        if SystemMargin.isReadable, #available(iOS 27.1, macOS 27.1, *) {
            return contentMargins(for: .container, edges: .horizontal)
        }
        return EdgeInsets(
            top: 0,
            leading: SystemMargin.fallback,
            bottom: 0,
            trailing: SystemMargin.fallback,
        )
    }
}

enum SystemMargin {
    /// iOS·macOS 27.1 전, 시스템 여백을 읽을 수 없을 때.
    static let fallback: CGFloat = 16

    /// 시스템 여백 API(`contentMargins(for:edges:)`)를 이 기기에서 실제로 부를 수 있는지.
    ///
    /// SDK 는 27.1 부터 있다고 하지만, 일부 iOS 27.2.0 기기에는 심볼이 없어 `#available` 을 통과한 뒤
    /// 빈 주소를 불러 앱이 시작하자마자 죽었다(2026-11, MiniFolder 2.21.0 Crashlytics). 부르기 전에 심볼이 있는지 본다.
    ///
    /// macOS 는 읽지 않고 늘 16 으로 띄운다: 막대 없는 창(플레이어·사진·음악)과 시트에서 시스템 여백이 0 으로 와서
    /// 내용이 창 가장자리에 붙었다(2026-12, macOS 27.3).
    static let isReadable: Bool = {
        #if os(macOS)
            return false
        #else
            guard #available(iOS 27.1, macOS 27.1, *) else { return false }
            return hasSymbols(
                // View.contentMargins(for:edges:alignment:) 와 그 반환 타입(opaque type descriptor)
                "$s7SwiftUI4ViewPAAE14contentMargins3for5edges9alignmentQrAA18ContentMarginGuideV_AA4EdgeO3SetVAA9AlignmentVSgtF",
                "$s7SwiftUI4ViewPAAE14contentMargins3for5edges9alignmentQrAA18ContentMarginGuideV_AA4EdgeO3SetVAA9AlignmentVSgtFQOMQ",
                // GeometryProxy.contentMargins(for:edges:)
                "$s7SwiftUI13GeometryProxyVAAE14contentMargins3for5edgesAA10EdgeInsetsVAA18ContentMarginGuideV_AA0I0O3SetVtF",
            )
        #endif
    }()

    /// 가리는 영역 API(`GeometryProxy.reservedRegions`)를 부를 수 있는지. 같은 이유로 심볼을 본다.
    static let canReadOcclusions: Bool = {
        guard #available(iOS 27.1, macOS 27.1, *) else { return false }
        return hasSymbols(
            "$s7SwiftUI13GeometryProxyV15reservedRegions4kind7options23layoutDirectionBehaviorSayAA14ReservedRegionVGAI4KindV_AI12QueryOptionsVAA06LayoutjK0OtF",
        )
    }()

    private static func hasSymbols(_ names: String...) -> Bool {
        let handle = UnsafeMutableRawPointer(bitPattern: -2) // RTLD_DEFAULT
        return names.allSatisfy { dlsym(handle, $0) != nil }
    }
}

/// 가로 시스템 여백.
///
/// 시스템의 `contentMargins(for: .container)` 는 크기를 잴 때 여백을 0 으로, 놓을 때 실제 값으로 친다. 그래서 여백만큼
/// 좁아져 줄이 바뀌는 글은 한 줄 모자란 높이로 계산되어 아래 내용과 겹쳤다(2026-12, iPhone Duo). 여백을 읽어 두고
/// 두 단계 모두 같은 값을 쓴다.
private struct HorizontalSystemMargins: ViewModifier {
    let edges: Edge.Set
    @State private var margins: EdgeInsets?

    func body(content: Content) -> some View {
        let known = margins ?? EdgeInsets(
            top: 0,
            leading: edges.contains(.leading) ? SystemMargin.fallback : 0,
            bottom: 0,
            trailing: edges.contains(.trailing) ? SystemMargin.fallback : 0,
        )
        MarginLayout(leading: known.leading, trailing: known.trailing) {
            // 단일 뷰로 묶는다. 여러 뷰를 돌려주는 내용이어도 배치 대상은 하나다.
            VStack(alignment: .leading, spacing: 0) { content }
            Color.clear
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                .onGeometryChange(for: EdgeInsets.self) { proxy in
                    let all = proxy.systemMargins
                    return EdgeInsets(
                        top: 0,
                        leading: edges.contains(.leading) ? all.leading : 0,
                        bottom: 0,
                        trailing: edges.contains(.trailing) ? all.trailing : 0,
                    )
                } action: { value in
                    if margins == nil {
                        // 처음 읽은 값으로 옮겨 가는 움직임은 보이지 않게 한다.
                        var transaction = Transaction()
                        transaction.disablesAnimations = true
                        withTransaction(transaction) { margins = value }
                    } else {
                        margins = value
                    }
                }
        }
    }
}

/// 첫 뷰를 여백만큼 안으로 놓고, 둘째 뷰(여백을 재는 빈 판)는 받은 폭 그대로 놓는다. 재는 판의 폭이 내용이나 여백에
/// 따라 바뀌지 않아 되먹임이 생기지 않는다.
private struct MarginLayout: Layout {
    let leading: CGFloat
    let trailing: CGFloat

    private func inner(_ proposal: ProposedViewSize) -> ProposedViewSize {
        ProposedViewSize(
            width: proposal.width.map { max(0, $0 - leading - trailing) },
            height: proposal.height,
        )
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let size = subviews[0].sizeThatFits(inner(proposal))
        if let width = proposal.width, width.isFinite {
            return CGSize(width: width, height: size.height)
        }
        return CGSize(width: size.width + leading + trailing, height: size.height)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache _: inout (),
    ) {
        let full = ProposedViewSize(width: bounds.width, height: proposal.height)
        subviews[0].place(
            at: CGPoint(x: bounds.minX + leading, y: bounds.minY),
            proposal: inner(full),
        )
        subviews[1].place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    }

    func spacing(subviews: Subviews, cache _: inout ()) -> ViewSpacing {
        subviews[0].spacing
    }
}

private struct SystemScrollMargins: ViewModifier {
    let edges: Edge.Set
    @State private var margins = EdgeInsets(
        top: SystemMargin.fallback,
        leading: SystemMargin.fallback,
        bottom: SystemMargin.fallback,
        trailing: SystemMargin.fallback,
    )

    func body(content: Content) -> some View {
        Group {
            if SystemMargin.isReadable, #available(iOS 27.1, macOS 27.1, *) {
                content.onGeometryChange(for: EdgeInsets.self) { proxy in
                    proxy.contentMargins(for: .container, edges: edges)
                } action: { margins = $0 }
            } else {
                content
            }
        }
        .contentMargins(.top, edges.contains(.top) ? margins.top : 0, for: .scrollContent)
        .contentMargins(
            .leading,
            edges.contains(.leading) ? margins.leading : 0,
            for: .scrollContent,
        )
        .contentMargins(.bottom, edges.contains(.bottom) ? margins.bottom : 0, for: .scrollContent)
        .contentMargins(
            .trailing,
            edges.contains(.trailing) ? margins.trailing : 0,
            for: .scrollContent,
        )
    }
}

// MARK: 가리는 영역을 피하는 여백

/// `occlusionAwareLayout()` 이 막대에 알리는 값. 좌우는 화면 기준(왼쪽·오른쪽)이다: 가리는 영역은 기기에 붙어 있어
/// 오른쪽에서 왼쪽으로 쓰는 언어에서도 뒤집히지 않는다.
struct OcclusionLayout: Equatable {
    var safeLeft: CGFloat = 0
    var safeRight: CGFloat = 0
    var marginLeft: CGFloat = SystemMargin.fallback
    var marginRight: CGFloat = SystemMargin.fallback
    /// 창 좌표.
    var occlusions: [CGRect] = []
}

extension EnvironmentValues {
    @Entry var occlusionLayout: OcclusionLayout?
}

private struct OcclusionAwareLayout: ViewModifier {
    @State private var layout = OcclusionLayout()
    @Environment(\.layoutDirection) private var layoutDirection

    func body(content: Content) -> some View {
        // 재는 뷰(`Color.clear`)는 안전 영역 안에 두고 내용은 그 위에 얹는다. 내용을 감싸서 재면 안 된다: 막대가 화면보다
        // 넓어지는 순간(iPhone Duo 커버 화면에서 전체 화면이 내려가 카메라 영역이 빠질 때) 감싼 뷰가 같이 넓어지고, 그러면
        // 안전 영역이 줄어 막대 폭이 또 바뀐다. 이 되먹임이 소수점 끝자리에서 오가며 끝나지 않아 앱이 멈췄다(2026-12).
        Color.clear
            .allowsHitTesting(false)
            .onGeometryChange(for: [CGFloat].self) { proxy in
                let safe = proxy.safeAreaInsets
                let margins = proxy.systemMargins
                return [safe.leading, safe.trailing, margins.leading, margins.trailing]
            } action: { values in
                let rtl = layoutDirection == .rightToLeft
                layout.safeLeft = rtl ? values[1] : values[0]
                layout.safeRight = rtl ? values[0] : values[1]
                layout.marginLeft = rtl ? values[3] : values[2]
                layout.marginRight = rtl ? values[2] : values[3]
            }
            .background {
                // `ignoresSafeArea` 뒤의 `onGeometryChange` 는 넓어지기 전 크기·영역을 받아, 읽는 뷰를 따로 넓힌다.
                GeometryReader { proxy in
                    Color.clear.onChange(of: Self.occlusions(proxy), initial: true) { _, frames in
                        layout.occlusions = frames
                    }
                }
                .ignoresSafeArea()
            }
            .overlay {
                content
                    .environment(\.occlusionLayout, layout)
                    .ignoresSafeArea(edges: .horizontal)
            }
    }

    private static func occlusions(_ proxy: GeometryProxy) -> [CGRect] {
        let origin = proxy.frame(in: .global).origin
        return (proxy.occlusionFrames ?? []).map { $0.offsetBy(dx: origin.x, dy: origin.y) }
    }
}

private struct OcclusionAvoidingMargins: ViewModifier {
    @Environment(\.occlusionLayout) private var layout
    @Environment(\.layoutDirection) private var layoutDirection
    @State private var frame: CGRect = .zero

    private static let gap: CGFloat = 8

    func body(content: Content) -> some View {
        if let layout {
            let left = inset(layout, left: true)
            let right = inset(layout, left: false)
            let rtl = layoutDirection == .rightToLeft
            content
                .padding(.leading, rtl ? right : left)
                .padding(.trailing, rtl ? left : right)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame = $0 }
        } else {
            content.systemMargins()
        }
    }

    private func inset(_ layout: OcclusionLayout, left: Bool) -> CGFloat {
        let safe = left ? layout.safeLeft : layout.safeRight
        let margin = left ? layout.marginLeft : layout.marginRight
        // 시스템 막대가 서는 변은 막대·상태 표시를 숨겨 안전 영역이 0 이어도 시스템 여백이 0 으로 온다(펼친 iPhone Duo).
        // 내용이 화면 끝에 붙지 않게 반대쪽 변의 여백을 쓴다.
        if safe == 0, margin == 0 { return max(layout.marginLeft, layout.marginRight) }
        guard safe > 0, frame.width > 0 else { return safe + margin }
        // 그 변의 안전 영역 띠 안에 있는 가리는 영역.
        let strip = left
            ? CGRect(
                x: frame.minX,
                y: -.greatestFiniteMagnitude / 2,
                width: safe,
                height: .greatestFiniteMagnitude,
            )
            : CGRect(
                x: frame.maxX - safe,
                y: -.greatestFiniteMagnitude / 2,
                width: safe,
                height: .greatestFiniteMagnitude,
            )
        let regions = layout.occlusions.filter { $0.intersects(strip) }
        guard !regions.isEmpty else { return safe + margin }
        // 이 변의 시스템 여백은 시스템 막대 쪽이라 0 으로 온다. 가장자리에서는 반대쪽 변의 시스템 여백만큼 띄운다.
        let edgeMargin = max(layout.marginLeft, layout.marginRight)
        let clearance = regions
            .filter { $0.minY < frame.maxY && $0.maxY > frame.minY }
            .map { left ? $0.maxX - frame.minX : frame.maxX - $0.minX }
            .max() ?? 0
        return max(edgeMargin, clearance > 0 ? clearance + Self.gap : 0)
    }
}

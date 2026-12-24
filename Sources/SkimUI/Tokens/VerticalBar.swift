import SwiftUI

/// 시스템이 세로 막대를 두는 자리(iPhone Duo 를 접고 세로로, 펼치고 가로로 들었을 때의 오른쪽).
///
/// 내비게이션·탭 막대는 시스템이 스스로 이리로 옮긴다. 막대를 직접 그리는 화면(사진·영상 위 조작부)이 같은 자리에 맞출 때 쓴다.
public struct VerticalBarArea: Equatable, Sendable {
    /// 앞쪽(왼쪽에서 오른쪽으로 쓰는 언어의 왼쪽)인지 뒤쪽인지.
    public var edge: HorizontalEdge
    /// 막대를 놓을 수 있는 영역(창 좌표). 카메라와, 보이고 있으면 상태 표시를 뺀 자리다.
    public var frame: CGRect
}

extension View {
    /// 이 화면에서 세로 막대를 둘 자리. 두지 않는 기기·방향이거나 27.1 전이면 `nil`.
    ///
    /// 화면을 다 채우는 뷰에 붙인다. 막대가 실제로 떠 있는지와는 상관없이 자리를 알려 준다.
    @ViewBuilder
    public func onVerticalBarAreaChange(_ action: @escaping (VerticalBarArea?) -> Void) -> some View {
        #if os(iOS)
            if #available(iOS 27.1, *) {
                background { VerticalBarReader(action: action).ignoresSafeArea() }
            } else {
                self
            }
        #else
            self
        #endif
    }
}

#if os(iOS)
    @available(iOS 27.1, *)
    private struct VerticalBarReader: UIViewRepresentable {
        let action: (VerticalBarArea?) -> Void

        func makeUIView(context _: Context) -> ReaderView {
            let view = ReaderView()
            view.action = action
            return view
        }

        func updateUIView(_ view: ReaderView, context _: Context) { view.action = action }

        final class ReaderView: UIView {
            var action: ((VerticalBarArea?) -> Void)?
            private var guides: [UIVerticalBarEdge: UILayoutGuide] = [:]
            private var reported: VerticalBarArea??

            override init(frame: CGRect) {
                super.init(frame: frame)
                isUserInteractionEnabled = false
                registerForTraitChanges(UITraitCollection.systemTraitsAffectingVerticalBarEdge) { (view: ReaderView, _) in view.setNeedsLayout() }
            }

            @available(*, unavailable)
            required init?(coder _: NSCoder) { fatalError("init(coder:) is not supported") }

            override func safeAreaInsetsDidChange() {
                super.safeAreaInsetsDidChange()
                setNeedsLayout()
            }

            override func layoutSubviews() {
                super.layoutSubviews()
                let area = area
                guard window != nil, reported != .some(area) else { return }
                reported = .some(area)
                // 배치 도중에 상태를 바꾸지 않는다.
                DispatchQueue.main.async { [weak self] in self?.action?(area) }
            }

            private var area: VerticalBarArea? {
                let edge = traitCollection.verticalBarEdge
                guard edge != .unspecified else { return nil }
                let guide = guides[edge] ?? layoutGuide(for: region(edge))
                guides[edge] = guide
                let frame = convert(guide.layoutFrame, to: nil)
                guard frame.width > 0, frame.height > 0 else { return nil }
                return VerticalBarArea(edge: edge == .leading ? .leading : .trailing, frame: frame)
            }

            private func region(_ edge: UIVerticalBarEdge) -> UIView.LayoutRegion {
                let side: NSDirectionalRectEdge = edge == .leading ? .leading : .trailing
                if #available(iOS 27.2, *) { return .bar(onEdge: side) }
                return .bar(onEdge: side, extent: 84)
            }
        }
    }
#endif

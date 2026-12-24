import SwiftUI

/// 앱마다 바꾸는 테마색 한 벌. 회색 면·글자·상태 색은 모든 앱이 같고, 이것만 다르다.
/// 앱·익스텐션 진입점에서 화면을 그리기 전에 한 번 정한다: `AccentTheme.current = .init(...)`.
public nonisolated struct AccentTheme: Sendable {
    /// 채움 (`Palette.theme`) — 주 버튼·토글·게이지·체크박스.
    public var fill: Color
    /// 선·글자 (`Palette.themeLine`) — 흰 바탕에서도 3:1 이상.
    public var line: Color
    /// `fill` 위 글자 (`Palette.onTheme`).
    public var onFill: Color
    /// 켜진 스위치의 홈 (`switchTint()`). 시스템 손잡이가 흰색이라, 다크 `fill`이 흰색에 가까운 테마는 따로 준다. 기본은 `fill`.
    public var switchOn: Color
    /// `fill` 위에 놓이는 슬라이더 손잡이. 기본은 흰색 (`Palette.knob`).
    public var knob: Color

    public init(
        fill: Color,
        line: Color,
        onFill: Color,
        switchOn: Color? = nil,
        knob: Color = Palette.knob,
    ) {
        self.fill = fill
        self.line = line
        self.onFill = onFill
        self.switchOn = switchOn ?? fill
        self.knob = knob
    }

    /// 형광 라임 (기본). Display P3 — sRGB 라임은 어두워지면 올리브로 탁해져서, sRGB 밖 채도로 형광빛을 낸다.
    /// 밝은 색이라 위 글자는 검정. 라이트는 L .80에서 채도를 끝까지 올렸다.
    public static let lime = AccentTheme(
        fill: Color(light: 0x93D609, dark: 0xA9F413, p3: true),
        line: Color(light: 0x5EA800, dark: 0xA9F413, p3: true),
        onFill: Color(light: 0x000000, dark: 0x000000),
    )

    /// iOS 시스템 파랑. 위 글자는 흰색.
    public static let blue = AccentTheme(
        fill: Color(light: 0x007AFF, dark: 0x0A84FF),
        line: Color(light: 0x007AFF, dark: 0x0A84FF),
        onFill: Color(light: 0xFFFFFF, dark: 0xFFFFFF),
    )

    /// 무채색 (라이트 검정, 다크 흰색). 사진·영상처럼 내용의 색이 많은 앱에서 컨트롤이 색을 다투지 않게 한다.
    /// 다크에서는 채움이 흰색이라 흰 손잡이가 묻힌다 — 스위치는 초록, 슬라이더 손잡이는 `onFill`과 같은 색.
    public static let ink = AccentTheme(
        fill: Palette.ink1,
        line: Palette.ink1,
        onFill: Palette.onInk,
        switchOn: Palette.green,
        knob: Palette.onInk,
    )

    /// 지금 테마. 진입점에서 한 번 정하고 바꾸지 않는다 (렌더 스레드에서 읽는다).
    public nonisolated(unsafe) static var current: AccentTheme = .lime
}

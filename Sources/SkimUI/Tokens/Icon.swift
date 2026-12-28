import SwiftUI
#if os(macOS)
import AppKit
#endif

/// 직접 그린 아이콘 (24pt 격자 SVG, 템플릿 렌더링). SF Symbols 대신 쓴다 — 굵은 채움 도형, 둥근 모서리.
/// 원본은 `Tools/icons.py`. 앱 고유 아이콘은 앱 에셋에 같은 규칙으로 그려 `extension Icon`에 더한다:
/// `static let sim = Icon("sim", bundle: .module)`.
///
/// SF Symbols 로 통일하는 앱은 `Icon(systemName:)` 을 같은 자리에 넘기고, 컴포넌트 안의 기호는 `IconTheme.current` 로 바꾼다.
public struct Icon: Hashable, @unchecked Sendable {
    public let name: String
    public let bundle: Bundle
    /// `name` 이 SF Symbol 이름인지.
    public let isSystem: Bool

    public init(_ name: String, bundle: Bundle) {
        self.name = name
        self.bundle = bundle
        self.isSystem = false
    }

    /// SF Symbol. `IconView`·`Banner`·`EmptyState`·`ToastValue` 처럼 `Icon` 을 받는 곳에 그대로 넘긴다.
    public init(systemName: String) {
        self.name = systemName
        self.bundle = .main
        self.isSystem = true
    }

    /// `size` 칸에 놓이는 SF Symbol 의 글꼴. 심볼은 글자 크기보다 넓게 그려져, 직접 그린 아이콘(칸의 5/6)과 같아 보이게 줄인다.
    /// 작은 심볼은 획이 가늘어 보여 조금 굵게 한다.
    public static func symbolFont(size: CGFloat) -> Font {
        .system(size: size * 0.72, weight: size < 20 ? .semibold : .medium)
    }

    /// 시스템이 그리는 자리(탭·툴바·메뉴)에 놓이는 크기.
    static var naturalSize: CGFloat {
        #if os(macOS)
        18
        #else
        24
        #endif
    }

    public var image: Image {
        if isSystem { return Image(systemName: name) }
        #if os(macOS)
        // Mac 의 메뉴와 툴바는 그림을 제 크기 그대로 놓는다. 24pt 는 글자보다 커서 줄여 준다.
        if let icon = bundle.image(forResource: name)?.copy() as? NSImage {
            icon.size = CGSize(width: Self.naturalSize, height: Self.naturalSize)
            icon.isTemplate = true
            return Image(nsImage: icon)
        }
        #endif
        return Image(name, bundle: bundle)
    }
}

extension Icon {
    public static let app = Icon("app", bundle: .module)
    public static let apps = Icon("apps", bundle: .module)
    public static let arrowRight = Icon("arrow.right", bundle: .module)
    public static let arrowUpRight = Icon("arrow.up.right", bundle: .module)
    public static let bell = Icon("bell", bundle: .module)
    public static let bolt = Icon("bolt", bundle: .module)
    public static let calendar = Icon("calendar", bundle: .module)
    public static let chart = Icon("chart", bundle: .module)
    public static let check = Icon("check", bundle: .module)
    public static let checklist = Icon("checklist", bundle: .module)
    public static let chevronDown = Icon("chevron.down", bundle: .module)
    public static let chevronLeft = Icon("chevron.left", bundle: .module)
    public static let chevronRight = Icon("chevron.right", bundle: .module)
    public static let clock = Icon("clock", bundle: .module)
    public static let close = Icon("close", bundle: .module)
    public static let copy = Icon("copy", bundle: .module)
    public static let crown = Icon("crown", bundle: .module)
    public static let doc = Icon("doc", bundle: .module)
    public static let download = Icon("download", bundle: .module)
    public static let envelope = Icon("envelope", bundle: .module)
    public static let exclamation = Icon("exclamation", bundle: .module)
    public static let eye = Icon("eye", bundle: .module)
    public static let folder = Icon("folder", bundle: .module)
    public static let folderPlus = Icon("folder.plus", bundle: .module)
    public static let gear = Icon("gear", bundle: .module)
    public static let globe = Icon("globe", bundle: .module)
    public static let hand = Icon("hand", bundle: .module)
    public static let house = Icon("house", bundle: .module)
    public static let infinity = Icon("infinity", bundle: .module)
    public static let info = Icon("info", bundle: .module)
    public static let link = Icon("link", bundle: .module)
    public static let lock = Icon("lock", bundle: .module)
    public static let minus = Icon("minus", bundle: .module)
    public static let moon = Icon("moon", bundle: .module)
    public static let more = Icon("more", bundle: .module)
    public static let pencil = Icon("pencil", bundle: .module)
    public static let photo = Icon("photo", bundle: .module)
    public static let play = Icon("play", bundle: .module)
    public static let plus = Icon("plus", bundle: .module)
    public static let question = Icon("question", bundle: .module)
    public static let refresh = Icon("refresh", bundle: .module)
    public static let search = Icon("search", bundle: .module)
    public static let share = Icon("share", bundle: .module)
    public static let sliders = Icon("sliders", bundle: .module)
    public static let sort = Icon("sort", bundle: .module)
    public static let sparkle = Icon("sparkle", bundle: .module)
    public static let star = Icon("star", bundle: .module)
    public static let stop = Icon("stop", bundle: .module)
    public static let swap = Icon("swap", bundle: .module)
    public static let tap = Icon("tap", bundle: .module)
    public static let trash = Icon("trash", bundle: .module)
    public static let warning = Icon("warning", bundle: .module)
    public static let widget = Icon("widget", bundle: .module)

    /// SkimUI가 가진 아이콘 전부 (갤러리용).
    public static let builtIn: [Icon] = [
        .app,
        .apps,
        .arrowRight,
        .arrowUpRight,
        .bell,
        .bolt,
        .calendar,
        .chart,
        .check,
        .checklist,
        .chevronDown,
        .chevronLeft,
        .chevronRight,
        .clock,
        .close,
        .copy,
        .crown,
        .doc,
        .download,
        .envelope,
        .exclamation,
        .eye,
        .folder,
        .folderPlus,
        .gear,
        .globe,
        .hand,
        .house,
        .infinity,
        .info,
        .link,
        .lock,
        .minus,
        .moon,
        .more,
        .pencil,
        .photo,
        .play,
        .plus,
        .question,
        .refresh,
        .search,
        .share,
        .sliders,
        .sort,
        .sparkle,
        .star,
        .stop,
        .swap,
        .tap,
        .trash,
        .warning,
        .widget,
    ]
}

extension Label where Title == Text, Icon == Image {
    /// `Label("알림", icon: .bell)` — 탭 바·메뉴·툴바에서 시스템 모양 그대로 쓰인다.
    @_disfavoredOverload
    public init(_ title: String, icon: SkimUI.Icon) {
        self.init { Text(title) } icon: { icon.image }
    }

    @_disfavoredOverload
    public init(_ title: LocalizedStringResource, icon: SkimUI.Icon) {
        self.init { Text(title) } icon: { icon.image }
    }
}

extension Label where Title == Text, Icon == Image {
    /// 글자 리터럴은 `LocalizedStringKey` 로 받는다(시스템 `Label(_:systemImage:)` 와 같은 쓰임).
    public init(_ title: LocalizedStringKey, icon: SkimUI.Icon) {
        self.init { Text(title) } icon: { icon.image }
    }
}

extension Button where Label == SwiftUI.Label<Text, Image> {
    /// `Button("닫기", icon: .close) { … }`. 시스템 `Button(_:systemImage:)` 자리에 쓴다.
    /// 화면 안에서 크기를 정하려면 `.labelStyle(.icon(20))`.
    @MainActor
    public init(_ title: LocalizedStringKey, icon: Icon, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.init(role: role, action: { action() }) { SwiftUI.Label(title, icon: icon) }
    }

    @MainActor
    @_disfavoredOverload
    public init(_ title: some StringProtocol, icon: Icon, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.init(role: role, action: { action() }) { SwiftUI.Label(String(title), icon: icon) }
    }
}

extension Menu where Label == SwiftUI.Label<Text, Image> {
    public init(_ title: LocalizedStringKey, icon: Icon, @ViewBuilder content: () -> Content) {
        self.init(content: content) { SwiftUI.Label(title, icon: icon) }
    }
}

extension Tab where Value: Hashable, Content: View, Label == SwiftUI.Label<Text, Image> {
    public init(_ title: LocalizedStringKey, icon: Icon, value: Value, @ViewBuilder content: () -> Content) {
        self.init(value: value, content: content) { SwiftUI.Label(title, icon: icon) }
    }
}

extension Toggle where Label == SwiftUI.Label<Text, Image> {
    public init(_ title: LocalizedStringKey, icon: Icon, isOn: Binding<Bool>) {
        self.init(isOn: isOn) { SwiftUI.Label(title, icon: icon) }
    }
}

/// 24pt 격자 아이콘을 원하는 크기로 줄여 그리는 라벨. 이름은 감추거나(기본) 옆에 둔다. 감춰도 VoiceOver 는 읽는다.
public struct IconLabelStyle: LabelStyle {
    let size: CGFloat
    let showsTitle: Bool

    public func makeBody(configuration: Configuration) -> some View {
        // 글꼴은 SF Symbol 에만 듣는다.
        let icon = configuration.icon
            .font(SkimUI.Icon.symbolFont(size: SkimUI.Icon.naturalSize))
            .scaleEffect(size / SkimUI.Icon.naturalSize)
            .frame(width: size, height: size)
        if showsTitle {
            HStack(spacing: Space.s) {
                icon.accessibilityHidden(true)
                configuration.title
            }
        } else {
            icon.accessibilityRepresentation { configuration.title }
        }
    }
}

extension LabelStyle where Self == IconLabelStyle {
    /// 아이콘만. 시스템이 그리는 자리(탭·툴바·메뉴)에는 쓰지 않는다.
    public static func icon(_ size: CGFloat) -> IconLabelStyle { IconLabelStyle(size: size, showsTitle: false) }
    public static func iconAndTitle(_ size: CGFloat) -> IconLabelStyle { IconLabelStyle(size: size, showsTitle: true) }
}

/// 아이콘 한 개를 글자 크기에 맞춰 그린다.
public struct IconView: View {
    let icon: Icon
    let size: CGFloat

    public init(_ icon: Icon, size: CGFloat = 18) {
        self.icon = icon
        self.size = size
    }

    public var body: some View {
        Group {
            if icon.isSystem {
                // 심볼마다 폭이 달라 늘려 채우지 않고 글꼴 크기로 그린다. 칸은 같아서 줄이 맞고, 넓은 심볼은 칸 밖으로 조금 나간다.
                icon.image.font(Icon.symbolFont(size: size))
            } else {
                icon.image
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

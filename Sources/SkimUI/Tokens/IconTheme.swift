/// 컴포넌트가 스스로 그리는 기호 한 벌(펼침 화살표, 체크, 닫기, 토스트 배지 등). 부르는 쪽이 넘기는 아이콘과는 상관없다.
/// 기본은 직접 그린 아이콘이고, SF Symbols 로 통일하는 앱은 진입점에서 한 번 바꾼다: `IconTheme.current = .system`.
public nonisolated struct IconTheme: Sendable {
    /// 다른 화면으로 넘어가는 행의 › (`Disclosure`).
    public var disclosure: Icon
    /// 제자리에서 펼치는 행의 ⌄ (`ExpandableRow`).
    public var expand: Icon
    /// 고른 것 (`CheckBox`, 고르는 행, 성공 토스트).
    public var check: Icon
    /// 닫기 (`Banner`, 토스트) 와 실패 토스트.
    public var close: Icon
    /// 더 보이기 (`RevealButton`).
    public var add: Icon
    /// 기본 토스트.
    public var notice: Icon
    /// 주의 토스트.
    public var warning: Icon

    public init(
        disclosure: Icon = .chevronRight,
        expand: Icon = .chevronDown,
        check: Icon = .check,
        close: Icon = .close,
        add: Icon = .plus,
        notice: Icon = .bell,
        warning: Icon = .exclamation,
    ) {
        self.disclosure = disclosure
        self.expand = expand
        self.check = check
        self.close = close
        self.add = add
        self.notice = notice
        self.warning = warning
    }

    /// 직접 그린 아이콘 (기본).
    public static let drawn = IconTheme()

    /// SF Symbols. `disclosure` 는 오른쪽에서 왼쪽으로 쓰는 언어에서 방향을 따른다.
    public static let system = IconTheme(
        disclosure: Icon(systemName: "chevron.forward"),
        expand: Icon(systemName: "chevron.down"),
        check: Icon(systemName: "checkmark"),
        close: Icon(systemName: "xmark"),
        add: Icon(systemName: "plus"),
        notice: Icon(systemName: "bell.fill"),
        warning: Icon(systemName: "exclamationmark"),
    )

    /// 지금 쓰는 기호. 진입점에서 한 번 정하고 바꾸지 않는다.
    public nonisolated(unsafe) static var current: IconTheme = .drawn
}

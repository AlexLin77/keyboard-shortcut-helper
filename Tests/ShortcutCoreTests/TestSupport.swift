import ShortcutCore

func makeTip(_ id: String, keys: [String] = ["command", "k"], check: Check = .key) -> Tip {
    Tip(id: id, app: "Test", keys: keys, title: id, detail: id, check: check)
}

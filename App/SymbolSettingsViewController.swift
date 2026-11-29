import UIKit

final class SymbolSettingsViewController: UITableViewController {
    private var feedback = SymbolSettingsStore.shared.loadFeedback()
    private var visibility = SymbolSettingsStore.shared.load()
    private var shareAvailable = SymbolSettingsStore.shared.canShare
    private let families = ["chinese", "historical", "extipa"]
    private var titles: [String] { ["中国通用音标".localized, "旧版 IPA".localized, "extIPA"] }
    private var examples: [String] { ["ɿ ʅ ʮ ʯ · ᴀ ᴇ", "历史与非标准形式".localized, "言语障碍等扩展音标".localized] }

    init() { super.init(style: .insetGrouped) }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "ipa+键盘".localized
        navigationItem.largeTitleDisplayMode = .never
        let keyboard = UIBarButtonItem(image: UIImage(systemName: "keyboard"), style: .plain, target: self, action: #selector(showKeyboard))
        keyboard.accessibilityLabel = "音标输入框".localized
        keyboard.accessibilityIdentifier = "openKeyboardDemo"
        navigationItem.rightBarButtonItem = keyboard
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 64
        tableView.sectionHeaderTopPadding = 12
        tableView.cellLayoutMarginsFollowReadableWidth = true
        tableView.accessibilityIdentifier = "symbolSettings"
    }
    // Keep related choices together; technical signing details do not belong on the home screen.
    private var informationSection: Int { shareAvailable ? 4 : 5 }
    private func settingsPath(_ path: IndexPath) -> IndexPath {
        if path.section == informationSection { return IndexPath(row: path.row, section: 9) }
        switch path.section {
        case 0: return IndexPath(row: max(0, path.row - 1), section: path.row == 0 ? 0 : 1)
        case 1: return IndexPath(row: 0, section: [4, 5, 7, 8][path.row])
        case 2: return IndexPath(row: path.row, section: 6)
        case 3: return IndexPath(row: path.row, section: 2)
        default: return IndexPath(row: 0, section: 3)
        }
    }
    override func numberOfSections(in tableView: UITableView) -> Int { informationSection + 1 }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        section == informationSection ? 3 : [4, 4, 3, 2, 1][section]
    }
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard section != informationSection else { return nil }
        return ["符号".localized, "偏好与参考".localized, "符号面板内容".localized, "输入反馈".localized, "设置同步".localized][section]
    }
    override func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        switch section {
        case 2: return "仅控制附加符号页面。".localized
        case 3: return "按键声音需在系统设置中允许完全访问。".localized
        default: return nil
        }
    }
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let indexPath = settingsPath(indexPath)
        let cell = indexPath.section == 4 ? SymbolReferenceCell(style: .subtitle, reuseIdentifier: nil) : UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        cell.textLabel?.font = .preferredFont(forTextStyle: .body)
        cell.detailTextLabel?.font = .preferredFont(forTextStyle: .footnote)
        cell.detailTextLabel?.textColor = .secondaryLabel
        cell.textLabel?.adjustsFontForContentSizeCategory = true
        cell.detailTextLabel?.adjustsFontForContentSizeCategory = true
        cell.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 14, leading: 18, bottom: 14, trailing: 18)
        cell.selectionStyle = .none
        cell.imageView?.tintColor = .secondaryLabel
        cell.textLabel?.numberOfLines = 0
        cell.detailTextLabel?.numberOfLines = 0
        if indexPath.section == 9 {
            let page = AppInformationPage.settingsPages[indexPath.row]
            cell.textLabel?.text = page.title
            cell.imageView?.image = UIImage(systemName: page.icon)
            cell.accessibilityIdentifier = "open_" + page.rawValue
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
        } else if indexPath.section == 8 {
            cell.textLabel?.text = "下载 ipa+ 字体".localized
            cell.detailTextLabel?.text = "TTF · SIL OFL 1.1"
            cell.accessibilityIdentifier = "downloadIPAFont"
            cell.imageView?.image = UIImage(systemName: "arrow.down.document")
            let info = UIButton(type: .infoLight)
            info.frame = CGRect(x: 0, y: 0, width: 44, height: 44)
            info.tintColor = .systemBlue
            info.accessibilityLabel = "ipa+ 字体介绍".localized
            info.accessibilityIdentifier = "fontInformation"
            info.addTarget(self, action: #selector(showFontInformation), for: .touchUpInside)
            cell.accessoryView = info
            cell.selectionStyle = .default
        } else if indexPath.section == 7 {
            cell.textLabel?.text = "语言".localized
            cell.detailTextLabel?.text = L10n.languageName(visibility.language)
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
            cell.accessibilityIdentifier = "languageSetting"
            cell.imageView?.image = UIImage(systemName: "globe")
        } else if indexPath.section == 6 {
            let titles = ["面板专用符号".localized, "主键盘附加符号".localized, "主键盘普通符号".localized]
            let notes = ["主键盘长按菜单中没有的符号".localized, "上标、下标与组合符号".localized, "字母、音标与标点".localized]
            cell.textLabel?.text = titles[indexPath.row]
            cell.detailTextLabel?.text = notes[indexPath.row]
            let toggle = UISwitch()
            toggle.tag = indexPath.row
            toggle.isOn = [visibility.panelUnavailable, visibility.panelModifiers, visibility.panelOrdinary][indexPath.row]
            toggle.accessibilityIdentifier = "panelVisibility_\(indexPath.row)"
            toggle.accessibilityLabel = titles[indexPath.row]
            toggle.addTarget(self, action: #selector(panelChanged(_:)), for: .valueChanged)
            cell.accessoryView = toggle
        } else if indexPath.section == 0 {
            cell.textLabel?.text = "现版 IPA".localized
            cell.detailTextLabel?.text = "始终显示".localized
            cell.accessoryType = .checkmark
            cell.accessibilityIdentifier = "currentIPAAlwaysVisible"
        } else if indexPath.section == 1 {
            let i = indexPath.row
            cell.textLabel?.text = titles[i]; cell.detailTextLabel?.text = examples[i]
            if i == 0 { cell.detailTextLabel?.font = PhoneticDisplay.scaledFont(for: .footnote) }
            let toggle = UISwitch()
            toggle.isOn = visibility.enabled(families[i]); toggle.tag = i
            toggle.accessibilityIdentifier = "visibility_" + families[i]
            toggle.accessibilityLabel = titles[i]
            toggle.addTarget(self, action: #selector(changed(_:)), for: .valueChanged)
            cell.accessoryView = toggle
        } else if indexPath.section == 2 {
            let sound = indexPath.row == 0
            cell.textLabel?.text = sound ? "按键声音".localized : "按键触感".localized
            let toggle = UISwitch()
            toggle.isOn = sound ? feedback.clicks : feedback.haptics
            toggle.tag = sound ? 10 : 11
            toggle.accessibilityIdentifier = sound ? "feedback_clicks" : "feedback_haptics"
            toggle.accessibilityLabel = sound ? "按键声音".localized : "按键触感".localized
            toggle.addTarget(self, action: #selector(feedbackChanged(_:)), for: .valueChanged)
            cell.accessoryView = toggle
        } else if indexPath.section == 5 {
            cell.textLabel?.text = "四向滑动设置".localized
            cell.accessibilityIdentifier = "openSwipeSettings"
            cell.imageView?.image = UIImage(systemName: "hand.draw")
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
        } else if let reference = cell as? SymbolReferenceCell {
            reference.configure(title: "全部符号与注释".localized)
            reference.titleAction.addTarget(self, action: #selector(showCatalog), for: .touchUpInside)
            reference.information.addTarget(self, action: #selector(showCatalogInformation), for: .touchUpInside)
            cell.accessibilityIdentifier = "openSymbolCatalog"
            cell.imageView?.image = UIImage(systemName: "book.closed")
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
        } else {
            cell.textLabel?.text = shareAvailable ? "共享设置已就绪".localized : "仅在 App 内生效".localized
            cell.detailTextLabel?.text = shareAvailable ? "切回键盘后读取最新开关".localized : "键盘暂时无法读取 App 设置".localized
        }
        return cell
    }
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let indexPath = settingsPath(indexPath)
        if indexPath.section == 9 {
            navigationController?.pushViewController(AppInformationViewController(page: AppInformationPage.settingsPages[indexPath.row]), animated: true)
            return
        }
        if indexPath.section == 8 {
            UIApplication.shared.open(AppLinks.fontRelease)
            return
        }
        if indexPath.section == 7 {
            let languages = LanguageSettingsViewController(selected: visibility.language) { [weak self] code in
                guard let self = self else { return }
                self.visibility.language = code
                self.shareAvailable = SymbolSettingsStore.shared.save(self.visibility)
                L10n.selection = code
                self.title = "ipa+键盘".localized
                self.navigationItem.rightBarButtonItem?.accessibilityLabel = "音标输入框".localized
                self.tableView.reloadData()
            }
            navigationController?.pushViewController(languages, animated: true)
            return
        }
        if indexPath.section == 5 {
            navigationController?.pushViewController(SwipeSettingsViewController(), animated: true); return
        }
        guard indexPath.section == 4 else { return }
        showCatalog()
    }
    @objc private func showCatalog() {
        navigationController?.pushViewController(SymbolCatalogViewController(), animated: true)
    }
    @objc private func showFontInformation() {
        present(AppInformationViewController.alert(for: .font), animated: true)
    }
    @objc private func showCatalogInformation() {
        present(AppInformationViewController.alert(title: "查看符号说明".localized,
            message: "长按按键展开候选符号，滑到某个符号并停留，即可在键盘底行查看说明。在符号面板中，直接长按符号即可。".localized), animated: true)
    }
    @objc private func showKeyboard() {
        navigationController?.pushViewController(DemoViewController(), animated: true)
    }
    @objc private func panelChanged(_ sender: UISwitch) {
        switch sender.tag {
        case 0: visibility.panelUnavailable = sender.isOn
        case 1: visibility.panelModifiers = sender.isOn
        default: visibility.panelOrdinary = sender.isOn
        }
        shareAvailable = SymbolSettingsStore.shared.save(visibility)
        tableView.reloadData()
    }
    @objc private func changed(_ sender: UISwitch) {
        switch sender.tag {
        case 0: visibility.chinese = sender.isOn
        case 1: visibility.historical = sender.isOn
        default: visibility.extipa = sender.isOn
        }
        shareAvailable = SymbolSettingsStore.shared.save(visibility)
        tableView.reloadData()
    }
    @objc private func feedbackChanged(_ sender: UISwitch) {
        if sender.tag == 10 { feedback.clicks = sender.isOn }
        else { feedback.haptics = sender.isOn }
        shareAvailable = SymbolSettingsStore.shared.saveFeedback(feedback)
        tableView.reloadData()
    }

}

private final class LanguageSettingsViewController: UITableViewController {
    private var selected: String
    private let onSelect: (String) -> Void
    init(selected: String, onSelect: @escaping (String) -> Void) {
        self.selected = selected; self.onSelect = onSelect
        super.init(style: .insetGrouped)
    }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "语言".localized
        tableView.accessibilityIdentifier = "languageSettings"
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 64
    }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { L10n.languages.count }
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let code = L10n.languages[indexPath.row]
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        cell.textLabel?.text = L10n.languageName(code)
        cell.textLabel?.font = .preferredFont(forTextStyle: .body)
        cell.textLabel?.adjustsFontForContentSizeCategory = true
        cell.textLabel?.numberOfLines = 0
        cell.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 20, leading: 20, bottom: 20, trailing: 20)
        cell.accessoryType = selected == code ? .checkmark : .none
        cell.accessibilityIdentifier = "language_" + code
        cell.accessibilityTraits = selected == code ? [.button, .selected] : [.button]
        return cell
    }
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selected = L10n.languages[indexPath.row]
        onSelect(selected)
        title = "语言".localized
        tableView.deselectRow(at: indexPath, animated: true)
        tableView.reloadData()
        navigationController?.popViewController(animated: true)
    }
}

// Keep the standard subtitle cell in charge of its book, label, disclosure and row height.
// Only the trailing inline help control participates in the additional layout.
private final class SymbolReferenceCell: UITableViewCell {
    let titleAction = UIButton(type: .custom)
    let information = UIButton(type: .infoLight)
    private let helpSlotWidth: CGFloat = 28

    func configure(title: String) {
        guard let label = textLabel else { return }
        let text = NSMutableAttributedString(string: title, attributes: [.font: label.font!])
        let slot = NSTextAttachment()
        slot.image = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in }
        slot.bounds = CGRect(x: 0, y: 0, width: helpSlotWidth, height: 1)
        text.append(NSAttributedString(attachment: slot))
        label.attributedText = text
        label.isAccessibilityElement = false
        isAccessibilityElement = false
        titleAction.accessibilityLabel = title
        titleAction.accessibilityIdentifier = "openSymbolCatalogTitle"
        information.tintColor = .systemBlue
        information.accessibilityLabel = "查看符号说明".localized
        information.accessibilityIdentifier = "catalogInformation"
        contentView.addSubview(titleAction)
        contentView.addSubview(information)
        accessibilityElements = [titleAction, information]
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard let label = textLabel, let text = label.attributedText, text.length > 0 else { return }
        let frame = label.convert(label.bounds, to: contentView)
        let storage = NSTextStorage(attributedString: text)
        let layout = NSLayoutManager()
        let container = NSTextContainer(size: CGSize(width: frame.width, height: .greatestFiniteMagnitude))
        container.lineFragmentPadding = 0
        container.lineBreakMode = label.lineBreakMode
        layout.addTextContainer(container)
        storage.addLayoutManager(layout)
        let glyph = layout.glyphIndexForCharacter(at: text.length - 1)
        let slot = layout.boundingRect(forGlyphRange: NSRange(location: glyph, length: 1), in: container)
        let top = frame.midY - layout.usedRect(for: container).height / 2
        let line = layout.lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil)
        titleAction.frame = line.minY < 1 ? CGRect(origin: frame.origin, size: CGSize(width: slot.minX, height: frame.height)) : frame
        information.frame = CGRect(x: frame.minX + slot.minX, y: top + line.midY - 22,
                                   width: helpSlotWidth, height: 44)
    }
}

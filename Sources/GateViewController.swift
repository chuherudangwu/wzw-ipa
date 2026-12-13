import UIKit

/// 卡密验证门：验证通过后才创建主程序（WebViewController）
final class GateViewController: UIViewController, UITextFieldDelegate {

    var onSuccess: (() -> Void)?

    private let bg = UIColor(red: 0.04, green: 0.05, blue: 0.08, alpha: 1)
    private let accent = UIColor(red: 1.0, green: 0.30, blue: 0.30, alpha: 1)

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let accountField = UITextField()
    private let passwordField = UITextField()
    private let actionButton = UIButton(type: .system)
    private let statusLabel = UILabel()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private var busy = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = bg
        buildUI()
        autoLoginIfPossible()
    }

    // MARK: - UI

    private func buildUI() {
        titleLabel.text = AppConfig.appTitle
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 30, weight: .heavy)
        titleLabel.textAlignment = .center

        subtitleLabel.text = "卡密验证 · oprotect"
        subtitleLabel.textColor = UIColor(white: 0.55, alpha: 1)
        subtitleLabel.font = .systemFont(ofSize: 13, weight: .medium)
        subtitleLabel.textAlignment = .center

        for f in [accountField, passwordField] {
            f.backgroundColor = UIColor(white: 0.11, alpha: 1)
            f.textColor = .white
            f.layer.cornerRadius = 10
            f.layer.borderWidth = 1
            f.layer.borderColor = UIColor(white: 0.2, alpha: 1).cgColor
            f.font = .systemFont(ofSize: 16)
            f.autocapitalizationType = .none
            f.autocorrectionType = .no
            f.delegate = self
            f.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
            f.leftViewMode = .always
            f.translatesAutoresizingMaskIntoConstraints = false
            f.heightAnchor.constraint(equalToConstant: 48).isActive = true
        }
        accountField.placeholder = "请输入卡密"
        accountField.keyboardType = .default
        accountField.text = KMStore.lastAccount
        passwordField.placeholder = "卡密密码（可留空）"
        passwordField.isSecureTextEntry = true

        actionButton.setTitle("登 录", for: .normal)
        actionButton.setTitleColor(.white, for: .normal)
        actionButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .bold)
        actionButton.backgroundColor = accent
        actionButton.layer.cornerRadius = 10
        actionButton.translatesAutoresizingMaskIntoConstraints = false
        actionButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        actionButton.addTarget(self, action: #selector(doLogin), for: .touchUpInside)

        statusLabel.textColor = UIColor(white: 0.6, alpha: 1)
        statusLabel.font = .systemFont(ofSize: 13)
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0

        spinner.color = .white
        spinner.hidesWhenStopped = true

        let stack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel, accountField, passwordField, actionButton, statusLabel])
        stack.axis = .vertical
        stack.spacing = 14
        stack.setCustomSpacing(6, after: titleLabel)
        stack.setCustomSpacing(28, after: subtitleLabel)
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        view.addSubview(spinner)
        spinner.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 20)
        ])
    }

    private func setBusy(_ v: Bool, _ text: String = "") {
        busy = v
        actionButton.isEnabled = !v
        actionButton.alpha = v ? 0.6 : 1
        accountField.isEnabled = !v
        passwordField.isEnabled = !v
        statusLabel.text = text
        if v { spinner.startAnimating() } else { spinner.stopAnimating() }
        if v { view.endEditing(true) }
    }

    // MARK: - 自动登录

    private func autoLoginIfPossible() {
        guard AppConfig.autoLogin, KMStore.hasCredential else { return }
        setBusy(true, "正在校验本地凭证…")
        XbzhanAPI.shared.heartbeat(account: KMStore.account) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch result {
                case .success(let r) where r.isOK:
                    self.setBusy(false, "验证通过")
                    self.onSuccess?()
                case .success(let r):
                    KMStore.clear()
                    XbzhanAPI.shared.resetToken()
                    self.setBusy(false, "凭证已失效：\(r.msg)")
                case .failure(let e):
                    self.setBusy(false, "校验失败：\(e.localizedDescription)")
                }
            }
        }
    }

    // MARK: - 登录

    @objc private func doLogin() {
        guard !busy else { return }
        let account = (accountField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !account.isEmpty else {
            statusLabel.text = "卡密不能为空"
            return
        }
        let password = passwordField.text ?? ""
        setBusy(true, "正在连接验证服务器…")

        XbzhanAPI.shared.initialize { [weak self] initResult in
            guard let self = self else { return }
            switch initResult {
            case .failure(let e):
                DispatchQueue.main.async { self.setBusy(false, e.localizedDescription) }
            case .success(let initResp):
                let softStatus = (initResp.result?["softStatus"] as? String) ?? ""
                if !softStatus.isEmpty && softStatus != "正常" {
                    DispatchQueue.main.async { self.setBusy(false, "软件状态：\(softStatus)") }
                    return
                }
                DispatchQueue.main.async { self.statusLabel.text = "正在验证卡密…" }
                XbzhanAPI.shared.login(account: account, password: password) { loginResult in
                    DispatchQueue.main.async {
                        switch loginResult {
                        case .success(let r) where r.isOK:
                            let end = KMStore.endTime
                            self.setBusy(false, end.isEmpty ? "验证通过" : "验证通过 · 到期 \(end)")
                            self.onSuccess?()
                        case .success(let r):
                            self.statusLabel.text = r.msg.isEmpty ? "卡密无效" : r.msg
                            self.actionButton.isEnabled = true
                            self.actionButton.alpha = 1
                            self.spinner.stopAnimating()
                            self.busy = false
                            self.accountField.isEnabled = true
                            self.passwordField.isEnabled = true
                        case .failure(let e):
                            self.setBusy(false, e.localizedDescription)
                        }
                    }
                }
            }
        }
    }

    // MARK: - UITextFieldDelegate

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == accountField {
            _ = passwordField.becomeFirstResponder()
        } else {
            doLogin()
        }
        return true
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
}

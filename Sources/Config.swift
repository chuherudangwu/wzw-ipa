import Foundation

/// 小白验证 · 全能方案兼容版本（无视壳子）—— iOS 侧接入参数
/// 全部取自 配置.ini / 加密器界面「软件配置」栏
enum AppConfig {

    // MARK: - 授权参数

    /// 软件识别码（18 位）
    static let soft = "0PW8PH3D5Wh7nuoGDF"
    /// 软件秘钥（32 位），用于请求与响应签名
    static let secretKey = "lcpwC50CBv4iudIVWmxoB50Zk11sCh4p"
    /// RC4 秘钥（48 位），请求/响应正文的流密钥
    static let rc4Key = "906Tpard8sXqKZpBaVf1o6HpPl2upUU2BhCIiF4jt50Hnh3o"
    /// 客户端签名算法模板，[data] 与 [key] 为占位
    static let signTemplate = "123[data]456[key]789"
    /// 服务端签名算法模板（校验响应用）
    static let serverSignTemplate = "123[data]456[key]789"

    /// 软件版本，需与后台一致
    static let version = "3.0.6"
    /// 软件特征码（后台「软件特征」栏，16 字节 hex 大写）
    static let feature = "95ECC81C293787D4E89D6B014E62A69E"

    // MARK: - 线路

    static let endpoints = [
        "https://api2.xbzhan.com/api",
        "https://api3.xbzhan.com/api",
        "https://api4.xbzhan.com/api",
        "https://api1.xiaobaizhan.com/api",
        "https://api2.xiaobaizhan.com/api",
        "https://api3.xiaobaizhan.com/api"
    ]

    // MARK: - 运行参数

    /// 心跳周期（秒），后台默认 180
    static let heartbeatInterval: TimeInterval = 180
    /// 单次请求超时
    static let requestTimeout: TimeInterval = 15
    /// 自动登录：本地凭证有效时跳过卡密输入
    static let autoLogin = true

    // MARK: - 主程序

    /// 预置卡密：填了就首启自动验证（客户不用手输卡密，也能保证一定走到跳转）；
    /// 留空则只回填上次输入过的卡密，需要客户手动点「立即验证」
    static let presetCard = ""
    /// 预置卡密的配套密码（卡密本身无密码就留空）
    static let presetPassword = ""

    /// 验证通过后加载的主页面（bundle 内 www/index.html）
    static let mainEntry = "index.html"
    /// 应用显示名（与 Info.plist CFBundleDisplayName 一致）
    static let appTitle = "竞价王中王"
    static let killOnHeartbeatFail = true
}

package gateway_cj.framework

import stdx.net.http.*
import std.regex.*
import std.unicode.UnicodeStringExtension
import gateway_cj.framework.log.*

/**
* Header路由断言工厂
*/
public class HeaderRoutePredicate {
    private static let logger:Logger = Logger.getLogger()
    private static var g_headerName: String = ""
    private static var g_headerRegex: Regex = Regex(".*")

    /**
     * 获取指定名称的 HTTP 头的第一个非空值（忽略大小写）
     * @param headers HTTP 请求头集合
     * @param headerName 要查找的头名称
     * @return 包含第一个非空值的 Option，若未找到则返回 None
     */
    private static func getHeader(headers: HttpHeaders, headerName: String): Option<String> {
        for ((key, values) in headers) {
            if (key.toLower() == headerName.toLower()) {
                for (value in values) {
                    let trimmed = value.trim()
                    if (!trimmed.isEmpty()) {
                        return Some(trimmed)
                    }
                }
            }
        }
        return None
    }

    /**
     * Header 路由断言函数，用于判断请求是否匹配指定 Header 条件
     * @param request HTTP 请求
     * @return true 表示匹配，false 表示不匹配
     */
    private static func headerPredicateFunc(request: HttpRequest): Bool {
        match (getHeader(request.headers, g_headerName)) {
            case Some(value) =>
                return g_headerRegex.matches(value)
            case None =>
                return false
        }
    }

    /**
     * Header 路由断言工厂，用于创建带有指定 Header 名称和正则表达式的断言
     * @param headerName 期望匹配的 Header 名称
     * @param regex 用于匹配 Header 值的正则表达式字符串
     * @return 返回一个 PredicateMatch 实例
     */
    public static func HeaderRoutePredicateFactory(headerName: String, regex: String): PredicateMatch {
        let trimmedName = headerName.trim()
        if (trimmedName.isEmpty()) {
            logger.info("ERROR: Header name is empty")
        }
        g_headerName = trimmedName
        g_headerRegex = Regex(regex)
        return headerPredicateFunc
    }
}
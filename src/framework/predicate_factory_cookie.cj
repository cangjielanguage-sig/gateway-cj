/**
 * Copyright 2025 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import std.regex.*
import std.unicode.UnicodeStringExtension

/**
* Cookie路由断言工厂
*/
public class CookieRoutePredicate {

    private static var g_cookieName: String = ""
    private static var g_cookieregex: Regex = Regex(".*")

    /**
     * 解析请求头字符串，按分号分割键值对，构建键值映射
     * @param header 请求头中的 Cookie 字符串
     * @return 解析后的键值对映射
     */
    private static func parseHeader(header: String): HashMap<String, String> {
        let map = HashMap<String, String>()
        let parts = header.split(";", removeEmpty: true)
        for (part in parts) {
            let trimmed = part.trim()
            if (trimmed.isEmpty()) {
                continue
            }
            let kv = trimmed.split("=", 2, removeEmpty: false)
            if (kv.size < 2) {
                continue
            }
            let name = kv[0].trim()
            let value = kv[1].trim()
            map.add(name, value)
        }
        return map
    }

    /**
     * 从 HTTP 请求头中提取 Cookie 头的值
     * @param headers HTTP 请求头集合
     * @return 包含合并后的 Cookie 字符串的 Option，若无则返回 None
     */
    private static func getCookieHeader(headers: HttpHeaders): Option<String> {
        let cookieValues = ArrayList<String>()
        for ((key, values) in headers) {
            if (key == "Cookie" || key == "cookie") {
                for (value in values) {
                    let trimmed = value.trim()
                    if (!trimmed.isEmpty()) {
                        cookieValues.add(trimmed)
                    }
                }
            }
        }
        if (cookieValues.isEmpty()) {
            return None
        }
        return Some(String.join(cookieValues.toArray(), delimiter: "; "))
    }

    /**
     * Cookie 路由断言函数，用于判断请求是否匹配指定 Cookie 条件
     * @param request HTTP 请求
     * @return true 表示匹配，false 表示不匹配
     */
    private static func CookiePredicateFunc(request: HttpRequest): Bool {
        match (getCookieHeader(request.headers)) {
            case Some(header) =>
                let cookies = parseHeader(header)
                match (cookies.get(g_cookieName)) {
                    case Some(value) =>
                        return g_cookieregex.matches(value)
                    case None =>
                        return false
                }
            case None =>
                return false
        }
    }

    /**
     * Cookie 路由断言工厂，用于创建带有指定 Cookie 名称和正则表达式的断言
     * @param cookieName 期望匹配的 Cookie 名称
     * @param regex 用于匹配 Cookie 值的正则表达式字符串
     * @return 返回一个 PredicateMatch 函数
     */
    public static func CookieRoutePredicateFactory(cookieName: String, regex: String): PredicateMatch {
        g_cookieName = cookieName
        g_cookieregex = Regex(regex)
        return CookiePredicateFunc
    }
}

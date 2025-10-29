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
import std.regex.*
import std.collection.*
import std.unicode.UnicodeStringExtension

/**
* Host路由断言工厂
*/
public class HostRoutePredicate {

    /**
     * 构建Host正则表达式
     * @param pattern Host模式字符串，如 "*.example.com" 或 "{sub}.domain.com"
     * @return 编译后的正则表达式
     * @throws Exception 当模式无效时抛出
     */
    private static func buildHostRegexPattern(pattern: String): Regex {
        if (pattern.isEmpty()) {
            throw Exception("Invalid host pattern: pattern cannot be empty")
        } else if (pattern.endsWith(".")) {
            throw Exception("Invalid host pattern: '${pattern}' - Pattern cannot end with a dot")
        } else if (pattern == "*") {
            throw Exception("Invalid host pattern: '${pattern}' - Single '*' is not allowed")
        }
        let sb = StringBuilder()
        var i = 0
        var groupCount = 0
        let n = pattern.size
        sb.append("^")
        //定义ASCII常量
        let OPEN_BRACE: UInt8 = 123   // '{'
        let CLOSE_BRACE: UInt8 = 125  // '}'
        let DOT: UInt8 = 46           // '.'
        let ASTERISK: UInt8 = 42      // '*'
        let BACKSLASH: UInt8 = 92     // '\'
        let QUESTION: UInt8 = 63      // '?'
        let PLUS: UInt8 = 43          // '+'
        while (i < n) {
            let c = pattern[i]
            if (c == ASTERISK && i + 1 < n && pattern[i + 1] == ASTERISK) {
                sb.append("([^\\.]+(\\.[^\\.]+)*)?")
                i += 2
            } else if (c == OPEN_BRACE) {
                var j = i + 1
                let varNameSb = StringBuilder()
                while (j < n && pattern[j] != CLOSE_BRACE) {
                    varNameSb.append(String.fromUtf8(pattern[j]))
                    j += 1
                }
                if (j >= n) {
                    throw Exception("Invalid host pattern: '${pattern}' - Unmatched '{'")
                }
                let varName = varNameSb.toString().trim()
                if (varName.isEmpty()) {
                    throw Exception("Invalid host pattern: '${pattern}' - Empty variable name")
                }
                groupCount += 1
                if (groupCount > 63) {
                    throw Exception("Invalid host pattern: '${pattern}' - Too many capture groups, maximum is 63")
                }
                sb.append("(?<")
                sb.append(varName)
                sb.append(">[^\\.]+)")
                i = j + 1
            } else if (c == ASTERISK) {
                sb.append("[^\\.]+")
                i += 1
            } else if (c == DOT) {
                sb.append("\\.")
                i += 1
            } else if (c == BACKSLASH) {
                sb.append("\\\\")
                i += 1
            } else if (c == QUESTION) {
                sb.append("\\?")
                i += 1
            } else if (c == PLUS) {
                sb.append("\\+")
                i += 1
            } else {
                sb.append(String.fromUtf8(c))
                i += 1
            }
        }
        sb.append("$")
        let finalPattern = sb.toString()
        if (finalPattern.size > 65535) {
            throw Exception("Invalid host pattern: '${pattern}' - Generated regex pattern is too long (${finalPattern.size} > 65535)")
        }
        return Regex(finalPattern)
    }

    /**
     * 匹配Host并提取变量
     * @param host 请求的Host头值
     * @param pattern 配置的模式
     * @return 匹配成功则返回包含变量的HashMap，否则返回None
     */
    private static func matchesAntPattern(host: String, pattern: String): Option<HashMap<String, String>> {
        try {
            let regex = buildHostRegexPattern(pattern)
            match (regex.find(host, group: true)) {
                case Some(matchData) =>
                    let variables = HashMap<String, String>()
                    for ((name, index) in regex.getNamedGroups()) {
                        try {
                            let value = matchData.matchString(name)
                            if (!value.isEmpty()) {
                                variables.add(name, value)
                            }
                        } catch (e: Exception) {
                            continue
                        }
                    }
                    return Some(variables)
                case None =>
                    return None
            }
        } catch (e: Exception) {
            return None
        }
    }

    /**
     * 处理Host字符串（去除端口）
     * @param rawHost 原始Host头
     * @return 处理后的主机名
     */
    private static func processHostString(rawHost: String): Bool {
        let host = rawHost.trim()
        let parts = host.split(":")
        if (parts.size == 0) {
            return false
        }
        let hostName = parts.get(0).getOrThrow()
        for (pattern in g_hostPatterns) {
            match (matchesAntPattern(hostName, pattern)) {
                case Some(_) => return true
                case None => continue
            }
        }
        return false
    }

    /**
     * Host路由断言
     * @param request HTTP请求
     * @return 是否匹配
     */
    private static func HostPredicateFunc(request: HttpRequest): Bool {
        let hostValues = request.headers.get("Host")
        if (!hostValues.isEmpty()) {
            let array = hostValues.toArray()
            if (array.size > 0) {
                let hostHeader = array.get(0).getOrThrow()
                return processHostString(hostHeader)
            }
        }
        let lowerValues = request.headers.get("host")
        if (!lowerValues.isEmpty()) {
            let array = lowerValues.toArray()
            if (array.size > 0) {
                let hostHeader = array.get(0).getOrThrow()
                return processHostString(hostHeader)
            }
        }
        return false
    }

    /**
     * Host断言匹配逻辑
     * @param rawHost 原始Host
     * @param patterns 模式列表
     * @return 是否匹配任意一个模式
     */
    private static func matchesHostPattern(rawHost: String, patterns: ArrayList<String>): Bool {
        let host = rawHost.trim()
        let parts = host.split(":")
        if (parts.size == 0) {
            return false
        }
        let hostName = parts.get(0).getOrThrow()
        for (pattern in patterns) {
            if (matchesAntPattern(hostName, pattern).isSome()) {
                return true
            }
        }
        return false
    }

    //全局变量：存储预编译的模式
    private static var g_hostPatterns: ArrayList<String> = ArrayList<String>()

    /**
     * Host路由断言工厂
     * @param patterns 配置的模式列表
     * @return 返回一个PredicateMatch类型的断言函数
     */
    public static func HostRoutePredicateFactory(patterns: ArrayList<String>): PredicateMatch {
        if (patterns.isEmpty()) {
            throw Exception("Invalid host pattern: pattern cannot be empty")
        }
        // 预编译验证所有模式
        for (pattern in patterns) {
            try {
                buildHostRegexPattern(pattern)
            } catch (e: Exception) {
                throw e
            }
        }
        g_hostPatterns = patterns
        return HostPredicateFunc
    }
}

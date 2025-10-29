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
import std.unicode.UnicodeStringExtension

/**
* Path路由断言工厂
*/
public class PathRoutePredicateFactory {

    // Path 路由断言工厂方法
    // 参数 patterns: 路径模式，如 "/red/{segment},/blue/{segment}"
    // 参数 matchTrailingSlash: 是否匹配尾部斜杠，默认 true
    public static func PathRoutePredicate(patterns: String, matchTrailingSlash: Bool): (ServerWebExchange) -> Bool {
        // 输入校验：模式不能为空
        if (patterns.isEmpty()) {
            throw Exception("Invalid path pattern: pattern list cannot be empty")
        }

        // 预验证所有模式格式是否合法
        if (patterns.size == 0 || !isValidPathPattern(patterns)) {
            throw Exception("Invalid path pattern: '${patterns}'")
        }

        // 拆分模式字符串为数组，并去除每项空格
        let patternArray = patterns.split(",")
        let trimmedPatterns = ArrayList<String>()
        for (item in patternArray) {
            trimmedPatterns.add(item.trim())
        }

        // 定义断言函数
        func predicate(exchange: ServerWebExchange): Bool {
            let path = exchange.request.url.path
            // 根据标志决定是否保留尾部斜杠
            let candidate = if (matchTrailingSlash) {
                path
            } else {
                stripTrailingSlash(path)
            }

            let variables = HashMap<String, String>()

            // 尝试每个模式
            for (pattern in trimmedPatterns) {
                variables.clear()
                if (matchesPattern(candidate, pattern, variables)) {
                    // 匹配成功，将变量存入 exchange 的 attributes 中
                    exchange.setAttribute(
                        ServerWebExchangeUtils.URI_TEMPLATE_VARIABLES_ATTRIBUTE,
                        variables.clone()
                    )
                    return true
                }
            }
            return false
        }

        // 返回函数引用
        return predicate
    }

    // 私有方法：处理路径尾部的 "/"
    private static func stripTrailingSlash(path: String): String {
        if (path.size == 1 && path == "/") {
            return path
        }
        let chars = path.toArray()
        if (chars.size > 0 && chars[chars.size - 1] == 47) {
            let resultChars = ArrayList<UInt8>()
            for (i in 0 .. chars.size - 1) {
                resultChars.add(chars[i])
            }
            return String.fromUtf8(resultChars.toArray())
        }
        return path
    }

    // 私有方法：匹配路径模式，支持 *, **, {var}
    private static func matchesPattern(path: String, pattern: String, outVariables: HashMap<String, String>): Bool {
        if (pattern.size == 0) {
            return false
        }
        let pSegments = pattern.split("/")
        let sSegments = stripTrailingSlash(path).split("/")
        var pIdx = 0
        var sIdx = 0
        while (pIdx < pSegments.size && sIdx < sSegments.size) {
            let p = pSegments[pIdx]
            let s = sSegments[sIdx]
            if (p == "**") {
                pIdx += 1
                if (pIdx >= pSegments.size) {
                    return true
                }
                let nextPattern = pSegments[pIdx]
                while (sIdx < sSegments.size && sSegments[sIdx] != nextPattern) {
                    sIdx += 1
                }
            } else if (p.startsWith("{") && p.endsWith("}")) {
                let content = p.split("{")[1].split("}")[0].trim()
                if (content.size == 0) {
                    return false
                }
                let varName = content
                outVariables.add(varName, s)
                pIdx += 1
                sIdx += 1
            } else if (p == "*" || p == s) {
                pIdx += 1
                sIdx += 1
            } else {
                return false
            }
        }
        return (pIdx == pSegments.size && sIdx == sSegments.size)
    }

    // 私有方法：验证路径模式是否合法
    private static func isValidPathPattern(pattern: String): Bool {
        let segments = pattern.split("/")
        for (seg in segments) {
            if (seg.size == 0) {
                continue
            }
            if (seg.startsWith("{") && seg.endsWith("}")) {
                let content = seg.split("{")[1].split("}")[0].trim()
                if (content.size == 0) {
                    return false
                }
            } else if (seg != "*" && seg != "**") {
                if (!isLiteralSegmentValid(seg)) {
                    return false
                }
            }
        }
        return true
    }

    // 私有方法：验证字面量段是否合法（a-z, A-Z, 0-9, _, -）
    private static func isLiteralSegmentValid(segment: String): Bool {
        if (segment.size == 0) {
            return false
        }
        for (ch in segment.toArray()) {
            if (!((ch >= 97 && ch <= 122) || // a-z
                  (ch >= 65 && ch <= 90) ||  // A-Z
                  (ch >= 48 && ch <= 57) ||  // 0-9
                   ch == 95 ||               // '_'
                   ch == 45                 // '-'
                 )) {
                return false
            }
        }
        return true
    }
}

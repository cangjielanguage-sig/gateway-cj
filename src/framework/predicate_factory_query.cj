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
* Query路由断言工厂
*/
public class QueryRoutePredicateFactory {

    public static func QueryRoutePredicate(paramName: String, allowedValues: ArrayList<String>): (ServerWebExchange) -> Bool {
        //输入校验：参数名不能为空
        if (paramName.isEmpty()) {
            throw Exception("Invalid Query parameter name: cannot be empty")
        }

        //判断是否为通配模式：allowedValues为空或包含"*"
        let isAnyValue = allowedValues.isEmpty() || 
                         (allowedValues.size == 1 && allowedValues.get(0) == "*")

        //定义断言函数
        func predicate(exchange: ServerWebExchange): Bool {
            //获取查询字符串: Option<String>
            let queryOption = exchange.request.url.query
            let queryString = match (queryOption) {
                case Some(q) => q
                case None => return false  //没有查询字符串，直接不匹配
            }

            //解析查询字符串为键值对映射
            let queryParams = parseQueryParams("?" + queryString)  //加 "?" 以适配parseQueryParams的逻辑

            //检查是否包含目标参数
            if (!queryParams.contains(paramName)) {
                return false
            }

            let valuesList = queryParams.get(paramName).getOrThrow()
            if (valuesList.isEmpty()) {
                return false
            }

            //通配模式：允许任意值
            if (isAnyValue) {
                return true
            }

            //遍历请求中的每个值
            for (value in valuesList) {
                let trimmedValue = value.trim()
                for (allowed in allowedValues) {
                    let trimmedAllowed = allowed.trim()

                    //判断是否包含正则特殊字符（简化判断）
                    if (trimmedAllowed.contains(".") || 
                        trimmedAllowed.contains("^") || 
                        trimmedAllowed.contains("$") ||
                        trimmedAllowed.contains("\\") ||
                        trimmedAllowed.contains("|") ||
                        trimmedAllowed.contains("+") ||
                        trimmedAllowed.contains("*") ||
                        trimmedAllowed.contains("?") ||
                        trimmedAllowed.contains("[") ||
                        trimmedAllowed.contains("(")) {
                        let r = Regex(trimmedAllowed)
                        if (r.matches(trimmedValue)) {
                            return true  //正则匹配成功
                        }
                    } else {
                        if (trimmedValue == trimmedAllowed) {
                            return true  //精确匹配
                        }
                    }  
                }
            }
            return false
        }

        //返回断言函数
        return predicate
    }

    //解析URI中的query部分,将String分割为HashMap
    public static func parseQueryParams(uri: String): HashMap<String, ArrayList<String>> {
        let result = HashMap<String, ArrayList<String>>()
        let parts = uri.split("?")
        if (parts.size < 2) { 
            return result 
        }
        let queryStr = parts[1]
        let pairs = queryStr.split("&")
        for (pair in pairs) {
            let kv = pair.split("=")
            if (kv.size == 0) { 
                continue
            }
            let key = kv[0].trim()
            let value = if (kv.size > 1) { kv[1].trim() } else { "" }
            let list = if (result.contains(key)) {
                result.get(key).getOrThrow()
            } else {
                ArrayList<String>()
            }
            list.add(value)
            result.add(key, list)
        }
        return result
    }
}
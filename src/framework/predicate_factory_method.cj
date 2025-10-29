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
* Method路由断言工厂
*/
public class MethodRoutePredicate {

    /**
     * Method路由断言工厂，用于创建一个根据HTTP请求方法进行匹配的断言
     * @param methods 允许的HTTP方法列表（如GET, POST等）
     * @return 返回一个PredicateMatch类型的断言函数
     * @throws Exception 当方法列表为空或包含无效方法名时抛出异常
     */
    public static func MethodRoutePredicateFactory(methods: ArrayList<String>): PredicateMatch {
        if (methods.isEmpty()) {
            throw Exception("Invalid method configuration: methods list cannot be empty")
        }
        //预编译，验证方法名合法性
        let validMethods = HashSet<String>()
        for (method in methods) {
            let m = method.trim().toUpper()
            if (m.isEmpty()) {
                throw Exception("Invalid method: empty method name not allowed")
            }
            //允许自定义方法（如WEBDAV）
            validMethods.add(m)
        }
        
        //定义断言函数
        func predicate(request: HttpRequest): Bool {
            let requestMethod = request.method.trim().toUpper()
            if (requestMethod.isEmpty()) {
                //gateway未显示设置Method时会默认配置为"GET"，此处为保险机制
                return validMethods.contains("GET")
            }
            return validMethods.contains(requestMethod)
        }
        
        //直接返回函数值
        return predicate
    }
}

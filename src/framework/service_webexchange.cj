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

/**
* ServerWebExchange 类
* 封装请求 HttpRequest 和响应构建器 ResponseBuilder
* 提供 getAttribute / setAttribute 支持断言和过滤器间传递数据
*/
public class ServerWebExchange {
    public let request: HttpRequest
    public var responseBuilder: HttpResponseBuilder
    private var attributes: HashMap<String, Any> = HashMap()

    public func getAttribute(key: String): Option<Any> {
        return attributes.get(key)
    }

    public func setAttribute(key: String, value: Any): Unit {
        attributes.add(key, value)
    }

    //构造函数
    public init(request: HttpRequest, responseBuilder: HttpResponseBuilder) {
        this.request = request
        this.responseBuilder = responseBuilder
    }
}

//工具类
public class ServerWebExchangeUtils {
    //URI 模板变量在 exchange 中的存储键
    public static let URI_TEMPLATE_VARIABLES_ATTRIBUTE: String = "org.springframework.cloud.gateway.support.uriVariables"
}

//交换上下文构建器
public class ExchangeBuilder {
    public static func build(httpContext: HttpContext): ServerWebExchange {
        return ServerWebExchange(httpContext.request, httpContext.responseBuilder)
    }
}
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
import stdx.encoding.url.*
import gateway_cj.framework.context.*
import std.unicode.UnicodeStringExtension
import gateway_cj.framework.log.*

public class AllowMethodFilter <: RouteFilter {
    private let logger:Logger = Logger.getLogger()
    private let patternKey: String = "AllowMethod"
    private var configValue: Option<String> = Option<String>.None

    public init(configLine: String) {
        var config: ConfigLine = ConfigLine(configLine)
        this.configValue = config.getConfigValue()
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            if (configValue.isSome()) {
                var method = context.request.method
                var values = configValue.getOrThrow().split(",", removeEmpty: true)
                for (value in values) {
                    var allowMethod = value.trim()
                    if(allowMethod.equalsIgnoreAsciiCase(method)){
                        filterChain.doFilter(context)
                        return 
                    }
                }
                var errorPage = ErrorPage("405","Method Not Allowed	")
                context.response.status = 405
                context.response.headers.add("Content-Type","text/html; charset=utf-8")
                context.response.setBody(errorPage.getHtmlContent())
            }
        } catch (e: Exception) {
            logger.error(e.message)
        } finally {
            
        }
    }
}

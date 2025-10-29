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
import std.convert.*
import stdx.encoding.url.*
import gateway_cj.framework.context.*
import gateway_cj.framework.log.*

public class StripPrefixFilter <: RouteFilter {
    private let logger:Logger = Logger.getLogger()
    private let patternKey: String = "StripPrefix"
    private var stripPrefix: Option<String> = Option<String>.None

    public init(configLine: String) {
        var config: ConfigLine = ConfigLine(configLine)
        this.stripPrefix = config.getConfigValue()
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            
            if (stripPrefix.isSome()) {
                var pathCount = Int64.parse(stripPrefix.getOrThrow())

                var request = context.request
                var tmpPath = request.url.path
                for(i in (0..pathCount)){
                    var sign = tmpPath.indexOf("/",1)
                    if(sign.isSome()){
                        var arrayString = tmpPath.toRuneArray()
                        var arraySub =arrayString[sign.getOrThrow()..]
                        tmpPath = String(arraySub)
                        
                    }
                }
                request.url = request.url.replace(path:tmpPath)
            }
        } catch (e: Exception) {
            logger.error(e.message)
        } finally {
            filterChain.doFilter(context)
        }
    }
}

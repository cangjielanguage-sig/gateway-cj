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

public class PrefixPathFilter <: RouteFilter {
    private let patternKey: String = "PrefixPath"
    private var path: Option<String> = Option<String>.None

    public init(configLine: String) {
        var config: ConfigLine = ConfigLine(configLine)
        this.path = config.getConfigValue()
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            if (path.isSome()) {
                var request = context.request
                var originalPath = request.url.path
                if (path.getOrThrow().endsWith("/")) {
                    var replacePath = path.getOrThrow() + originalPath
                    var url: URL = request.url.replace(path: replacePath)
                    request.url = url
                } else {
                    var replacePath = path.getOrThrow() + "/" + originalPath
                    var url: URL = request.url.replace(path: replacePath)
                    request.url = url
                }
            }
        } catch (e: Exception) {
        } finally {
            filterChain.doFilter(context)
        }
    }
}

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
import stdx.encoding.json.*
import gateway_cj.framework.context.*

public class RequestRateLimiterFilter <: RouteFilter {

    private let patternKey: String = "RequestRateLimiter"
    private var configValue: Option<String> = Option<String>.None

    private let limiter: LocalTokenBucketRateLimiter
    private let statusCode: Int

    public init(config: String) {
        // 记录原始配置数据用于日志或调试
        this.configValue = Option.Some(config.toString())   
        this.statusCode = 429

        this.limiter = LocalTokenBucketRateLimiter(config)
    }

    public func doFilter(context: Context, filterChain: FilterChain): Unit {
        try {
            //限流方式为全局
            let key = "__global__"

            var allowed = false
            var usedKey = ""

            if (!this.limiter.tryAcquire(key)) {
                context.response.status = UInt16(statusCode)
                return
            }

            filterChain.doFilter(context)

        } catch (e: Exception) {
            context.response.status = UInt16(statusCode)
        }
    }
}



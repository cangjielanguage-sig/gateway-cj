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

// 限流检查的结果封装
public struct RateLimitCheckResult {
    // 是否允许当前请求通过
    public let allowed: Bool

    // 当前令牌桶中剩余的令牌数量
    public let remainingTokens: Int

    // 客户端等待时间（单位：毫秒，若为 0 无需等待，通常 allowed=true 时为 0）
    public let retryAfterMillis: Int64

    public init(
        allowed: Bool,
        remainingTokens: Int,
        retryAfterMillis: Int64
    ) {
        this.allowed = allowed
        this.remainingTokens = remainingTokens
        this.retryAfterMillis = retryAfterMillis
    }
}

// 限流器接口：根据配置判断请求是否被允许
public interface RateLimiter {
    /* 检查指定 key 是否允许消耗 1 个令牌
    *  @param config 限流配置（包含 replenishRate, burstCapacity 等）
    *  @return 限流检查结果
    */
    func isAllowed(config: String): RateLimitCheckResult
}

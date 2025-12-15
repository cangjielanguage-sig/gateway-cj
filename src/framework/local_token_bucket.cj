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

import std.collection.*
import std.time.*
import std.convert.*
import std.unicode.*
import gateway_cj.framework.log.*

// 令牌桶
private struct BucketState {
    var lastRefillTime: Int64   // 上次补充时间（单位：纳秒）
    var tokens: Float64         // 当前令牌数

    public init(now: Int64, capacity: Float64) {
        this.lastRefillTime = now
        this.tokens = capacity
    }
}

// 本地令牌桶限流器
public class LocalTokenBucketRateLimiter {
    private let replenishRate: Int32
    private let burstCapacity: Int32
    private let buckets: Map<String, BucketState>

    public init(config: String) {
        // 校验并转换 replenishRate
        if (config.isEmpty()) {
            throw IllegalArgumentException("Config could not be empty!")
        } 
        let configdata = config.split("=")[1]
        let bucketarr = configdata.split(",")
        let rate = bucketarr[0].split(":")[1].trim()
        let capacity = bucketarr[1].split(":")[1].trim()
        let rlr = Int32.parse(rate)
        let bcc = Int32.parse(capacity)
        if (rlr <= 0) {
            throw IllegalArgumentException("replenishRate must be > 0")
        }
        if (rlr > Int32.Max) {
            throw IllegalArgumentException("replenishRate too large, exceeds Int32.MAX_VALUE")
        }

        // 校验并转换 burstCapacity
        if (bcc < rlr) {
            throw IllegalArgumentException("burstCapacity must be >= replenishRate")
        }
        if (bcc > Int32.Max) {
            throw IllegalArgumentException("burstCapacity too large, exceeds Int32.MAX_VALUE")
        }

        this.replenishRate = rlr
        this.burstCapacity = bcc
        this.buckets = HashMap()
    }

    /*
    *  尝试为指定 key 获取一个令牌
    *  @return true 表示允许请求，false 表示被限流
    */
    public func tryAcquire(key: String): Bool {
        if (key.isEmpty()) {
            return false
        }

        let dt = DateTime.now()
        let now = dt.toUnixTimeStamp().toNanoseconds()
        let capacity = Float64(this.burstCapacity)
        let refillRatePerNano = Float64(this.replenishRate) / 1_000_000_000.0

        return this.tryAcquireInternal(key, now, capacity, refillRatePerNano)
    }

    private func tryAcquireInternal(key: String, now: Int64, capacity: Float64, refillRatePerNano: Float64): Bool {
        // 获取或创建桶状态
        var state: BucketState
        let maybeState = this.buckets.get(key)
        if (maybeState.isSome()) {
            state = maybeState.getOrThrow()
        } else {
            state = BucketState(now, capacity)
            this.buckets.add(key, state)
        }

        // 补充令牌：基于时间差
        let timeElapsed = now - state.lastRefillTime
        if (timeElapsed > 0) {
            let newTokens = state.tokens + (refillRatePerNano * Float64(timeElapsed))
            state.tokens = this.minFloat64(newTokens, capacity)
            state.lastRefillTime = now
        }
        // 尝试消费 1 个令牌
        if (state.tokens >= 1.0) {
            state.tokens = state.tokens - 1.0
            this.buckets.add(key, state)
            return true
        } else {
            // 即使拒绝，也更新时间戳，防止时间累积误差
            state.lastRefillTime = now
            this.buckets.add(key, state)
            return false
        }
    }

    // 辅助函数：Float64 取最小值
    private func minFloat64(a: Float64, b: Float64): Float64 {
        if (a < b) {
            return a
        } else {
            return b
        }
    }
}

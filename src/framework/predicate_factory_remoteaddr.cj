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
import gateway_cj.framework.log.*

/**
* RemoteAddr路由断言工厂
*/
public class RemoteAddrRoutePredicateFactory {
    private static let logger:Logger = Logger.getLogger()
    public static func RemoteAddrRoutePredicate(cidrStrings: ArrayList<String>): (ServerWebExchange) -> Bool {
        //输入校验
        if (cidrStrings.isEmpty()) {
            throw Exception("At least one RemoteAddr must be specified")
        }

        //预解析所有CIDR
        let cidrRanges = ArrayList<CidrRange>()
        for (cidrStr in cidrStrings) {
            let trimmed = cidrStr.trim()
            if (trimmed.isEmpty()) {
                continue
            }
            try {
                let range = CidrParser.parseCidr(trimmed)
                cidrRanges.add(range)
            } catch (e: Exception) {
                logger.info("Warning: Invalid CIDR ignored: ${trimmed}, error: ${e}")
            }
        }
        if (cidrRanges.isEmpty()) {
            throw Exception("No valid CIDR ranges provided")
        }

        //定义断言函数
        func predicate(exchange: ServerWebExchange): Bool {
            //获取客户端IP
            let clientIpOption = exchange.getAttribute("remote_address")
            let clientIpStr = clientIpOption.getOrThrow() as String
            if (clientIpStr.isNone()) {
                return false
            }
            let clientIpStrTrimmed = clientIpStr.getOrThrow().trim()

            //解析客户端IP
            let clientIpBytes: ArrayList<UInt8>
            try {
                clientIpBytes = CidrParser.parseIpAddress(clientIpStrTrimmed)
            } catch (_) {
                return false
            }

            //检查是否在任意一个CIDR范围内
            for (cidr in cidrRanges) {
                if (CidrParser.isIpInCidr(clientIpBytes, cidr)) {
                    return true
                }
            }
            return false
        }

        //返回断言函数
        return predicate
    }
}

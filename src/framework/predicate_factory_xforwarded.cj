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
* X-Forwarded-For路由断言工厂
*/
public class XForwardedRemoteAddrRoutePredicateFactory {
    private static let logger:Logger = Logger.getLogger()
    //全局变量：存储X-Forwarded-For匹配用的CIDR范围列表
    private var g_xForwardedCidrRanges: ArrayList<CidrRange> = ArrayList<CidrRange>()

    //解析X-Forwarded-For头
    private func getXForwardedForHeader(headers: HttpHeaders, headerName: String): Option<String> {
        for ((key, values) in headers) {
            if (key.equalsIgnoreAsciiCase(headerName)) {
                for (value in values) {
                    let trimmed = value.trim()
                    if (!trimmed.isEmpty()) {
                        return Some(trimmed) //返回第一个非空值
                    }
                }
                //若所有值均为空，返回第一个
                for (value in values) {
                    return Some(value) //返回原始第一个值
                }
            }
        }
        return None
    }

    //检查IP字符串是否在任意CIDR范围内
    private func isIpInAnyCidr(ipStr: String): Bool {
        let ipBytes: ArrayList<UInt8>
        try {
            ipBytes = CidrParser.parseIpAddress(ipStr)
        } catch (_) {
            return false
        }
        for (cidr in g_xForwardedCidrRanges) {
            if (CidrParser.isIpInCidr(ipBytes, cidr)) {
                return true
            }
        }
        return false
    }

    //X-Forwarded-For路由断言函数
    private func XForwardedRemoteAddrPredicateFunc(exchange: ServerWebExchange): Bool {
        let request = exchange.request
        //获取X-Forwarded-For头的第一个值
        match (getXForwardedForHeader(request.headers, "X-Forwarded-For")) {
            case Some(xForwardedForRaw) =>
                let xForwardedFor = xForwardedForRaw.trim()
                if (xForwardedFor.isEmpty()) {
                    return false
                }
                //正确分割并去除每个IP的空格
                let ipParts = xForwardedFor.split(",")
                let ipStrings = ArrayList<String>()
                for (part in ipParts) {
                    let trimmed = part.trim()
                    if (!trimmed.isEmpty()) {
                        ipStrings.add(trimmed)
                    }
                }
                //从左到右检查每个IP
                for (ipStr in ipStrings) {
                    if (isIpInAnyCidr(ipStr)) {
                        return true
                    }
                }
                return false
            case None =>
                return false
        }
    }

    //X-Forwarded-For路由断言工厂
    public func XForwardedRemoteAddrPredicate(cidrStrings: ArrayList<String>): (ServerWebExchange) -> Bool {
        //输入校验
        if (cidrStrings.isEmpty()) {
            throw Exception("At least one CIDR must be specified for X-Forwarded-For matching")
        }
        //清空旧范围，加载新范围
        g_xForwardedCidrRanges.clear()
        for (cidrStr in cidrStrings) {
            let trimmed = cidrStr.trim()
            if (trimmed.isEmpty()) {
                continue
            }
            try {
                let range = CidrParser.parseCidr(trimmed)
                g_xForwardedCidrRanges.add(range)
            } catch (e: Exception) {
                logger.info("Warning: Invalid CIDR ignored: ${trimmed}, error: ${e}")
            }
        }
        if (g_xForwardedCidrRanges.isEmpty()) {
            throw Exception("No valid CIDR ranges provided for X-Forwarded-For matching")
        }
        //返回断言函数
        return XForwardedRemoteAddrPredicateFunc
    }
}

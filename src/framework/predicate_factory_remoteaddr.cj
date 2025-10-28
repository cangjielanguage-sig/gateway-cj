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

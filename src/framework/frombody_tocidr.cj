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

import std.convert.*
import std.collection.*
import std.math.*
import std.unicode.UnicodeStringExtension

//解析CIDR字符串
public class CidrParser {

    //解析IP字符串（IPv4或IPv6）
    public static func parseIpAddress(ipStr: String): ArrayList<UInt8> {
        if (ipStr.contains(":")) {
            //IPv6
            return parseIpv6Address(ipStr)
        } else {
            //IPv4
            return parseIpv4Address(ipStr)
        }
    }

    //解析IPv4地址字符串
    public static func parseIpv4Address(ipv4: String): ArrayList<UInt8> {
        let result = ArrayList<UInt8>()
        let parts = ipv4.split(".")
        //必须恰好4段
        if (parts.size != 4) {
            throw Exception("Invalid IPv4 address: ${ipv4}")
        }
        for (part in parts) {
            let trimmed = part.trim()
            //防止空段
            if (trimmed.isEmpty()) {
                throw Exception("Empty octet in IP address: ${ipv4}")
            }
            try {
                let num = UInt8.parse(trimmed)
                result.add(num)
            } catch (e: Exception) {
                throw Exception("Invalid IPv4 octet: '${trimmed}' is not a valid byte (0-255). Error: ${e}")
            }
        }
        return result
    }

    //解析IPv6地址字符串
    public static func parseIpv6Address(ipv6: String): ArrayList<UInt8> {
        let result = ArrayList<UInt8>()
        let trimmed = ipv6.trim()
        //检验是否为空
        if (trimmed.isEmpty()) {
            throw Exception("Invalid IPv6 address: input is empty")
        }
        let expanded = expandIpv6(trimmed)
        let parts = expanded.split(":")
        //检验是否为8个16位段
        if (parts.size != 8) {
            throw Exception("Invalid IPv6 address: ${ipv6} (expected 8 segments after expansion, got ${parts.size})")
        }
        for (hex in parts) {
            let trimmedHex = hex.trim()
            //防止空段
            if (trimmedHex.isEmpty()) {
                throw Exception("Empty segment in IPv6 address: ${ipv6}")
            }
            //解析十六进制字符串为整数
            let hexWithPrefix = "0x${trimmedHex}"
            var valueOpt: Int
            try {
                valueOpt = Int.parse(hexWithPrefix) 
            } catch (e: Exception) {
                throw Exception("Invalid hex segment in IPv6 address: '${trimmedHex}'. Must be valid hex (0-9, a-f, A-F). Parse error: ${e}")
            }
            //检验是否溢出
            let value = valueOpt
            if (value < 0 || value > 65535) {
                throw Exception("IPv6 segment out of range: ${trimmedHex} (value ${value}, must be 0x0000 ~ 0xFFFF)")
            }
            //将16位值拆分为两个字节（大端序）
            let highByte = UInt8(value >> 8)
            let lowByte = UInt8(value & 0xFF)
            result.add(highByte)
            result.add(lowByte)
        }
        //检验返回结果是否为16字节
        if (result.size != 16) {
            throw Exception("IPv6 parsing resulted in ${result.size} bytes, expected 16")
        }
        return result
    }

    //IPv6扩展（支持一处::）
    public static func expandIpv6(ipv6: String): String {
        if (!ipv6.contains("::")) {
            return ipv6
        }
        let parts = ipv6.split("::")
        let left = ArrayList<String>()
        let right = ArrayList<String>()
        if (parts.size > 0) { 
            let leftpart = parts[0].split(":") 
            for (lp in leftpart) {
                left.add(lp)
            }
        } 
        if (parts.size > 1) { 
            let rightpart = parts[1].split(":") 
            for (rp in rightpart) {
                right.add(rp)
            }
        } 
        let missing = 8 - left.size - right.size
        let middle = ArrayList<String>()
        for (_ in 0..missing) {
            middle.add("0")
        }
        let full = ArrayList<String>()
        for (ldata in left) {
            full.add(ldata)
        }
        for (mdata in middle) {
            full.add(mdata)
        }
        for (rdata in right) {
            full.add(rdata)
        }
        let array = full.toArray()
        let rarray = String.join(array, delimiter: ":")
        return rarray
    }

    //判断IP是否在CIDR范围内
    public static func isIpInCidr(ipBytes: ArrayList<UInt8>, cidr: CidrRange): Bool {
        if (ipBytes.size != cidr.ipBytes.size) {
            return false  //不匹配
        }
        let totalBits = ipBytes.size * 8
        var bitsChecked = 0
        for (i in 0..ipBytes.size) {
            let ipByte = Int64(ipBytes.get(i).getOrThrow()) 
            let cidrByte = Int64(cidr.ipBytes.get(i).getOrThrow()) 
            let remainingBits = cidr.prefixLength - bitsChecked
            //已检查位数超过前缀，直接返回true
            if (remainingBits <= 0) {
                break
            }
            //当前字节需要检查的位数
            let requiredBits = min(8, remainingBits)
            //构造掩码
            let mask = 0xFF << (8 - requiredBits)
            //比较掩码后的字节
            if ((ipByte & mask) != (cidrByte & mask)) {
                return false
            }
            bitsChecked += 8  //每次增加8位
        }
        return true
    }

    //解析CIDR字符串
    public static func parseCidr(cidrStr: String): CidrRange {
        let parts = cidrStr.split("/")
        if (parts.size != 2) {
            throw Exception("Invalid CIDR format: ${cidrStr}")
        }
        let ipStr = parts[0].trim()
        let prefixLen = Int.parse(parts[1].trim())
        let ipBytes = parseIpAddress(ipStr)
        if (ipBytes is Nothing || ipBytes.size == 0) {
            throw Exception("Failed to parse IP address: ${ipStr}")
        }
        let maxPrefix = ipBytes.size * 8
        if (prefixLen < 0 || prefixLen > maxPrefix) {
            throw Exception("CIDR prefix out of range: ${prefixLen} for ${ipStr}")
        }
        let cidrRange = CidrRange(ipBytes, prefixLen)
        return cidrRange
    }
}
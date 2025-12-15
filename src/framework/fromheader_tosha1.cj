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

class Sha1 {
    private static func rotl(x: UInt32, n: Int): UInt32 {
        return (x << n) | (x >> (32 - n))
    }

    public static func digest(input: Array<UInt8>): Array<UInt8> {
        let originalBitLength = input.size * 8

        var data = ArrayList<UInt8>()
        for (b in input) {
            data.add(b)
        }
        data.add(0x80)

        while ((data.size % 64) != 56) {
            data.add(0x00)
        }

        for (i in 0..8) {
            let shift = (7 - i) * 8
            // 使用 UInt64 避免左移溢出
            let byteVal = UInt8((UInt64(originalBitLength) >> shift) & 0xFF)
            data.add(byteVal)
        }

        let finalData = data.toArray()

        var h0: UInt32 = UInt32(0x67452301)
        var h1: UInt32 = UInt32(0xEFCDAB89)
        var h2: UInt32 = UInt32(0x98BADCFE)
        var h3: UInt32 = UInt32(0x10325476)
        var h4: UInt32 = UInt32(0xC3D2E1F0)

        var chunkStart = 0
        while (chunkStart < finalData.size) {

            var wList = ArrayList<UInt32>()
            for (i in 0..80) {
                wList.add(UInt32(0)) 
            }
            var w = wList.toArray()

            for (t in 0..16) {
                let base = chunkStart + t * 4
                w[t] = (UInt32(finalData[base]) << 24) |
                       (UInt32(finalData[base + 1]) << 16) |
                       (UInt32(finalData[base + 2]) << 8) |
                       UInt32(finalData[base + 3])
            }

            for (t in 16..80) {
                w[t] = rotl(w[t - 3] ^ w[t - 8] ^ w[t - 14] ^ w[t - 16], 1)
            }

            var a = h0
            var b = h1
            var c = h2
            var d = h3
            var e = h4

            // Main loop
            for (t in 0..80) {
                var f: UInt32 = UInt32(0)
                var k: UInt32 = UInt32(0)

                if (t <= 19) {
                    f = (b & c) | ((UInt32(0xFFFFFFFF) ^ b) & d)
                    k = UInt32(0x5A827999)
                } else if (t <= 39) {
                    f = b ^ c ^ d
                    k = UInt32(0x6ED9EBA1)
                } else if (t <= 59) {
                    f = (b & c) | (b & d) | (c & d)
                    k = UInt32(0x8F1BBCDC)
                } else {
                    f = b ^ c ^ d
                    k = UInt32(0xCA62C1D6)
                }

                // let temp = rotl(a, 5) + f + e + k + w[t]
                let sum = UInt64(
                    UInt64(rotl(a, 5)) +
                    UInt64(f) +
                    UInt64(e) +
                    UInt64(k) +
                    UInt64(w[t])
                )
                
                let temp = UInt32(sum & UInt64(0xFFFFFFFF))

                e = d
                d = c
                c = rotl(b, 30)
                b = a
                a = temp
            }

            // h0 = h0 + a
            h0 = UInt32((UInt64(h0) + UInt64(a)) & UInt64(0xFFFFFFFF))
            // h1 = h1 + b
            h1 = UInt32((UInt64(h1) + UInt64(b)) & UInt64(0xFFFFFFFF))
            // h2 = h2 + c
            h2 = UInt32((UInt64(h2) + UInt64(c)) & UInt64(0xFFFFFFFF))
            // h3 = h3 + d
            h3 = UInt32((UInt64(h3) + UInt64(d)) & UInt64(0xFFFFFFFF))
            // h4 = h4 + e
            h4 = UInt32((UInt64(h4) + UInt64(e)) & UInt64(0xFFFFFFFF))

            chunkStart += 64
        }

        // Build 20-byte result
        var resultList = ArrayList<UInt8>()
        for (i in 0..20) {
            resultList.add(UInt8(0))
        }
        var result = resultList.toArray()

        let words = [h0, h1, h2, h3, h4]
        for (i in 0..5) {
            result[i * 4 + 0] = UInt8((words[i] >> 24) & UInt32(0xFF))
            result[i * 4 + 1] = UInt8((words[i] >> 16) & UInt32(0xFF))
            result[i * 4 + 2] = UInt8((words[i] >> 8) & UInt32(0xFF))
            result[i * 4 + 3] = UInt8(words[i] & UInt32(0xFF))
        }

        return result
    }
}




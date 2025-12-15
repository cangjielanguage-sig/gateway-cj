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
import stdx.encoding.base64.*

class HmacSha1 {
    private var key: Array<UInt8>

    public init(secret: Array<UInt8>) {
        let secretBytes = secret

        // 如果超过 64 字节，先哈希
        if (secretBytes.size > 64) {
            this.key = Sha1.digest(secretBytes)
        } else {
            this.key = secretBytes
        }

        // 如果不足 64 字节，补零到 64
        if (this.key.size < 64) {
            var padded = ArrayList<UInt8>()
            for (b in this.key) {
                padded.add(b)
            }
            while (padded.size < 64) {
                padded.add(0x00)
            }
            this.key = padded.toArray()
        }
        // 若等于 64，直接使用
    }

    public func sign(message: Array<UInt8>): Array<UInt8> {
        let msg = message

        // 构造 ipad 和 opad
        var ipadBuilder = ArrayList<UInt8>()
        var opadBuilder = ArrayList<UInt8>()
        for (i in 0..64) { 
            ipadBuilder.add(this.key[i] ^ 0x36)
            opadBuilder.add(this.key[i] ^ 0x5C)
        }
        let ipad = ipadBuilder.toArray()
        let opad = opadBuilder.toArray()

        // inner = SHA1(ipad || message)
        var innerData = ArrayList<UInt8>()
        for (b in ipad) {
            innerData.add(b)
        }
        for (b in msg) {
            innerData.add(b)
        }
        let innerHash = Sha1.digest(innerData.toArray())

        // outer = SHA1(opad || innerHash)
        var outerData = ArrayList<UInt8>()
        for (b in opad) {
            outerData.add(b)
        }
        for (b in innerHash) {
            outerData.add(b)
        }
        let outerHash = Sha1.digest(outerData.toArray())

        return outerHash
    }

    public func signToBase64(message: Array<UInt8>): String {
        let hash = this.sign(message)
        return toBase64String(hash) 
    }
}


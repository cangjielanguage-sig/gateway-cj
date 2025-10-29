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

import stdx.encoding.json.*
import std.collection.*
import gateway_cj.framework.log.*

/**
* AllowMethod网关过滤器获取
*/
public class AllowMethodFilterParser {
    private static let logger:Logger = Logger.getLogger()
    public func AllowMethodDateMatch(configJson: JsonValue) : String {
        var result = String()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："AllowMethod=PUT"
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("AllowMethod=")) {
                let headerStr = predStr.split("AllowMethod=")[1]
                if (headerStr.isEmpty()) {
                    logger.info("ERROR: AllowMethod config is empty: ${predStr}")
                } else {
                    result = headerStr
                }
            }
        } 

        return result
    }
}
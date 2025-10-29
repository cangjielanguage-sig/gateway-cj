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
* StripPrefix网关过滤器获取
*/
public class StripPrefixFilterParser {
    private static let logger:Logger = Logger.getLogger()
    public func StripPrefixDateMatch(configJson: JsonValue) : String {
        var result = String()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："StripPrefix=401"
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("StripPrefix=")) {
                let partsStr = predStr.split("StripPrefix=")[1]
                if (partsStr.isEmpty()) {
                    logger.info("ERROR: StripPrefix config is empty: ${predStr}")
                } else {
                    result = partsStr
                }
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "StripPrefix", "args": { "parts": "..." }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "StripPrefix") {
                    if (predObj.contains("args")) {
                        let argsVal = predObj.get("args").getOrThrow()
                        if (ConfigManager.getKind(argsVal.kind()) == 1) {
                            let argsObj = argsVal.asObject().getFields() //获取 args 对象的字段
                            if (argsObj.contains("parts")) {
                                let parts = argsObj.get("parts").getOrThrow()
                                if (ConfigManager.getKind(parts.kind()) == 3) {
                                    let partsdata = parts.asString().getValue().replace(" ", "")
                                    if (partsdata.isEmpty()) {
                                        logger.info("ERROR: StripPrefix config is empty: ${argsObj}")
                                    } else {
                                        result = partsdata
                                    } 
                                } else if (ConfigManager.getKind(parts.kind()) == 4) {
                                    let partsdata = parts.asInt().getValue()
                                    if (partsdata is Nothing) {
                                        logger.info("ERROR: StripPrefix config is empty: ${argsObj}")
                                    } else {
                                        result = partsdata.toString()
                                    } 
                                }
                            }
                        }   
                    }
                }
            }
        }
        return result
    }
}
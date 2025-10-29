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
import stdx.encoding.json.*
import gateway_cj.framework.log.*

/**
* XForwardedRemoteAddr路由断言获取
*/
public class XForwardedRemoteAddrPredicateParser {
    private static let logger:Logger = Logger.getLogger()

    public func XForwardedRemoteAddrDateMatch(configJson: JsonValue) : ArrayList<String> {  
        
        let result = ArrayList<String>()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："XForwardedRemoteAddr=192.168.1.1/24,..."
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("XForwardedRemoteAddr=")) {
                let sourceStr = predStr.split("XForwardedRemoteAddr=")[1]
                let sourceList = sourceStr.split(",")
                if (sourceList.isEmpty()) {
                    logger.info("ERROR: XForwardedRemoteAddr source is empty: ${predStr}")
                } else {
                    for (source in sourceList) {
                        result.add(source.replace(" ", ""))
                    }
                }
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "XForwardedRemoteAddr", "args": { "sources": [ "..." ] } }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                //检查 name 是否为字符串且等于 "RemoteAddr"
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "XForwardedRemoteAddr") {
                    if (predObj.contains("args")) {
                        let argsVal = predObj.get("args").getOrThrow()
                        //确保 args 是一个对象
                        if (ConfigManager.getKind(argsVal.kind()) == 1) {
                            let argsObj = argsVal.asObject().getFields()
                            if (argsObj.contains("sources")) {
                                let sourceVal = argsObj.get("sources").getOrThrow()
                                let sourceKind = ConfigManager.getKind(sourceVal.kind())
                                if (sourceKind == 2) {
                                    //sources 是数组 [ ... ]
                                    let sourceArray = sourceVal.asArray().getItems()
                                    for (item in sourceArray) {
                                        if (ConfigManager.getKind(item.kind()) == 3) {
                                            //数组项是字符串
                                            let sourceStr = item.asString().getValue().replace(" ", "")
                                            if (!sourceStr.isEmpty()) {
                                                result.add(sourceStr)  //添加每个 sources 字符串
                                            }
                                        } else {
                                            logger.info("ERROR: Each item in 'sources' array must be a string, but found: ${item}")
                                        }
                                    }    
                                } else if (sourceKind == 3) {
                                    //兼容：sources 是单个字符串，此类型在配置合并时遗漏，稍后需完善
                                    let sourceStr = sourceVal.asString().getValue().replace(" ", "")
                                    if (!sourceStr.isEmpty()) {
                                        if (sourceStr.contains(",")) {
                                            let sources = sourceStr.split(",")
                                            for (source in sources) {
                                                result.add(source.replace(" ", ""))
                                            }
                                        } else {
                                            result.add(sourceStr)
                                        }
                                    }
                                } else {
                                    logger.info("ERROR: 'sources' must be a string or array of strings, but found kind: ${sourceKind}")
                                }
                            } else {
                                logger.info("ERROR: Missing 'sources' field in Host args: ${argsObj}")
                            }
                        } else {
                            logger.info("ERROR: 'args' must be a JSON object")
                        }
                    } else {
                        logger.info("ERROR: Missing 'args' field in XForwardedRemoteAddr predicate")
                    }
                }
            }
        }
        return result
    }
}            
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
* RemoveRequestParameter网关过滤器获取
*/
public class RemoveRequestParameterFilterParser {
    private static let logger:Logger = Logger.getLogger()

    public func RemoveRequestParameterDateMatch(configJson: JsonValue) : String {  
        
        var result = String()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："RemoveRequestParameter=red"
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("RemoveRequestParameter=")) {
                let nameStr = predStr.split("RemoveRequestParameter=")[1]
                if (nameStr.isEmpty()) {
                    logger.info("ERROR: RemoveRequestParameter name is empty: ${predStr}")
                } else {
                    result = nameStr
                }
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "RemoveRequestParameter", "args": { "name": [ "..." ] } }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                //检查 name 是否为字符串且等于 "RemoveRequestParameter"
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "RemoveRequestParameter") {
                    if (predObj.contains("args")) {
                        let argsVal = predObj.get("args").getOrThrow()
                        //确保 args 是一个对象
                        if (ConfigManager.getKind(argsVal.kind()) == 1) {
                            let argsObj = argsVal.asObject().getFields()
                            if (argsObj.contains("name")) {
                                let nameVal = argsObj.get("name").getOrThrow()
                                let nameKind = ConfigManager.getKind(nameVal.kind())
                                if (nameKind == 2) {
                                    //name 是数组 [ ... ]
                                    let nameArray = nameVal.asArray().getItems()
                                    let length = nameArray.size
                                    for (i in 0 .. length) {
                                        let item = nameArray[i]
                                        if (ConfigManager.getKind(item.kind()) == 3) {
                                            //数组项是字符串
                                            let nameStr = item.asString().getValue().replace(" ", "")
                                            if (!nameStr.isEmpty() && i == 0) {
                                                result = result + nameStr  //添加每个 name 字符串
                                            } else if (!nameStr.isEmpty() && i != 0) {
                                                result = result + ", " + nameStr
                                            }
                                        } else {
                                            logger.info("ERROR: Each item in 'name' array must be a string, but found: ${item}")
                                        }
                                    }    
                                } else if (nameKind == 3) {
                                    //兼容：name 是单个字符串，此类型在配置合并时遗漏，稍后需完善
                                    let nameStr = nameVal.asString().getValue().replace(" ", "")
                                    if (!nameStr.isEmpty()) {
                                        result = nameStr
                                    }
                                } else {
                                    logger.info("ERROR: 'name' must be a string or array of strings, but found kind: ${nameKind}")
                                }
                            } else {
                                logger.info("ERROR: Missing 'name' field in RemoveRequestParameter args: ${argsObj}")
                            }
                        } else {
                            logger.info("ERROR: 'args' must be a JSON object")
                        }
                    } else {
                        logger.info("ERROR: Missing 'args' field in RemoveRequestParameter filter")
                    }
                }
            }
        }
        return result
    }
}    
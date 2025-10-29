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
* Header路由断言获取
*/
public class HeaderPredicateParser {
    private static let logger:Logger = Logger.getLogger()
    public func HeaderDateMatch(configJson: JsonValue) : HashMap<String, String> {  
        
        let result = HashMap<String, String>()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："Header=X-Request-Id, \\d+"
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("Header=")) {
                let headerStr = predStr.split("Header=")[1]
                if (headerStr.contains(":")) {
                    let headerArray = headerStr.split(",")
                    for (headerpart in headerArray) {
                        let map = headerpart.split(":")
                        let nheader = map[0].replace(" ", "").replace("\"", "")
                        let nregexp = map[1].replace(" ", "").replace("\"", "")
                        if (nheader.isEmpty()) {
                            logger.info("ERROR: Header name regex is empty: ${predStr}")
                        } else {
                            result.add(nheader, nregexp)
                        }
                    }
                } else {
                    let headerList = headerStr.split(",")
                    let header = headerList[0].replace(" ", "").replace("\"", "")
                    let regexp = headerList[1].replace(" ", "").replace("\"", "")
                    if (header.isEmpty()) {
                        logger.info("ERROR: Header name regex is empty: ${predStr}")
                    } else {
                        result.add(header, regexp)
                    }
                } 
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "Header", "args": { "header": "...", "regexp": "..." } }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "Header") {
                    if (predObj.contains("args")) {
                        let argsVal = predObj.get("args").getOrThrow()
                        if (ConfigManager.getKind(argsVal.kind()) == 1) {
                            let argsObj = argsVal.asObject().getFields() //获取 args 对象的字段
                            if (argsObj.contains("header") && argsObj.contains("regexp")) {
                                let header = argsObj.get("header").getOrThrow()
                                let regexp = argsObj.get("regexp").getOrThrow()
                                if (ConfigManager.getKind(header.kind()) == 3 && ConfigManager.getKind(regexp.kind()) == 3) {
                                    let headerdata = header.asString().getValue().replace(" ", "")
                                    let regexpdata = regexp.asString().getValue().replace(" ", "")
                                    if (headerdata.isEmpty()) {
                                        logger.info("ERROR: Header name regex is empty: ${argsObj}")
                                    } else {
                                        result.add(headerdata, regexpdata)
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
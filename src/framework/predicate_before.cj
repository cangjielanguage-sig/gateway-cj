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

/**
* Before路由断言获取
*/
public class BeforeDateMatcher {
    //统一标准时间
    private var dateConfigConverter: DateConfigConverter = DateConfigConverter()

    public func extractBeforeTimes(configJson: JsonValue) : ArrayList<String> {  
        
        let result = ArrayList<String>()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："Before=2025-09-01T..."
            let predStr = configJson.asString().getValue()

            if (predStr.startsWith("Before=")) {
                let timeStr = predStr.split("Before=")[1]
                let cleanTime = timeStr.replace(" ", "").replace("\"", "").replace(",", "")
                let utcTime = dateConfigConverter.convert(cleanTime)
                result.add(utcTime)
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "Before", "args": { "datetime": "..." } }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "Before") {
                    if (predObj.contains("args")) {
                        let argsVal = predObj.get("args").getOrThrow()
                        if (ConfigManager.getKind(argsVal.kind()) == 1) {
                            let argsObj = argsVal.asObject().getFields()
                            if (argsObj.contains("datetime")) {
                                let datetimeVal = argsObj.get("datetime").getOrThrow()
                                if (ConfigManager.getKind(datetimeVal.kind()) == 3) {
                                    let timeStr = datetimeVal.asString().toString()
                                    let cleanTime = timeStr.replace(" ", "").replace("\"", "").replace(",", "")
                                    let utcTime = dateConfigConverter.convert(cleanTime)
                                    result.add(utcTime)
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
package gateway_cj.framework

import std.collection.*
import stdx.encoding.json.*

/**
* After路由断言获取
*/
public class AfterDateMatcher {
    //统一标准时间
    private var dateConfigConverter: DateConfigConverter = DateConfigConverter()

    public func extractAfterTimes(configJson: JsonValue) : ArrayList<String> {  
        
        let result = ArrayList<String>()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："After=2025-09-01T..."
            let predStr = configJson.asString().getValue()

            if (predStr.startsWith("After=")) {
                let timeStr = predStr.split("After=")[1]
                let cleanTime = timeStr.replace(" ", "").replace("\"", "").replace(",", "")
                let utcTime = dateConfigConverter.convert(cleanTime)
                result.add(utcTime)
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "After", "args": { "datetime": "..." } }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "After") {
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

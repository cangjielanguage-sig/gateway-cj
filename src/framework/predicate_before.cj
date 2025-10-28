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
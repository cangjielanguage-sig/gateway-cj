package gateway_cj.framework

import stdx.encoding.json.*
import std.collection.*
import gateway_cj.framework.log.*

/**
* AddRequestParameter网关过滤器获取
* 只获取键值，不进行后续处理
*/
public class AddRequestParameterFilterParser {
    private static let logger:Logger = Logger.getLogger()
    public func AddRequestParameterDateMatch(configJson: JsonValue) : String {
        var result = String()  

        if (ConfigManager.getKind(configJson.kind()) == 3) {
            //处理字符串形式："AddRequestParameter=red, blue"
            let predStr = configJson.asString().getValue()
            if (predStr.startsWith("AddRequestParameter=")) {
                let parameterStr = predStr.split("AddRequestParameter=")[1]
                if (parameterStr.isEmpty()) {
                    logger.info("ERROR: AddRequestParameter config is empty: ${predStr}")
                } else {
                    result = parameterStr
                }
            }
        }  else if (ConfigManager.getKind(configJson.kind()) == 1) {
            //处理对象形式：{ "name": "AddRequestParameter", "args": { "name": "...", "value": "..." } }
            let predObj = configJson.asObject().getFields()
            if (predObj.contains("name")) {
                let nameVal = predObj.get("name").getOrThrow()
                if (ConfigManager.getKind(nameVal.kind()) == 3 && nameVal.asString().getValue() == "AddRequestParameter") {
                    if (predObj.contains("args")) {
                        let argsVal = predObj.get("args").getOrThrow()
                        if (ConfigManager.getKind(argsVal.kind()) == 1) {
                            let argsObj = argsVal.asObject().getFields() //获取 args 对象的字段
                            if (argsObj.contains("name") && argsObj.contains("value")) {
                                let name = argsObj.get("name").getOrThrow()
                                let value = argsObj.get("value").getOrThrow()
                                if (ConfigManager.getKind(name.kind()) == 3 && ConfigManager.getKind(value.kind()) == 3) {
                                    let namedata = name.asString().getValue().replace(" ", "")
                                    let valuedata = value.asString().getValue().replace(" ", "")
                                    if (namedata.isEmpty() || valuedata.isEmpty()) {
                                        logger.info("ERROR: AddRequestHeader config is empty: ${argsObj}")
                                    } else {
                                        result = namedata + ", " + valuedata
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
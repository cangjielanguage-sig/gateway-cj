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
package gateway_cj.framework

import std.time.*
import std.unicode.UnicodeStringExtension
import gateway_cj.framework.log.*

//统一时间格式
public class DateConfigConverter {
    private static let logger:Logger = Logger.getLogger()
    /**
     * 将包含时区信息的时间字符串转换为 UTC 时间字符串
     * 原函数名：Dateconfig(datetime: String): String
     */
    public func convert(datetime: String): String {
        var result: String = ""
        if (datetime.isEmpty() || datetime.trim().size == 0) {
            return result
        }
        
        let trimmed = datetime.trim()
        if (trimmed.contains("[")) {
            //模式1：带时区ID
            let timePart = trimmed.split("[")[0].replace(" ", "").trim()
            let zonePartRaw = trimmed.split("[")[1]
            let zonePart = zonePartRaw
                .replace("]", "")
                .replace("\n", "")
                .replace("\r", "")
                .replace("\t", "")
                .replace("\"", "")
                .replace("'", "")
                .replace(" ", "")
                .trim()
            
            //验证时间格式
            try {
                let dt = DateTime.parse(timePart)
            } catch (e: Exception) {
                logger.info("ERROR: invalid datetime format '${timePart}'")
            }
            
            //验证时区ID
            try {
                let tz = TimeZone.load("${zonePart}")
            } catch (e: Exception) {
                logger.info("ERROR: invalid timezone ID '${zonePart}'")
            }
            
            let adt = DateTime.parse(timePart)
            let zdt = adt.inTimeZone(TimeZone.load("${zonePart}"))
            
            if (zdt.toString() != adt.toString()) {
                logger.info("ERROR: offset mismatch: '${zdt}' vs '${adt}' for timezone '${zonePart}'")
                result = ""
            } else {
                result = zdt.inUTC().toString()
            }
        } else if (trimmed.contains("+") || trimmed.split("-").size == 4) {
            println("测试节点：${trimmed}")
            //模式2：不包含时区ID，但应含偏移量
            try {
                let dt = DateTime.parse(trimmed)
            } catch (e: Exception) {
                logger.info("ERROR: invalid time format '${trimmed}'")
            }
            let hasOffset = DateTime.parse(trimmed)
            result = hasOffset.inUTC().toString()
        } else if (trimmed.contains("T")) {
            if (trimmed.contains(".")) {
                let inputFormat1 = "yyyy-MM-ddTHH:mm:ss.S"
                let hasOffset1 = DateTime.parse(trimmed, inputFormat1)
                result = hasOffset1.inUTC().toString()
            } else {
                let inputFormat2 = "yyyy-MM-ddTHH:mm:ss"
                let hasOffset2 = DateTime.parse(trimmed, inputFormat2)
                result = hasOffset2.inUTC().toString()
            }
        } else {
            let inputFormat = "yyyy-MM-dd"
            try {
                let dt = DateTime.parse(trimmed, inputFormat)
            } catch (e: Exception) {
                logger.info("ERROR: invalid time format '${trimmed}'")
            }
            let hasOffset = DateTime.parse(trimmed, inputFormat)
            result = hasOffset.inUTC().toString()
        }
        return result
    }
}

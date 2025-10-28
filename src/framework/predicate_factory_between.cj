package gateway_cj.framework

import std.time.*
import gateway_cj.framework.log.*

//Between路由断言工厂
public class BetweenRoutePredicate {
    private static let logger:Logger = Logger.getLogger()

    /**
     * 获取当前 UTC 时间的字符串表示（标准格式）
     * 
     * @return 当前 UTC 时间的字符串
     */
    public static func getCurrentTimeInUTC(): String {
        let now = DateTime.now()
        let utc = now.inUTC()
        return utc.toString()
    }

    /**
     * Between 路由断言工厂函数
     * 判断当前时间是否在指定的两个时间之间（after < now < before）
     * 
     * @param datetime1 起始时间（UTC 标准格式）
     * @param datetime2 结束时间（UTC 标准格式）
     * @return true 表示当前时间在区间内，断言匹配成功；false 表示未匹配
     */
    public static func apply(datetime1: String, datetime2: String): Bool {
        let afterTimeUTC = datetime1
        let beforeTimeUTC = datetime2
        //检查时间数据是否成功传入
        if (afterTimeUTC.isEmpty() || afterTimeUTC == "" || beforeTimeUTC.isEmpty() || beforeTimeUTC == "") {
            logger.info("ERROR: failed to parse 'Between' time from config")
            return false
        }
        //获取当前时间
        let currentTimeUTC = getCurrentTimeInUTC()
        //比较当前时间与配置时间
        let comparisona = TimeComparator.compareTimePart(currentTimeUTC, afterTimeUTC)
        let comparisonb = TimeComparator.compareTimePart(currentTimeUTC, beforeTimeUTC)
        //返回断言结果：true 当且仅当 now > afterTime 且 now < beforeTime
        return (comparisona == 1 && comparisonb == -1)
    }

    /**
     * 实例方法：允许通过对象调用断言
     * 
     * @param datetime1 起始时间
     * @param datetime2 结束时间
     * @return 断言匹配结果
     */
    public func test(datetime1: String, datetime2: String): Bool {
        return BetweenRoutePredicate.apply(datetime1, datetime2)
    }
}

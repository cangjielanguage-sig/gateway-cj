package gateway_cj.framework

import std.time.*
import gateway_cj.framework.log.*

//Before路由断言工厂
public class BeforeRoutePredicate {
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
     * Before 路由断言工厂函数
     * 判断当前时间是否在指定时间之后
     * 
     * @param datetime 配置的时间字符串（UTC 标准格式）
     * @return true 表示当前时间早于配置时间，断言匹配成功；false 表示未匹配
     */
    public static func BeforeRoutePredicateFactory(datetime: String): Bool {
        let beforeTimeUTC = datetime
        //检查时间数据是否成功传入
        if (beforeTimeUTC.isEmpty() || beforeTimeUTC == "") {
            logger.info("ERROR: failed to parse 'Before' time from config")
            return false
        }
        //获取当前时间
        let currentTimeUTC = getCurrentTimeInUTC()
        //比较当前时间与配置时间
        let comparison = TimeComparator.compareTimePart(currentTimeUTC, beforeTimeUTC)
        //返回断言结果：true 当且仅当 now < configTime
        return comparison == -1
    }

    /**
     * 实例方法：允许通过对象调用断言
     * 
     * @param datetime 配置的时间字符串
     * @return 断言匹配结果
     */
    public func test(datetime: String): Bool {
        return BeforeRoutePredicate.BeforeRoutePredicateFactory(datetime)
    }
}

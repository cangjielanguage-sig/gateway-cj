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

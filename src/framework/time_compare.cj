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

// 时间比较器类
// 功能：比较两个标准格式时间字符串
// 返回值：
//   1  : time1 > time2 （time1 在 time2 之后）
//   0  : time1 == time2
//  -1  : time1 < time2 （time1 在 time2 之前）
//  -2  : 时间格式解析错误
public class TimeComparator {

    //静态方法：比较两个时间字符串
    public static func compareTimePart(time1: String, time2: String): Int {
        try {
            //将字符串转化为统一的时间格式
            let dt1 = DateTime.parse(time1)
            let dt2 = DateTime.parse(time2)

            if (dt1.compare(dt2) == Ordering.GT) {
                return 1
            } else if (dt1.compare(dt2) == Ordering.LT) {
                return -1
            } else {
                return 0
            }
        } catch (e: Exception) {
            return -2
        }
    }

    //实例方法（创建对象时调用）
    public func compare(time1: String, time2: String): Int {
        return TimeComparator.compareTimePart(time1, time2)
    }
}
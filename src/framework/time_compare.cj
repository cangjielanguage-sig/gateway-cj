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
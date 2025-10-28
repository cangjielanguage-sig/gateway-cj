package gateway_unit_test.framework

import std.unittest.*
import gateway_cj.framework.DateConfigConverter
import gateway_cj.framework.BetweenRoutePredicate

@Test
public class BetweenRoutePredicateTest {
    @TestCase
    func testBetweenPredicate_WithInTime_ShouldMatch(): Unit {
        //模拟可通过时间
        var configLine1 = "2025-09-01T00:00:00+08:00[Asia/Shanghai]"
        var configLine2 = "2025-11-01T00:00:00+08:00[Asia/Shanghai]"

        var timeconvert: DateConfigConverter = DateConfigConverter()

        var datatime1 = timeconvert.convert(configLine1)
        var datatime2 = timeconvert.convert(configLine2)

        //创建断言
        var result = BetweenRoutePredicate.apply(datatime1, datatime2)

        //验证断言
        @Expect(result == true)

    }

    @TestCase
    func testBetweenPredicate_WithOutTime_ShouldNotMatch(): Unit {
        //模拟不可通过时间
        var configLine1 = "2025-09-01T00:00:00+08:00[Asia/Shanghai]"
        var configLine2 = "2025-09-10T00:00:00+08:00[Asia/Shanghai]"

        var timeconvert: DateConfigConverter = DateConfigConverter()

        var datatime1 = timeconvert.convert(configLine1)
        var datatime2 = timeconvert.convert(configLine2)

        //创建断言
        var result = BetweenRoutePredicate.apply(datatime1, datatime2)

        //验证断言
        @Expect(result == false)

    }
}

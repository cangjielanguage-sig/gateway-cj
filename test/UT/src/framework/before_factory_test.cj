package gateway_unit_test.framework

import std.unittest.*
import gateway_cj.framework.DateConfigConverter
import gateway_cj.framework.BeforeRoutePredicate

@Test
public class BeforeRoutePredicateTest {
    @TestCase
    func testBeforePredicate_WithPastTime_ShouldNotMatch(): Unit {
        //模拟过去时间
        var configLine = "2025-09-01T00:00:00+08:00[Asia/Shanghai]"

        var timeconvert: DateConfigConverter = DateConfigConverter()

        var datatime = timeconvert.convert(configLine)

        //创建断言
        var result = BeforeRoutePredicate.BeforeRoutePredicateFactory(datatime)

        //验证断言
        @Expect(result == false)

    }

    @TestCase
    func testBeforePredicate_WithFutureTime_ShouldMatch(): Unit {
        //模拟过去时间
        var configLine = "2025-12-01T00:00:00+08:00[Asia/Shanghai]"

        var timeconvert: DateConfigConverter = DateConfigConverter()

        var datatime = timeconvert.convert(configLine)

        //创建断言
        var result = BeforeRoutePredicate.BeforeRoutePredicateFactory(datatime)

        //验证断言
        @Expect(result == true)
    }
}

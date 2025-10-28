package gateway_unit_test.framework

import std.unittest.*
import gateway_cj.framework.DateConfigConverter
import gateway_cj.framework.AfterRoutePredicate

@Test
public class AfterRoutePredicateTest {
    @TestCase
    func testAddAfterPredicate_WithPastTime_ShouldMatch(): Unit {
        //模拟过去时间
        var configLine = "2025-09-01T00:00:00+08:00[Asia/Shanghai]"

        var timeconvert: DateConfigConverter = DateConfigConverter()

        var datatime = timeconvert.convert(configLine)

        //创建断言
        var result = AfterRoutePredicate.AfterRoutePredicateFactory(datatime)

        //验证断言
        @Expect(result == true)

    }

    @TestCase
    func testAddAfterPredicate_WithFutureTime_ShouldNotMatch(): Unit {
        //模拟未来时间
        var configLine = "2025-12-01T00:00:00+08:00[Asia/Shanghai]"

        var timeconvert: DateConfigConverter = DateConfigConverter()

        var datatime = timeconvert.convert(configLine)

        //创建断言
        var result = AfterRoutePredicate.AfterRoutePredicateFactory(datatime)

        //验证断言
        @Expect(result == false)
    }
}


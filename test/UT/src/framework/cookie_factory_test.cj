package gateway_unit_test.framework

import stdx.net.http.*
import std.unittest.*
import std.collection.*
import gateway_cj.framework.context.*
import gateway_cj.framework.CookieRoutePredicate

@Test
public class CookieRoutePredicateFactoryTest {

    @TestCase
    func testCookieRoutePredicate_WithMatchingCookie_ShouldReturnTrue(): Unit {
        //配置
        let cookiename = "chocolate"
        let regex = "ch.p"

        //创建断言
        let predicate = CookieRoutePredicate.CookieRoutePredicateFactory(cookiename, regex)

        let testRequest: HttpRequest = HttpRequestBuilder().header("Cookie", "chocolate=ch.p").build()

        //执行
        let result = predicate(testRequest)

        //匹配结果
        @Assert(result == true)
    }
}
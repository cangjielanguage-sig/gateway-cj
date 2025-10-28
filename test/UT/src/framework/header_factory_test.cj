package gateway_unit_test.framework

import stdx.net.http.*
import std.unittest.*
import std.collection.*
import gateway_cj.framework.context.*
import gateway_cj.framework.HeaderRoutePredicate

@Test
public class HeaderRoutePredicateFactoryTest {

    @TestCase
    func testHostRoutePredicate_WithMatchingHost_ShouldReturnTrue(): Unit {
        //配置
        let headername = "X-Request-Id"
        let regex = "/d+"

        //创建断言
        let predicate = HeaderRoutePredicate.HeaderRoutePredicateFactory(headername, regex)

        let testRequest: HttpRequest = HttpRequestBuilder().header("X-Request-Id", "api/d+").build()

        //执行
        let result = predicate(testRequest)

        //匹配结果
        @Assert(result == true)
    }
}
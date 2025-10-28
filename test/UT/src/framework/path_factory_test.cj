package gateway_unit_test.framework

import stdx.net.http.*
import std.unittest.*
import gateway_cj.framework.context.*
import gateway_cj.framework.ServerWebExchange
import gateway_cj.framework.PathRoutePredicateFactory

@Test
public class PathRoutePredicateFactoryTest {

    @TestCase
    func testPathRoutePredicate_WithMatchingPath_ShouldReturnTrue(): Unit {
        //配置
        let patterns = "/red/{segment}"
        let matchTrailingSlash = true

        //创建断言
        let predicate = PathRoutePredicateFactory.PathRoutePredicate(patterns, matchTrailingSlash)

        let testUrl = "/red/hat"
        let testRequest: HttpRequest = HttpRequestBuilder().url(testUrl).build()
        let testResponseBuilder = HttpResponseBuilder()
        let exchange = ServerWebExchange(testRequest, testResponseBuilder)

        //执行
        let result = predicate(exchange)

        //匹配结果
        @Assert(result == true)
    }
}


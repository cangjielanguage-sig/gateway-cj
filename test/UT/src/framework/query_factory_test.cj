package gateway_unit_test.framework

import stdx.net.http.*
import std.unittest.*
import std.collection.*
import gateway_cj.framework.context.*
import gateway_cj.framework.ServerWebExchange
import gateway_cj.framework.QueryRoutePredicateFactory

@Test
public class QueryRoutePredicateFactoryTest {

    @TestCase
    func testQueryRoutePredicate_WithMatchingQuery_ShouldReturnTrue(): Unit {
        //配置
        let paramName = "red"
        let Valuelist: ArrayList<String> = ArrayList()
        Valuelist.add("gree.")

        //创建断言
        let predicate = QueryRoutePredicateFactory.QueryRoutePredicate(paramName, Valuelist)

        let testUrl = "?red=green"
        let testRequest: HttpRequest = HttpRequestBuilder().url(testUrl).build()
        let testResponseBuilder = HttpResponseBuilder()
        let exchange = ServerWebExchange(testRequest, testResponseBuilder)

        //执行
        let result = predicate(exchange)

        //匹配结果
        @Assert(result == true)
    }
}


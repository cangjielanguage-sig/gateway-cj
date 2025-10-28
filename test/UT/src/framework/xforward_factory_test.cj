package gateway_unit_test.framework

import stdx.net.http.*
import std.unittest.*
import std.collection.*
import gateway_cj.framework.context.*
import gateway_cj.framework.ServerWebExchange
import gateway_cj.framework.XForwardedRemoteAddrRoutePredicateFactory

@Test
public class XforwardaddrRoutePredicateFactoryTest {

    @TestCase
    func testXforwardRoutePredicate_WithMatchingAddr_ShouldReturnTrue(): Unit {
        //配置
        let cidrStrings: ArrayList<String> = ArrayList()
        cidrStrings.add("192.168.1.1/24")

        //创建断言
        let XForwarded: XForwardedRemoteAddrRoutePredicateFactory = XForwardedRemoteAddrRoutePredicateFactory()
        let predicate = XForwarded.XForwardedRemoteAddrPredicate(cidrStrings)

        let testAddr = "192.168.1.10"
        let testRequest: HttpRequest = HttpRequestBuilder().header("X-Forwarded-For", testAddr).build()
        let testResponseBuilder = HttpResponseBuilder()
        let exchange = ServerWebExchange(testRequest, testResponseBuilder)

        //执行
        let result = predicate(exchange)

        //匹配结果
        @Assert(result == true)
    }
}
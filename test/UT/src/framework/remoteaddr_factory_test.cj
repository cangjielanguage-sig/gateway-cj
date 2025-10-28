package gateway_unit_test.framework

import stdx.net.http.*
import std.unittest.*
import std.collection.*
import gateway_cj.framework.context.*
import gateway_cj.framework.ServerWebExchange
import gateway_cj.framework.RemoteAddrRoutePredicateFactory

@Test
public class addrRoutePredicateFactoryTest {

    @TestCase
    func testAddrRoutePredicate_WithMatchingAddr_ShouldReturnTrue(): Unit {
        //配置
        let cidrStrings: ArrayList<String> = ArrayList()
        cidrStrings.add("192.168.1.1/24")

        //创建断言
        let predicate = RemoteAddrRoutePredicateFactory.RemoteAddrRoutePredicate(cidrStrings)

        let testAddr = "192.168.1.10"
        let testRequest: HttpRequest = HttpRequestBuilder().build()
        let testResponseBuilder = HttpResponseBuilder()
        let exchange = ServerWebExchange(testRequest, testResponseBuilder)
        exchange.setAttribute("remote_address", testAddr)

        //执行
        let result = predicate(exchange)

        //匹配结果
        @Assert(result == true)
    }
}
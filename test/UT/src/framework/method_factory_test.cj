package gateway_unit_test.framework

import stdx.net.http.*
import std.unittest.*
import std.collection.*
import gateway_cj.framework.context.*
import gateway_cj.framework.MethodRoutePredicate

@Test
public class MethodRoutePredicateFactoryTest {

    @TestCase
    func testMethodRoutePredicate_WithMatchingMethod_ShouldReturnTrue(): Unit {
        //配置
        let methodlist: ArrayList<String> = ArrayList()
        methodlist.add("GET")

        //创建断言
        let predicate = MethodRoutePredicate.MethodRoutePredicateFactory(methodlist)

        let testRequest: HttpRequest = HttpRequestBuilder().build()

        //执行
        let result = predicate(testRequest)

        //匹配结果
        @Assert(result == true)
    }
}
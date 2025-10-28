package gateway_unit_test.framework

import stdx.net.http.*
import std.unittest.*
import std.collection.*
import gateway_cj.framework.context.*
import gateway_cj.framework.HostRoutePredicate

@Test
public class HostRoutePredicateFactoryTest {

    @TestCase
    func testHostRoutePredicate_WithMatchingHost_ShouldReturnTrue(): Unit {
        //配置
        let hostlist: ArrayList<String> = ArrayList()
        hostlist.add("**.somehost.org")

        //创建断言
        let predicate = HostRoutePredicate.HostRoutePredicateFactory(hostlist)

        let testRequest: HttpRequest = HttpRequestBuilder().header("Host", "api.somehost.org").build()

        //执行
        let result = predicate(testRequest)

        //匹配结果
        @Assert(result == true)
    }
}
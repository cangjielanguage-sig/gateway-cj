package gateway_unit_test.framework

import std.unittest.*
import std.collection.*
import stdx.encoding.json.*
import gateway_cj.framework.context.*
import gateway_cj.framework.MethodPredicateParser

@Test
public class ParseTest{
    @TestCase
    func parsetest(): Unit {

        let MethodString = "Method=GET,POST"

        let MethodJson = JsonString(MethodString)

        let testParse: MethodPredicateParser = MethodPredicateParser()
        let result = testParse.MethodDateMatch(MethodJson)

        let result1 = result[0]
        let result2 = result[1]

        @Expect(result1=="GET")
        @Expect(result2=="POST")
    }
}
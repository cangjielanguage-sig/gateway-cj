package gateway_unit_test.framework

import std.unittest.*
import std.collection.*
import gateway_cj.framework.CidrParser

@Test
public class CidrParserTest {
    @TestCase
    func testCidrParser_WithTrueData_ShouldMatch(): Unit {
        var cidrdata = "192.168.1.10"

        var parserdata = CidrParser.parseIpAddress(cidrdata)

        var resultdata = [192, 168, 1, 10].toString()

        var result = parserdata.toString()

        @Expect(result == resultdata)

    }
}

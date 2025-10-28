package gateway_unit_test.framework

import std.unittest.*
import gateway_cj.framework.ConfigLine

@Test
public class ConfigLineTest{
    @TestCase
    func configLineTest(): Unit {
        var configLine:ConfigLine = ConfigLine("key=value")
        var key = configLine.getPatternKey()
        var value = configLine.getConfigValue()
        @Expect(key=="key")
        @Expect(value=="value")
    }
}
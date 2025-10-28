package gateway_unit_test.framework

import stdx.net.http.*
import std.unittest.*
import std.time.*
import gateway_cj.framework.context.*
import gateway_cj.framework.TimeComparator

@Test
public class CompareTest{
    @TestCase
    func comparetest(): Unit {

        let datetime1 = "2025-01-21T00:42:47.789Z"

        let datatime2 = "2025-01-22T00:42:47.789Z"

        let result = TimeComparator.compareTimePart(datetime1, datatime2)

        @Expect(result == -1)
    }
}
package gateway_unit_test.framework

import stdx.net.http.*
import std.unittest.*
import gateway_cj.framework.context.*
import gateway_cj.framework.tools.*

@Test
public class StreamToolTest{
    @TestCase
    func streamtooltest(): Unit {

        let testResponse: HttpResponse = HttpResponseBuilder().body("Hello World!").build()

        let rspdata = StreamTools.readInputStream(testResponse.body)

        @Expect(rspdata=="Hello World!")
    }
}
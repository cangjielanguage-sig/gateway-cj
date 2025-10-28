package gateway_cj.framework.tools

import std.io.*
import gateway_cj.framework.log.Logger

public class StreamTools {
    private static var logger: Logger = Logger.getLogger()

    public static func readInputStream(inputStream: InputStream): String {
        var stringBuilder = StringBuilder()
        try {
            let buf = Array<UInt8>(1024, repeat: 0)
            var len = 0
            do {
                len = inputStream.read(buf)
                stringBuilder.append(String.fromUtf8(buf.slice(0, len)))
            } while (len > 0)
        } catch (e: Exception) {
            logger.error("read inputstream error")
        }
        return stringBuilder.toString()
    }
}

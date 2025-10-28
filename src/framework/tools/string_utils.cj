package gateway_cj.framework.tools

public class StringUtils {
    public static func subString(content: String, start: Int64) {
        var arrayString = content.toRuneArray()
        var arraySub = arrayString[start..]
        var nString = String(arraySub)
        return nString
    }

    public static func subString(content: String, start: Int64, end: Int64) {
        var arrayString = content.toRuneArray()
        var arraySub = arrayString[start..end]
        var nString = String(arraySub)
        return nString
    }
}

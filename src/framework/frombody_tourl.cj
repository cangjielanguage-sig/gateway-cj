package gateway_cj.framework

import std.convert.*
import std.collection.*

//哈希表转字符串
public class FormBody {
    var data: HashMap<String, String>
    init(params: HashMap<String, String>) {
        data = params
    }
    
    //测试用静态方法
    //public static func create(params: HashMap<String, String>): FormBody {
    //    return FormBody(params)
    //}

    //字符串转化URL编码
    public func urlEncode(input: String): String {
        var allowed = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_.~"
        var arrayallowed = allowed.toArray()
        var encoded = StringBuilder()
        if (input == "{}") {
            return input
        } else {
            for (c in input) {
                if (arrayallowed.contains(c)){
                    var originalc = Rune(c)
                    encoded.append(originalc)
                } else {
                    encoded.append("%" + "${c.format("X")}")
                }
            }
            return encoded.toString()
        } 
    }

    public func encode(): String {  
        var parts = ArrayList<String>() 
        for ((key, value) in data){ 
            parts.add(key + "=" + urlEncode(value))  
        }
        var encodedpart = parts.toString()
        return encodedpart
        .replace(", ", "&")
        .removePrefix("[")
        .removeSuffix("]")
    }  
}
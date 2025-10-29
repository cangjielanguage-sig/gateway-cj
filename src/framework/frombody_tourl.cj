/**
 * Copyright 2025 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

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
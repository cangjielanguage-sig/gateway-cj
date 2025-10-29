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

import std.collection.*

public class ConfigLine{
    private var key = Option<String>.None
    private var value = Option<String>.None

    public init(configLine:String){
        var parts:Array<String>=configLine.split("=", 2, removeEmpty: true)
        if(parts.size == 2){
            this.key = parts[0].trimAscii()
            this.value = parts[1].trimAscii()
        }
    }

    public func getPatternKey():Option<String>{
        return key
    }

    public func getConfigValue():Option<String>{
        return value
    }

    public func getConfigValueParts():Option<List<String>>{
        if(value.isSome()){
            var list:List<String> = ArrayList<String>()
            for(part in value.getOrThrow().split(",",removeEmpty:true)){
                list.add(part.trimAscii())
            }
            return list
        }
        return Option<List<String>>.None
    }
}
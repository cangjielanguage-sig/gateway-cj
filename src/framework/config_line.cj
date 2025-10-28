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
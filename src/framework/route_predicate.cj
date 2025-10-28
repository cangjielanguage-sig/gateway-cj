package gateway_cj.framework

import stdx.net.http.*
import stdx.encoding.json.*
import gateway_cj.framework.context.Context

//定义PredicateMatch类型(用于匹配判别)
public type PredicateMatch = (HttpRequest) -> Bool

public abstract class RoutePredicate{

    init(configLine:JsonValue){
        
    }

    public mut prop patternKey:String

    public func isMatch(context:Context):Bool
}
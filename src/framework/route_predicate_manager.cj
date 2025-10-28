package gateway_cj.framework

import std.collection.*

import std.unicode.UnicodeStringExtension
 
//断言注册表，结构存在问题，且实际未调用，后续或删去
public class RoutePredicateManager{
    private static var routePredicateMap:HashMap<String,RoutePredicate>=HashMap<String,RoutePredicate>()

    public static func addRoutePredicateIgnoreCase(patternKey:String,routePredicate:RoutePredicate){
        
        routePredicateMap.add(patternKey.toLower(), routePredicate)
    }

    public static func getRoutePredicateIgnoreCase(patternKey:String){
        routePredicateMap.get(patternKey.toLower())
    }

}
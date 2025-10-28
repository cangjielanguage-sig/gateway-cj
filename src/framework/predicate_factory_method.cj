package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import std.unicode.UnicodeStringExtension

/**
* Method路由断言工厂
*/
public class MethodRoutePredicate {

    /**
     * Method路由断言工厂，用于创建一个根据HTTP请求方法进行匹配的断言
     * @param methods 允许的HTTP方法列表（如GET, POST等）
     * @return 返回一个PredicateMatch类型的断言函数
     * @throws Exception 当方法列表为空或包含无效方法名时抛出异常
     */
    public static func MethodRoutePredicateFactory(methods: ArrayList<String>): PredicateMatch {
        if (methods.isEmpty()) {
            throw Exception("Invalid method configuration: methods list cannot be empty")
        }
        //预编译，验证方法名合法性
        let validMethods = HashSet<String>()
        for (method in methods) {
            let m = method.trim().toUpper()
            if (m.isEmpty()) {
                throw Exception("Invalid method: empty method name not allowed")
            }
            //允许自定义方法（如WEBDAV）
            validMethods.add(m)
        }
        
        //定义断言函数
        func predicate(request: HttpRequest): Bool {
            let requestMethod = request.method.trim().toUpper()
            if (requestMethod.isEmpty()) {
                //gateway未显示设置Method时会默认配置为"GET"，此处为保险机制
                return validMethods.contains("GET")
            }
            return validMethods.contains(requestMethod)
        }
        
        //直接返回函数值
        return predicate
    }
}

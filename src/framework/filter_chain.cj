package gateway_cj.framework

import stdx.net.http.*
import std.collection.*
import gateway_cj.framework.context.*

public class FilterChain{
    private let httpSender: HttpSender = HttpSender()
    private var route:Option<Route> = Option<Route>.None
    private var filterList:List<Filter> = ArrayList<Filter>()
    private var index:Int64 = 0;

    public func setRoute(route:Route):Unit{
        this.route = Some(route)
    }

    public func addFilter(filter:Filter):FilterChain {
        filterList.add(filter)
        return this
    }

    public func addFilter(filters:List<GlobalFilter>):FilterChain{
        for(filter in filters){
            filterList.add(filter)
        }
        return this
    }

    public func addFilter(filters:List<RouteFilter>):FilterChain{
        for(filter in filters){
            filterList.add(filter)
        }
        return this
    }

    public func doFilter(context: Context):Unit{
        if(index < filterList.size){
            let filter:Filter=filterList.get(index).getOrThrow()
            index++
            filter.doFilter(context,this)
        }else{
            //过滤器链结束后发送http请求
            if(route.isSome()){
                httpSender.send(context, route.getOrThrow())
            }
        }
    }

}
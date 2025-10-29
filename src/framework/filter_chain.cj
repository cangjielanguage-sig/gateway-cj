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
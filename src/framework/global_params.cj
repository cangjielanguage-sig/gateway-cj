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

import yaml4cj.yaml.*
import std.posix.*
import stdx.net.http.*
import std.collection.HashMap
import std.io.*
import std.fs.*
import stdx.encoding.json.*
import std.collection.*

// 假设所有的赋值语句都是原子操作，所以没有加锁
// 读取全局变量时，应先用一个变量接收全局变量再使用那个临时变量，不要直接遍历全局对象
// 修改全局变量时，应先定义临时变量处理，最终修改完后，直接将结果赋值给全局对象，不要直接遍历全局对象
// 
// 若后续发现赋值不是原子操作，请加锁处理
public class GlobalParams {
    public static let localConfigPath = "./resources/applicationContext.yaml"
    public static var responseTimeout : Int64 = 60000
    public static var connectTimeout : Int64 = 60000
    public static var intervalMs : Int64 = 300000
    public static var routeList : List<Route> = ArrayList<Route>()
    public static var globalFilterList : List<GlobalFilter> = ArrayList<GlobalFilter>()

    public static var serviceMap = HashMap<String, ArrayList<String>>()
    public static var serviceMapIndex = HashMap<String, Int64>()
}

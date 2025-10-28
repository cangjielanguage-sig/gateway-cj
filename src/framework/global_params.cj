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

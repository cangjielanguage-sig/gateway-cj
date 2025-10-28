package gateway_cj

import yaml4cj.yaml.*
import std.posix.*
import stdx.net.http.*
import std.collection.HashMap
import std.io.*
import std.fs.*
import stdx.encoding.json.*
import std.collection.*
import std.time.*
import gateway_cj.framework.*

main() {
    let localConfigPath = GlobalParams.localConfigPath
    ServerManager.startServer(localConfigPath)

    return 0
}

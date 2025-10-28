package gateway_cj.framework

import std.collection.*

//CIDR网段（IPv4或IPv6）
public struct CidrRange {
    let ipBytes: ArrayList<UInt8>   //IP地址的字节表示
    let prefixLength: Int            //子网掩码长度

    public init(ipBytes: ArrayList<UInt8>, prefixLength: Int) {
        this.ipBytes = ipBytes
        this.prefixLength = prefixLength
    }
}
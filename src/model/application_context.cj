package gateway_cj.model

import stdx.serialization.serialization.*

class ApplicationContext <: Serializable<ApplicationContext> {
    var address: String = "0.0.0.0"
    var port: Int64 = 9000

    /* 实现 Serializable 接口的序列化方法 */
    public func serialize(): DataModel {
        return DataModelStruct().add(field<String>("address", address)).add(field<Int64>("port", port))
    }

    /* 实现反序列化方法 */
    public static func deserialize(dm: DataModel): ApplicationContext {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        let result = ApplicationContext()
        result.address = String.deserialize(dms.get("address"))
        result.port = Int64.deserialize(dms.get("port"))
        return result
    }
}
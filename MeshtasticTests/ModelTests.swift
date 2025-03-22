import Foundation
import XCTest
import CoreData
import MeshtasticProtobufs
@testable import Meshtastic

@testable import Meshtastic

final class ModelTests: XCTestCase {
	
	var mockPersistentContainer: NSPersistentContainer!

	 override func setUpWithError() throws {
		 try super.setUpWithError()
		 mockPersistentContainer = setUpInMemoryPersistentContainer()
	 }

	 override func tearDownWithError() throws {
		 mockPersistentContainer = nil
		 try super.tearDownWithError()
	 }

	 func setUpInMemoryPersistentContainer() -> NSPersistentContainer {
		 let container = NSPersistentContainer(name: "Meshtastic")
		 let description = NSPersistentStoreDescription()
		 description.type = NSInMemoryStoreType
		 container.persistentStoreDescriptions = [description]
		 container.loadPersistentStores { (description, error) in
			 if let error = error {
				 fatalError("Failed to load in-memory persistent store: \(error)")
			 }
		 }
		 return container
	 }
	
	func upsertNodeInfo(
		id: UInt32,
		to: UInt32,
		from: UInt32,
		channel: UInt32,
		shortName: String,
		longName: String,
		context: NSManagedObjectContext
	) throws {
		var meshPacket: MeshPacket = MeshPacket()
		meshPacket.id = id
		meshPacket.to = to
		meshPacket.from	= from
		meshPacket.priority =  MeshPacket.Priority.reliable
		meshPacket.channel = channel
		meshPacket.wantAck = true
		
		var user : User = User()
		user.id = String(from)
		user.shortName = shortName
		user.longName = longName
		user.role = Config.DeviceConfig.Role.client
		user.hwModel = HardwareModel.heltecHt62
		var dataMessage : DataMessage = DataMessage()
		dataMessage.payload = try user.serializedData()
		meshPacket.decoded = dataMessage
		upsertNodeInfoPacket(packet: meshPacket, context: context)
	}
	
	func upsertMessage(
		id: Int64,
		channel: Int32,
		port_num: Int32,
		reply_id: Int64,
		from: UInt32,
		context: NSManagedObjectContext
	) throws {
		let newMessage = MessageEntity(context: context)
		newMessage.messageId = id
		newMessage.messageTimestamp = Int32(Date().timeIntervalSince1970)
		newMessage.receivedACK = false
		newMessage.snr = 0
		newMessage.rssi = 0
		newMessage.isEmoji = true
		newMessage.channel = channel
		newMessage.portNum = port_num
		newMessage.read = true
		newMessage.replyID = reply_id
		newMessage.toUser = createUser(num: Int64(truncatingIfNeeded: from), context: context)
		try context.save()
	}

	func testUpsertNodeInfoPacket() async throws {
		let context = mockPersistentContainer.viewContext
		
		let id = UInt32(101)
		let to = UInt32(Constants.minimumNodeNum + 11)
		let from = UInt32(Constants.minimumNodeNum + 12)
		let channel = UInt32(1002)
		let shortName = "A"
		let longName = "Alice"
		
		try upsertNodeInfo(id: id, to: to, from: from, channel: channel, shortName: shortName, longName: longName, context: context)
		
		let fetchRequest: NSFetchRequest<NodeInfoEntity> = NodeInfoEntity.fetchRequest()
		fetchRequest.predicate = NSPredicate(format: "id == %d", from)
		let results = try context.fetch(fetchRequest)
		XCTAssertEqual(results.count, 1)
		guard let nodeInfo : NodeInfoEntity = results.first else {
			XCTFail("NodeInfoEntity not found")
			return
		}
		XCTAssertEqual(UInt64(nodeInfo.id), UInt64(from))
		
		guard let user = nodeInfo.user else {
			XCTFail("User not found")
			return
		}
		XCTAssertEqual(UInt64(user.num), UInt64(from))
	}
	
	func testUpsertMessagePacket() async throws {
		let context = mockPersistentContainer.viewContext

		let id = Int64(5)
		let channel = Int32(6)
		let port_num = Int32(7)
		let reply_id = Int64(8)
		let to = UInt32(9)
		
		try upsertMessage(
			id: id,
			channel: channel,
			port_num: port_num,
			reply_id: reply_id,
			from: to,
			context: context
		)
		
		let fetchRequest: NSFetchRequest<MessageEntity> = MessageEntity.fetchRequest()
		fetchRequest.predicate = NSPredicate(format: "messageId == %d", id)
		let results = try context.fetch(fetchRequest)
		
		XCTAssertEqual(results.count, 1)
		let retrievedMessage = results.first
		XCTAssertEqual(retrievedMessage?.messageId, id)
		XCTAssertEqual(retrievedMessage?.replyID, reply_id)
		XCTAssertEqual(retrievedMessage?.channel, channel)
		XCTAssertEqual(retrievedMessage?.portNum, port_num)
		XCTAssertEqual(retrievedMessage?.toUser?.num, Int64(truncatingIfNeeded: to))
	}
	
}

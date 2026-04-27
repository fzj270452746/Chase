//
//  CoreDataManager.swift
//  Chase
//
//  Created by Zhao on 2025/12/25.
//

import UIKit
import CoreData

class CoreDataManager {
    
    static let sharedInstance = CoreDataManager()
    
    private init() {}
    
    var persistentContainer: NSPersistentContainer {
        return (UIApplication.shared.delegate as! AppDelegate).persistentContainer
    }
    
    var managedContext: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func saveGameRecord(score: Int, duration: Double, isWin: Bool, gameMode: String, rounds: Int, accuracy: Double) {
        let entity = NSEntityDescription.entity(forEntityName: "GameRecordEntity", in: managedContext)!
        let gameRecord = NSManagedObject(entity: entity, insertInto: managedContext)
        
        gameRecord.setValue(score, forKey: "finalScore")
        gameRecord.setValue(duration, forKey: "gameDuration")
        gameRecord.setValue(isWin, forKey: "isWin")
        gameRecord.setValue(gameMode, forKey: "gameMode")
        gameRecord.setValue(rounds, forKey: "rounds")
        gameRecord.setValue(accuracy, forKey: "accuracy")
        gameRecord.setValue(Date(), forKey: "createdTimestamp")
        
        do {
            try managedContext.save()
        } catch let error as NSError {
            print("Could not save game record. \(error), \(error.userInfo)")
        }
    }
    
    func fetchAllGameRecords() -> [GameRecordEntity] {
        let fetchRequest = NSFetchRequest<GameRecordEntity>(entityName: "GameRecordEntity")
        let sortDescriptor = NSSortDescriptor(key: "createdTimestamp", ascending: false)
        fetchRequest.sortDescriptors = [sortDescriptor]
        
        do {
            return try managedContext.fetch(fetchRequest)
        } catch let error as NSError {
            print("Could not fetch game records. \(error), \(error.userInfo)")
            return []
        }
    }
    
    func deleteGameRecord(_ record: GameRecordEntity) {
        managedContext.delete(record)
        
        do {
            try managedContext.save()
        } catch let error as NSError {
            print("Could not delete game record. \(error), \(error.userInfo)")
        }
    }
    
    func deleteAllGameRecords() {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "GameRecordEntity")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try managedContext.execute(deleteRequest)
            try managedContext.save()
        } catch let error as NSError {
            print("Could not delete all game records. \(error), \(error.userInfo)")
        }
    }
    
}

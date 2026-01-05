
import Foundation
import CoreData

class CoreDataManager {
    static let shared = CoreDataManager(modelName: "Upflix")
    private let container: NSPersistentContainer

    private init(modelName: String) {
        container = NSPersistentContainer(name: "Upflix")
        container.loadPersistentStores { storeDesc, error in
            if let error = error {
                fatalError("Core Data load error: \(error)")
            }
        }
    }

    var context: NSManagedObjectContext {
        return container.viewContext
    }

    func saveContext() {
        if context.hasChanges {
            do { try context.save() }
            catch { print("Save error: \(error)") }
        }
    }

    func addFavorite(_ item: MediaItem) {
        let entity = NSEntityDescription.entity(forEntityName: "SavedMedia", in: context)!
        let saved = NSManagedObject(entity: entity, insertInto: context)
        saved.setValue(item.Title, forKey: "title")
        saved.setValue(item.Year, forKey: "year")
        saved.setValue(item.Genre, forKey: "genre")
        saved.setValue(item.Poster, forKey: "poster")
        saved.setValue(item.imdbRating, forKey: "imdbRating")
        saved.setValue(item.Runtime, forKey: "runtime")
        saved.setValue(item.totalSeasons, forKey: "totalSeasons")
        saved.setValue(item.Director, forKey: "director")
        saved.setValue(item.Actors, forKey: "actors")
        saved.setValue(item.Type, forKey: "type")
        saveContext()
    }

    func fetchFavorites() -> [NSManagedObject] {
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "SavedMedia")
        do {
            let results = try context.fetch(fetchRequest)
            return results
        } catch {
            print("Fetch favorites error: \(error)")
            return []
        }
    }

    func deleteFavorite(_ object: NSManagedObject) {
        context.delete(object)
        saveContext()
    }

    func isFavorite(_ title: String) -> Bool {
        let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "SavedMedia")
        fetchRequest.predicate = NSPredicate(format: "title == %@", title)
        do {
            let count = try context.count(for: fetchRequest)
            return count > 0
        } catch {
            print("Check favorite error: \(error)")
            return false
        }
    }
}
